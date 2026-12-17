#!/usr/bin/env zsh
# Ah 논문 서재 LLM 주 공급자 시간대별 자동 전환 (0-token, idempotent)
# - 01:00 ~ 07:59 KST: 주 공급자 agy (Antigravity) / 폴백 codex
# - 08:00 ~ 00:59 KST: 주 공급자 codex / 폴백 agy
# 사용법:
#   switch-ah-provider.sh auto   # 현재 KST 시각에 맞춰 자동 결정 (기본값)
#   switch-ah-provider.sh agy    # 강제 agy 주 / codex 폴백
#   switch-ah-provider.sh codex  # 강제 codex 주 / agy 폴백

set -euo pipefail

AH_URL="${AH_URL:-http://127.0.0.1:3000}"
LOG_FILE="$HOME/.local/state/ah-llm-switch.log"
MODE="${1:-auto}"

mkdir -p "$HOME/.local/state"

if [[ "$MODE" == "auto" ]]; then
  HOUR="$(TZ=Asia/Seoul date +%H)"
  HOUR_INT=$((10#$HOUR))
  if (( HOUR_INT >= 1 && HOUR_INT < 8 )); then
    PRIMARY="agy"
    FALLBACK="codex"
  else
    PRIMARY="codex"
    FALLBACK="agy"
  fi
elif [[ "$MODE" == "agy" ]]; then
  PRIMARY="agy"
  FALLBACK="codex"
elif [[ "$MODE" == "codex" ]]; then
  PRIMARY="codex"
  FALLBACK="agy"
else
  echo "Usage: $0 [auto|agy|codex]" >&2
  exit 1
fi

BODY="{\"provider\":\"${PRIMARY}\",\"fallbackProvider\":\"${FALLBACK}\"}"

# 부팅 직후 Ah 웹 서버가 올라오는 중일 수 있어 최대 5회 재시도
for attempt in 1 2 3 4 5; do
  if RESP="$(curl -fsS --max-time 10 -X POST "${AH_URL}/api/jobs/policy" \
    -H "Content-Type: application/json" \
    -d "$BODY" 2>&1)"; then
    echo "[$(TZ=Asia/Seoul date '+%Y-%m-%d %H:%M:%S KST')] Switched Ah policy -> primary=${PRIMARY}, fallback=${FALLBACK}" >> "$LOG_FILE"
    echo "$RESP"
    exit 0
  fi
  sleep 3
done

echo "[$(TZ=Asia/Seoul date '+%Y-%m-%d %H:%M:%S KST')] ERROR switching Ah policy to ${PRIMARY}: ${RESP:-unknown}" >> "$LOG_FILE"
exit 1
