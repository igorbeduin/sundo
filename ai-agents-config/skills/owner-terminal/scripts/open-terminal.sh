#!/usr/bin/env bash
# Opens a desktop terminal window that runs a script for the owner: secrets
# typed or pasted there, password prompts (sudo, logins) and actions the owner
# confirms. The agent never sees the window's input or output.
# Usage: open-terminal.sh <script-path> [window-title] [script args...]
set -euo pipefail

script="${1:?usage: open-terminal.sh <script-path> [window-title] [script args...]}"
title="${2:-Owner step}"
shift $(( $# >= 2 ? 2 : 1 ))
[[ -x "$script" ]] || chmod +x "$script"
bash -n "$script"

cmd="$(printf '%q' "$script")"
for arg in "$@"; do cmd+=" $(printf '%q' "$arg")"; done
inner="$cmd; echo; read -r -p 'Press Enter to close this window...' _"

if command -v gnome-terminal >/dev/null; then
  setsid gnome-terminal --title="$title" -- bash -c "$inner" </dev/null >/dev/null 2>&1 &
elif command -v ptyxis >/dev/null; then
  setsid ptyxis --new-window -- bash -c "$inner" </dev/null >/dev/null 2>&1 &
elif command -v kgx >/dev/null; then
  setsid kgx --title="$title" -- bash -c "$inner" </dev/null >/dev/null 2>&1 &
elif command -v konsole >/dev/null; then
  setsid konsole -p tabtitle="$title" -e bash -c "$inner" </dev/null >/dev/null 2>&1 &
elif command -v xfce4-terminal >/dev/null; then
  setsid xfce4-terminal --title="$title" -x bash -c "$inner" </dev/null >/dev/null 2>&1 &
elif command -v x-terminal-emulator >/dev/null; then
  setsid x-terminal-emulator -e bash -c "$inner" </dev/null >/dev/null 2>&1 &
else
  echo "No desktop terminal found; ask the owner to run: $cmd" >&2
  exit 1
fi
disown || true

# Confirm the script started (shows only the path, never input).
for _ in 1 2 3 4 5; do
  sleep 1
  if pgrep -f -- "$script" >/dev/null; then
    echo "Terminal opened: $title"
    exit 0
  fi
done
echo "Terminal launched but the script was not seen running; ask the owner to check the window." >&2
exit 2
