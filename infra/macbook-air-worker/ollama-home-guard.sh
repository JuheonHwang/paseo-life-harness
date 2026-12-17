#!/usr/bin/env zsh
# MacBook Air Worker Guard:
# Runs Ollama bound to the laptop's Tailscale IP ONLY when on AC Power AND on the home LAN
# (verified via Tailscale direct LAN ping to MACMINI_TS_IP).
# Stops automatically when unplugged or away from home.

set -euo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"

MACMINI_TS_IP="${MACMINI_TS_IP:?Set MACMINI_TS_IP to your always-on host Tailscale IP}"
if [[ -x "/Applications/Tailscale.app/Contents/MacOS/Tailscale" ]]; then
  TAILSCALE_BIN="/Applications/Tailscale.app/Contents/MacOS/Tailscale"
else
  TAILSCALE_BIN="$(command -v tailscale || true)"
fi
OLLAMA_BIN="$(command -v ollama || echo /opt/homebrew/bin/ollama)"
PID_FILE="$HOME/.local/state/ollama-home-guard.pid"
LOG_FILE="$HOME/.local/state/ollama-home-guard.log"
REQUIRE_HOME_LAN="${REQUIRE_HOME_LAN:-1}"

mkdir -p "$HOME/.local/state"

is_on_ac_power() {
  pmset -g batt | grep -q "AC Power"
}

is_at_home_lan() {
  if [[ "$REQUIRE_HOME_LAN" != "1" ]]; then
    return 0
  fi
  if [[ ! -x "$TAILSCALE_BIN" ]]; then
    return 1
  fi
  local ping_out
  ping_out="$("$TAILSCALE_BIN" ping --c 1 --timeout 4s "$MACMINI_TS_IP" 2>&1 || true)"
  echo "$ping_out" | grep -qE 'via (192\.168\.|10\.|172\.(1[6-9]|2[0-9]|3[0-1])\.)'
}

get_my_tailscale_ip() {
  "$TAILSCALE_BIN" ip -4 2>/dev/null | head -n 1
}

is_running() {
  [[ -f "$PID_FILE" ]] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null
}

start_ollama() {
  if is_running; then
    return 0
  fi
  local my_ts_ip
  my_ts_ip="$(get_my_tailscale_ip || true)"
  if [[ -z "$my_ts_ip" ]]; then
    return 1
  fi

  OLLAMA_HOST="${my_ts_ip}:11434" \
  OLLAMA_FLASH_ATTENTION=1 \
  OLLAMA_KV_CACHE_TYPE=q8_0 \
  OLLAMA_KEEP_ALIVE=10m \
  OLLAMA_NUM_PARALLEL=2 \
  nohup "$OLLAMA_BIN" serve >> "$LOG_FILE" 2>&1 &

  echo $! > "$PID_FILE"
  local ollama_pid="$!"
  # Prevent system sleep on AC power while allowing display sleep; auto-exits when ollama stops
  nohup /usr/bin/caffeinate -s -w "$ollama_pid" >/dev/null 2>&1 </dev/null &
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] Started Ollama worker on ${my_ts_ip}:11434 (PID ${ollama_pid}) with caffeinate -s" >> "$LOG_FILE"
}

stop_ollama() {
  if ! is_running; then
    rm -f "$PID_FILE"
    return 0
  fi
  local pid
  pid="$(cat "$PID_FILE")"
  kill "$pid" 2>/dev/null || true
  rm -f "$PID_FILE"
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] Stopped Ollama worker (PID $pid)" >> "$LOG_FILE"
}

if is_on_ac_power && is_at_home_lan; then
  start_ollama
else
  stop_ollama
fi
