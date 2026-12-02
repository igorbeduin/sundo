#!/usr/bin/env bash
# Regression tests for the owner-terminal scripts.
#   test-owner-terminal.sh          option parsing of run-owner-step.sh (no window)
#   test-owner-terminal.sh --live   also opens real terminal windows on the
#                                   desktop: a window that cannot open and a
#                                   step that dies at once must be reported as
#                                   failures, a running step as opened. Close
#                                   the two windows with Enter afterwards.
# Exits 0 only when every case passes.
set -uo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
step="$here/run-owner-step.sh"
open="$here/open-terminal.sh"
tmp="$(mktemp -d "${TMPDIR:-/tmp}/owner-terminal-test.XXXXXX")"
fails=0

# check <label> <expected exit> <expected stderr/stdout substring> -- <command...>
check() {
  local label="$1" want_rc="$2" want_out="$3"; shift 4
  local out rc
  out="$("$@" 2>&1)"; rc=$?
  if [[ "$rc" == "$want_rc" && "$out" == *"$want_out"* ]]; then
    echo "ok   $label"
  else
    echo "FAIL $label: exit=$rc (want $want_rc), output:"; echo "$out" | sed 's/^/       /'
    fails=$((fails + 1))
  fi
}

base=(--self-test --name t --result-dir "$tmp/r")
check "self-test: valid options" 0 "confirm=yes" -- \
  "$step" "${base[@]}" --confirm "Apagar a branch x (mergeada)" -- git push origin --delete x
check "self-test: --confirm without plan eats --" 2 "--confirm exige o texto do plano" -- \
  "$step" "${base[@]}" --confirm -- git push
check "self-test: --confirm as the last argument" 2 "--confirm exige o texto do plano" -- \
  "$step" "${base[@]}" --confirm
check "self-test: --confirm with an empty plan" 2 "--confirm exige o texto do plano" -- \
  "$step" "${base[@]}" --confirm "" -- true
check "self-test: --confirm followed by another option" 2 "--confirm exige o texto do plano" -- \
  "$step" --self-test --name t --confirm --result-dir "$tmp/r" -- true
check "self-test: --cwd without value" 2 "--cwd exige um valor" -- \
  "$step" "${base[@]}" --cwd -- true
check "self-test: --name without value" 2 "--name exige um valor" -- \
  "$step" --self-test --name --result-dir "$tmp/r" -- true
check "self-test: unknown option" 2 "opção desconhecida" -- \
  "$step" "${base[@]}" --bogus -- true

if [[ "${1-}" == --live ]]; then
  # No display and no session bus: the terminal cannot open a window at all.
  check "live: window that never opens is reported as failed" 2 "no terminal window started" -- \
    env -u DISPLAY -u WAYLAND_DISPLAY -u DBUS_SESSION_BUS_ADDRESS OWNER_TERMINAL_START_TIMEOUT=3 \
    "$open" "$step" "owner-terminal test: sem janela" --name live-none --result-dir "$tmp/r" -- sleep 5
  # The 2026-12-02 incident: --confirm without a plan, launched in a window.
  check "live: step that dies at once is reported as failed" 3 "ended right away with exit=2" -- \
    "$open" "$step" "owner-terminal test: deve FALHAR (feche com Enter)" \
    --name live-fail --result-dir "$tmp/r" --confirm -- true
  [[ ! -e "$tmp/r/live-fail.exit" ]] || { echo "FAIL live: the bad step wrote an .exit file"; fails=$((fails + 1)); }
  check "live: running step is reported as opened" 0 "step running" -- \
    "$open" "$step" "owner-terminal test: deve dar PRONTO (feche com Enter)" \
    --name live-ok --result-dir "$tmp/r" --explain "Teste da skill owner-terminal, nada a fazer." -- sleep 8
  for _ in $(seq 1 20); do [[ -f "$tmp/r/live-ok.exit" ]] && break; sleep 1; done
  if [[ "$(cat "$tmp/r/live-ok.exit" 2>/dev/null)" == 0 ]]; then
    echo "ok   live: running step wrote exit=0"
  else
    echo "FAIL live: running step did not write exit=0"; fails=$((fails + 1))
  fi
fi

rm -rf "$tmp"
if [[ $fails -eq 0 ]]; then echo "all passed"; else echo "$fails failed"; fi
[[ $fails -eq 0 ]]
