#!/usr/bin/env sh
# Blocks accidental commits/pushes containing secrets, Tailscale IPs, or personal paths/emails.
set -eu

REPO_ROOT="$(git rev-parse --show-toplevel)"
cd "$REPO_ROOT"

PATTERN='(sk-[A-Za-z0-9_-]{20,}|gh[opsu]_[A-Za-z0-9]{20,}|100\.(6[4-9]|[7-9][0-9]|1[0-1][0-9]|12[0-7])\.[0-9]{1,3}\.[0-9]{1,3}|/Users/[a-zA-Z0-9._-]+|@gmail\.com|@naver\.com|황주헌|방배동|6,800만|이소트레티노인|2026타경)'

if git grep -nI -E "$PATTERN" -- . ':!scripts/check-secrets.sh' ':!.githooks/pre-push'; then
  echo ""
  echo "[BLOCKED] Sensitive token, Tailscale IP, personal path, or email detected in public harness repo!"
  exit 1
fi

echo "[OK] Public harness secret & PII scan passed."
