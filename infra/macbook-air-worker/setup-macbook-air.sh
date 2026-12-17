#!/usr/bin/env zsh
# One-time setup script for a portable MacBook Air worker node.
# Usage: MACMINI_TS_IP=100.x.x.x zsh setup-macbook-air.sh

set -euo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"

: "${MACMINI_TS_IP:?Usage: MACMINI_TS_IP=100.x.x.x zsh setup-macbook-air.sh}"

MODEL="${MODEL:-orcarouter/Qwen3.8-27B-Uncensored:latest}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
INSTALL_DIR="$HOME/.local/bin"
PLIST_PATH="$HOME/Library/LaunchAgents/local.ollama-home-guard.plist"

if ! command -v ollama >/dev/null 2>&1; then
  brew install ollama
fi

brew services stop ollama 2>/dev/null || true

ollama serve >/tmp/ollama-pull.log 2>&1 &
TMP_PID=$!
sleep 3
ollama pull "$MODEL"
kill "$TMP_PID" 2>/dev/null || true
wait "$TMP_PID" 2>/dev/null || true

mkdir -p "$INSTALL_DIR" "$HOME/Library/LaunchAgents" "$HOME/.local/state"
cp "$SCRIPT_DIR/ollama-home-guard.sh" "$INSTALL_DIR/ollama-home-guard.sh"
chmod +x "$INSTALL_DIR/ollama-home-guard.sh"

cat > "$PLIST_PATH" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>local.ollama-home-guard</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/zsh</string>
    <string>${INSTALL_DIR}/ollama-home-guard.sh</string>
  </array>
  <key>EnvironmentVariables</key>
  <dict>
    <key>MACMINI_TS_IP</key>
    <string>${MACMINI_TS_IP}</string>
  </dict>
  <key>AbandonProcessGroup</key>
  <true/>
  <key>StartInterval</key>
  <integer>30</integer>
  <key>RunAtLoad</key>
  <true/>
  <key>StandardOutPath</key>
  <string>${HOME}/.local/state/ollama-home-guard-launchd.log</string>
  <key>StandardErrorPath</key>
  <string>${HOME}/.local/state/ollama-home-guard-launchd.log</string>
</dict>
</plist>
EOF

launchctl bootout "gui/$(id -u)" "$PLIST_PATH" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST_PATH"

echo "Done! Worker will auto-join when on AC power and home LAN."
