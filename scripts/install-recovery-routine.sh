#!/usr/bin/env sh
set -eu

usage() {
  printf '%s\n' "Usage: sh $0 [--apply] [--hq PATH] [--provider PROVIDER[/MODEL]]"
}

fail() {
  printf '%s\n' "$*" >&2
  exit 1
}

apply=false
hq="$HOME/hq"
provider=
while [ "$#" -gt 0 ]; do
  case "$1" in
    --apply) apply=true ;;
    --hq|--provider)
      [ "$#" -ge 2 ] || fail "Missing value for $1"
      case "$2" in ''|-*) fail "Missing value for $1" ;; esac
      case "$1" in
        --hq) hq=$2 ;;
        --provider) provider=$2 ;;
      esac
      shift
      ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; fail "Unknown option: $1" ;;
  esac
  shift
done

repo=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd -P)
templates="$repo/templates/hq/journal"
timezone=Asia/Seoul
files='README.md recovery-playbook.md templates/daily-journal.md templates/self-report.md'
schedules='hq-daily-journal|0 22 * * *|일간|journal/daily/YYYY-MM-DD.md|오늘부터 실행 시각까지|daily-journal.md
hq-weekly-review|0 20 * * 0|주간|journal/weekly/YYYY-Www.md|이번 ISO 주 월요일부터 실행 시각까지 (파일명은 ISO 주차 연도 사용)|self-report.md
hq-monthly-review|0 20 28 * *|월간|journal/monthly/YYYY-MM.md|이번 달 1일부터 28일 실행 시각까지|self-report.md
hq-yearly-review|0 20 29 12 *|연간|journal/yearly/YYYY.md|올해 1월 1일부터 12월 29일 실행 시각까지|self-report.md'

if [ "$apply" = false ]; then
  printf 'Dry run. HQ: %s\nModel: %s\n' "$hq" "${provider:-Paseo default}"
  for file in $files; do
    printf '  Install if missing: journal/%s\n' "$file"
  done
  while IFS='|' read -r name cron period output scope template; do
    printf '  Create if name is missing: %s (%s, %s)\n' "$name" "$cron" "$timezone"
  done <<EOF_SCHEDULES
$schedules
EOF_SCHEDULES
  exit 0
fi

case "$hq" in /*) ;; *) hq="./$hq" ;; esac
hq=$(CDPATH= cd -- "$hq" && pwd -P) || fail 'HQ must be an existing private directory.'
case "$hq/" in "$repo/"*) fail 'HQ must be outside this public repository.' ;; esac

command -v paseo >/dev/null || fail 'Paseo CLI is required.'
command -v jq >/dev/null || fail 'jq is required.'
journal="$hq/journal"
for directory in "$journal" "$journal/templates"; do
  [ ! -L "$directory" ] || fail "Refusing symlink directory: $directory"
  if [ -e "$directory" ] && [ ! -d "$directory" ]; then
    fail "Expected a directory: $directory"
  fi
done
mkdir -p "$journal"
lock="$journal/.recovery-install"
mkdir -m 700 "$lock" || fail "Installer lock exists: $lock"
trap 'rm -rf -- "$lock"' EXIT
trap 'exit 1' HUP INT TERM

inventory=$(paseo schedule ls --all --json)
names=$(printf '%s\n' "$inventory" | jq -ers '
  if length == 1 and (.[0] | type == "array" and all(.[];
    type == "object" and has("name") and (.name | type == "string" or type == "null")))
  then .[0] | map(.name) | @json
  else error("Unexpected Paseo schedule inventory")
  end
')

mkdir -p "$journal/templates"
for file in $files; do
  target="$journal/$file"
  if [ -e "$target" ] || [ -L "$target" ]; then
    printf 'Skipped existing file: journal/%s\n' "$file"
    continue
  fi
  staged="$lock/${file##*/}"
  (umask 077; cat "$templates/$file" > "$staged")
  ln "$staged" "${target%/*}/"
  printf 'Installed: journal/%s\n' "$file"
done

instructions=$(cat "$templates/schedule-prompt.md")
while IFS='|' read -r name cron period output scope template; do
  if printf '%s\n' "$names" | jq -e --arg name "$name" 'index($name) != null' >/dev/null; then
    printf 'Skipped existing schedule: %s\n' "$name"
    continue
  fi
  prompt="$period 회복 루틴. 기준 시간대는 Asia/Seoul.
검토 기간은 $scope.
저장 위치는 $output. 날짜 표기를 실행 시점에 맞게 치환한다.
양식은 journal/templates/$template.

$instructions"
  set -- schedule create --name "$name" --cron "$cron" --timezone "$timezone" --cwd "$hq"
  if [ -n "$provider" ]; then
    set -- "$@" --provider "$provider"
  fi
  paseo "$@" "$prompt" >/dev/null
  printf 'Created schedule: %s\n' "$name"
done <<EOF_SCHEDULES
$schedules
EOF_SCHEDULES
