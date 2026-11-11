#!/usr/bin/env bash
# Opens a desktop terminal window that runs a script for the owner to type
# secrets into. The agent never sees the window's input or output.
# Usage: open-terminal.sh <script-path> [window-title]
set -euo pipefail

script="${1:?usage: open-terminal.sh <script-path> [window-title]}"
title="${2:-Secret step}"
[[ -x "$script" ]] || chmod +x "$script"
bash -n "$script"

inner="$(printf '%q' "$script"); echo; read -r -p 'Press Enter to close this window...' _"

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
  echo "No desktop terminal found; ask the owner to run: $script" >&2
  exit 1
fi
disown || true

# Confirm the script started (shows only the path, never input).
for _ in 1 2 3 4 5; do
  sleep 1
  if pgrep -f -- "bash $script" >/dev/null || pgrep -f -- "$script" >/dev/null; then
    echo "Terminal opened: $title"
    exit 0
  fi
done
echo "Terminal launched but the script was not seen running; ask the owner to check the window." >&2
exit 2
