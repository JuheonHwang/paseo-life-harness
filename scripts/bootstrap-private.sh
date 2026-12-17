#!/usr/bin/env sh
# Scaffolds local private hubs (~/hq, ~/work-hub, ~/personal-hub) from this public harness template.
set -eu

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

copy_if_missing() {
  src="$1"
  dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ ! -e "$dst" ]; then
    cp -R "$src" "$dst"
    echo "Created: $dst"
  else
    echo "Skipped (exists): $dst"
  fi
}

for hub in hq work-hub personal-hub; do
  mkdir -p "$HOME/$hub"
  for item in "$REPO_ROOT/templates/$hub"/*; do
    base="$(basename "$item")"
    copy_if_missing "$item" "$HOME/$hub/$base"
  done
done

echo "Done! Initialize git in each private hub and push to your private GitHub repositories."
