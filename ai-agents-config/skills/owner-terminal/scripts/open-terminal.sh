#!/usr/bin/env bash
# Opens a desktop terminal window that runs a script for the owner: secrets
# typed or pasted there, password prompts (sudo, logins) and actions the owner
# confirms. The agent never sees the window's input or output.
# Usage: open-terminal.sh <script-path> [window-title] [script args...]
#
# Confirmation: the window's own shell writes <state>/started before running
# the script and <state>/rc (the script's exit code) when it ends. This script
# waits for <state>/started, then for a short grace period, and reports:
#   exit 0  the step is running in the window, or already finished with exit 0
#   exit 2  no window started the script (the marker never appeared)
#   exit 3  the step ended right away with a non-zero exit code
# It never searches process command lines: this script and the agent's own
# shell carry the script path too, so such a search always "succeeds".
# Environment: OWNER_TERMINAL_START_TIMEOUT (seconds, default 10),
# OWNER_TERMINAL_GRACE (seconds, default 3).
set -euo pipefail

script="${1:?usage: open-terminal.sh <script-path> [window-title] [script args...]}"
title="${2:-Owner step}"
shift $(( $# >= 2 ? 2 : 1 ))
[[ -x "$script" ]] || chmod +x "$script"
bash -n "$script"

start_timeout="${OWNER_TERMINAL_START_TIMEOUT:-10}"
grace="${OWNER_TERMINAL_GRACE:-3}"
state="$(mktemp -d "${TMPDIR:-/tmp}/owner-terminal.XXXXXX")"
q_state="$(printf '%q' "$state")"

cmd="$(printf '%q' "$script")"
for arg in "$@"; do cmd+=" $(printf '%q' "$arg")"; done
inner="echo \$\$ > $q_state/started; $cmd; rc=\$?; echo \$rc > $q_state/rc"
inner+="; echo; read -r -p 'Press Enter to close this window...' _"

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

# 1. The window's own shell must write the marker (paths only, never input).
waited=0
until [[ -s "$state/started" ]]; do
  if (( waited >= start_timeout )); then
    echo "FAILED: no terminal window started the script within ${start_timeout}s ($title)." >&2
    echo "Nothing is waiting for the owner; do not tell them to look for a window." >&2
    exit 2
  fi
  sleep 1
  waited=$((waited + 1))
done

# 2. A step that dies at once (bad option, missing file) must not pass.
for (( i = 0; i < grace; i++ )); do
  [[ -s "$state/rc" ]] && break
  sleep 1
done
if [[ -s "$state/rc" ]]; then
  rc="$(cat "$state/rc")"
  if [[ "$rc" == 0 ]]; then
    echo "Terminal opened: $title (the step already finished with exit=0)"
    echo "state: $state"
    exit 0
  fi
  echo "FAILED: the step in \"$title\" ended right away with exit=$rc." >&2
  echo "The window shows the error until the owner presses Enter. state: $state" >&2
  exit 3
fi
echo "Terminal opened: $title (step running)"
echo "state: $state (rc appears there when the step ends)"
exit 0
