#!/usr/bin/env bash
# Background jobs on a Colab session: start without blocking, poll a sentinel
# file, fetch the results and stop the VM.
#
#   colab-job.sh start  -s SESSION -j JOB [--cwd DIR] -- CMD [ARGS...]
#   colab-job.sh status -s SESSION -j JOB
#   colab-job.sh finish -s SESSION -j JOB -o LOCAL_DIR [--results /content/out]
#                       [--max-wait 3600] [--interval 30] [--keep-vm]
#                       [--stop-on-interrupt]
#   colab-job.sh stop   -s SESSION
#
# start   runs remote/start_job.py: CMD runs detached on the VM, output in
#         /content/JOB.log, exit code in /content/JOB.done when it ends.
# status  prints the job state (READY/RUNNING/DEAD/MISSING/ERROR) and the log
#         tail. While `finish` polls the session it does NOT call the VM: it
#         prints finish's last poll from the status file, or exits 7.
# finish  polls until READY/DEAD/MISSING or --max-wait, then zips --results on
#         the VM, downloads and unzips it into LOCAL_DIR (plus JOB.log), stops
#         the session (unless --keep-vm) and prints the compute-unit balance.
#         A normal end (ok, job failed, timeout, poll errors, download failed)
#         always stops the VM. Run it in the background (Bash
#         run_in_background); it can take as long as the job.
#         Interrupted (SIGTERM/SIGINT/SIGHUP) or unexpected exit: if the job is
#         done it fetches the results first, then stops; if the job is still
#         running (or its state is unknown) it KEEPS the VM and prints the
#         commands to resume or stop, unless --stop-on-interrupt. A second
#         signal exits at once and keeps the VM.
#         Exit: 0 ok, 3 job failed/dead/missing, 4 timeout, 5 too many poll
#         errors, 6 download failed, 7 session busy, 8 interrupted while the
#         job was running (VM kept unless --stop-on-interrupt).
#
# Concurrency: start/status/finish/stop take a per-session lock (flock), so
# two of them never talk to the same session at once. Never run a raw
# `colab exec` on a session that finish is polling.
#
# Every `colab` call runs under a local `timeout` (the CLI's own --timeout did
# not stop a hung exec); a timed-out poll counts as a poll error.
#
# Env: COLAB (CLI path, default `colab` on PATH or ~/.local/bin/colab),
#      COLAB_AUTH (default oauth2; no gcloud/ADC on the owner's machine),
#      COLAB_CALL_TIMEOUT (120 s: polls, stop, usage; start gets +60),
#      COLAB_PACK_TIMEOUT (660 s), COLAB_DOWNLOAD_TIMEOUT (900 s),
#      COLAB_INTERRUPT_TIMEOUT (60 s: status check after an interrupt),
#      COLAB_KILL_AFTER (10 s: SIGKILL after the timeout's SIGTERM),
#      COLAB_LOCK_WAIT (30 s: wait for a short command holding the lock),
#      COLAB_STOP_ON_INTERRUPT=1 (same as --stop-on-interrupt),
#      COLAB_JOB_STATE_DIR (locks and status files, default
#      ${XDG_STATE_HOME:-~/.local/state}/colab-gpu-jobs).
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SELF="$HERE/$(basename "${BASH_SOURCE[0]}")"
COLAB="${COLAB:-$(command -v colab || echo "$HOME/.local/bin/colab")}"
COLAB_AUTH="${COLAB_AUTH:-oauth2}"
CALL_T="${COLAB_CALL_TIMEOUT:-120}"
PACK_T="${COLAB_PACK_TIMEOUT:-660}"
DL_T="${COLAB_DOWNLOAD_TIMEOUT:-900}"
INT_T="${COLAB_INTERRUPT_TIMEOUT:-60}"
KILL_AFTER="${COLAB_KILL_AFTER:-10}"
LOCK_WAIT="${COLAB_LOCK_WAIT:-30}"
STATE_DIR="${COLAB_JOB_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/colab-gpu-jobs}"

# CT SECONDS ARGS...: one colab call under a local timeout. `timeout` puts the
# CLI in its own process group and kills that whole group on expiry; fd 9 (the
# session lock) is not inherited.
CT() { local t="$1"; shift; timeout --kill-after="$KILL_AFTER" "$t" "$COLAB" --auth="$COLAB_AUTH" "$@" </dev/null 9>&-; }
die() { echo "colab-job: $*" >&2; exit 2; }
clean() { tr -d '\r' | sed 's/\x1b\[[0-9;?]*[A-Za-z]//g'; }

cmd="${1:-}"; shift || true
ORIG_ARGS=("$@")
S="" J="" OUT="" RESULTS="/content/out" MAXWAIT=3600 INTERVAL=30 KEEP=0 CWD="/content"
STOP_ON_INT="${COLAB_STOP_ON_INTERRUPT:-0}"
while [[ $# -gt 0 ]]; do
  case "$1" in
    -s) S="$2"; shift 2 ;;
    -j) J="$2"; shift 2 ;;
    -o) OUT="$2"; shift 2 ;;
    --results) RESULTS="$2"; shift 2 ;;
    --max-wait) MAXWAIT="$2"; shift 2 ;;
    --interval) INTERVAL="$2"; shift 2 ;;
    --keep-vm) KEEP=1; shift ;;
    --stop-on-interrupt) STOP_ON_INT=1; shift ;;
    --cwd) CWD="$2"; shift 2 ;;
    --) shift; break ;;
    *) die "unknown option: $1" ;;
  esac
done
[[ "$S" =~ ^[A-Za-z0-9._-]+$ ]] || die "-s SESSION is required ([A-Za-z0-9._-]+)"
[[ "$cmd" == stop || "$J" =~ ^[A-Za-z0-9._-]+$ ]] || die "-j JOB is required ([A-Za-z0-9._-]+)"

mkdir -p "$STATE_DIR" || die "cannot create $STATE_DIR"
LOCK="$STATE_DIR/$S.lock"
CACHE="$STATE_DIR/$S.$J.status"

# Takes the per-session lock on fd 9 (opened in append mode so a waiting
# process never truncates the holder's line). Returns 1 if still busy after
# $1 seconds.
take_lock() {
  exec 9>>"$LOCK" || die "cannot open $LOCK"
  flock -w "${1:-0}" 9 || return 1
  printf 'pid=%s cmd=%s job=%s since=%s\n' "$$" "$cmd" "$J" "$(date +%s)" >"$LOCK"
}
busy() {
  echo "colab-job: session $S is busy ($(cat "$LOCK" 2>/dev/null)); not touching it." >&2
  exit 7
}
# Lock for start/stop: fail at once if finish holds the session (it may poll
# for hours), otherwise wait up to COLAB_LOCK_WAIT for a short command.
lock_session() {
  take_lock 0 && return
  [[ "$(cat "$LOCK" 2>/dev/null)" == *" cmd=finish "* ]] && { busy_finish; exit 7; }
  take_lock "$LOCK_WAIT" || busy
}
busy_finish() {
  local h; h="$(cat "$LOCK" 2>/dev/null)"; h="${h#pid=}"
  echo "colab-job: finish (pid ${h%% *}) is polling session $S; read its output instead. To end it early, kill -TERM ${h%% *} (it fetches a finished job before stopping and keeps the VM of a running one)." >&2
}

# Sets STATE (READY/RUNNING/DEAD/MISSING/ERROR), RC (READY only) and LOGS.
job_state() {
  local t="${1:-$CALL_T}" out trc
  out="$(CT "$t" exec -s "$S" --timeout 60 --env "JOB=$J" -f "$HERE/remote/job_status.py" 2>&1)"; trc=$?
  out="$(printf '%s\n' "$out" | clean)"
  STATE="$(printf '%s\n' "$out" | grep -oE '^STATUS=(READY|RUNNING|DEAD|MISSING)$' | tail -1 | cut -d= -f2)"
  RC="$(printf '%s\n' "$out" | grep -oE '^RC=[0-9a-z]+$' | tail -1 | cut -d= -f2)"
  LOGS="$(printf '%s\n' "$out" | grep -E '^LOG\| ' || true)"
  if [[ -z "$STATE" ]]; then
    STATE=ERROR
    if (( trc == 124 || trc == 137 )); then
      LOGS="colab exec timed out after ${t}s (local timeout)"
    else
      LOGS="$(printf '%s\n' "$out" | tail -3)"
    fi
  fi
}

write_cache() {
  local tmp="$CACHE.tmp.$$"
  { echo "$STATE ${RC:-}"; echo "AT=$(date +%s)"; if [[ -n "$LOGS" ]]; then printf '%s\n' "$LOGS"; fi; } >"$tmp" \
    && mv -f "$tmp" "$CACHE"
}

stop_vm() {
  [[ $KEEP -eq 1 ]] && { echo "VM kept running (--keep-vm): stop it yourself ($SELF stop -s $S)."; return; }
  echo "Stopping session $S ..."
  CT "$CALL_T" stop -s "$S" 2>&1 | clean | tail -2
  (( PIPESTATUS[0] == 124 || PIPESTATUS[0] == 137 )) \
    && echo "WARNING: colab stop timed out; check with: colab --auth=$COLAB_AUTH sessions"
  CT "$CALL_T" usage 2>&1 | clean | grep -iE 'balance|rate|assignments' || true
}

print_resume() {
  echo "VM KEPT: session $S is still running and billing compute units."
  echo "  Resume (poll again, fetch, stop): $(printf '%q ' "$SELF" finish "${ORIG_ARGS[@]}")"
  echo "  Stop without fetching (VM files are lost): $(printf '%q ' "$SELF" stop -s "$S")"
}

# Zips --results on the VM, downloads it and the log; returns 0 if extracted.
fetch_results() {
  local zip="/content/$J-results.zip" try
  CT "$PACK_T" exec -s "$S" --timeout 600 --env "RESULTS_DIR=$RESULTS" --env "ZIP_PATH=$zip" \
    -f "$HERE/remote/pack_results.py" 2>&1 | clean | grep -E '^PACKED' || true
  CT "$DL_T" download -s "$S" "/content/$J.log" "$OUT/$J.log" >/dev/null 2>&1 || true
  for try in 1 2; do
    rm -f "$OUT/$J-results.zip"
    if CT "$DL_T" download -s "$S" "$zip" "$OUT/$J-results.zip" 2>&1 | clean | tail -1 \
       && [[ -s "$OUT/$J-results.zip" ]]; then
      python3 -I -m zipfile -e "$OUT/$J-results.zip" "$OUT" || return 1
      rm -f "$OUT/$J-results.zip"
      echo "Results in $OUT: $(find "$OUT" -type f | wc -l) files"
      return 0
    fi
    [[ $try -eq 1 ]] && { echo "Download failed; retrying once ..."; sleep 5 9>&-; }
  done
  return 1
}

case "$cmd" in
  start)
    [[ $# -gt 0 ]] || die "start needs -- CMD [ARGS...]"
    lock_session
    argv_hex="$(python3 -c 'import json,sys; print(json.dumps(sys.argv[1:]).encode().hex())' "$@")"
    CT $(( CALL_T + 60 )) exec -s "$S" --timeout 120 --env "JOB=$J" --env "JOB_ARGV_HEX=$argv_hex" \
      --env "JOB_CWD=$CWD" -f "$HERE/remote/start_job.py" 2>&1 | clean
    ;;
  status)
    if ! take_lock 0; then
      holder="$(cat "$LOCK" 2>/dev/null)"
      if [[ "$holder" == *" cmd=finish "* ]]; then
        hpid="${holder#pid=}"; hpid="${hpid%% *}"
        if [[ "$holder" == *" job=$J "* && -s "$CACHE" ]]; then
          at="$(sed -n 's/^AT=//p' "$CACHE")"
          echo "colab-job: finish (pid $hpid) is polling session $S; this is its last poll from $(date -d "@$at" +%H:%M:%S) ($(( $(date +%s) - at ))s ago), not a new check. Read the finish output instead of calling status." >&2
          grep -E '^LOG\| |timed out' "$CACHE" >&2 || true
          head -1 "$CACHE"
          exit 0
        fi
        busy_finish
        exit 7
      fi
      take_lock "$LOCK_WAIT" || busy
    fi
    job_state
    [[ -n "$LOGS" ]] && printf '%s\n' "$LOGS" >&2
    echo "$STATE ${RC:-}"
    ;;
  stop)
    lock_session
    stop_vm
    ;;
  finish)
    [[ -n "$OUT" ]] || die "finish needs -o LOCAL_DIR"
    take_lock 0 || busy
    mkdir -p "$OUT"
    INTERRUPTED="" HANDLED=0 SLEEP_PID=""
    on_signal() {
      if [[ -n "$INTERRUPTED" ]]; then
        echo "Second SIG$1: exiting now."
        exit 8
      fi
      INTERRUPTED="$1"
      echo "[$(date +%H:%M:%S)] SIG$1: fetching first if the job is done, otherwise keeping the VM (send it again to exit now) ..."
      [[ -n "$SLEEP_PID" ]] && kill "$SLEEP_PID" 2>/dev/null
      return 0
    }
    on_exit() {
      local rc=$?
      [[ $HANDLED -eq 1 ]] && return
      echo "finish stopped before the VM was handled (exit $rc)."
      if [[ $STOP_ON_INT -eq 1 ]]; then stop_vm; else print_resume; fi
    }
    trap 'on_signal INT' INT; trap 'on_signal TERM' TERM; trap 'on_signal HUP' HUP
    trap on_exit EXIT
    echo "finish (pid $$): session $S, job $J, status file $CACHE"
    start=$(date +%s) errors=0 ec=0 STATE="" RC="" LOGS=""
    while [[ -z "$INTERRUPTED" ]]; do
      job_state
      write_cache
      now=$(date +%s)
      [[ -n "$LOGS" ]] && printf '%s\n' "$LOGS"
      echo "[$(date +%H:%M:%S)] $J: $STATE ${RC:-} ($(( now - start ))s)"
      case "$STATE" in
        READY|DEAD|MISSING) break ;;
        ERROR) errors=$(( errors + 1 )); (( errors >= 5 )) && { ec=5; break; } ;;
        RUNNING) errors=0 ;;
      esac
      [[ -n "$INTERRUPTED" ]] && break
      (( now - start >= MAXWAIT )) && { echo "TIMEOUT after ${MAXWAIT}s: fetching partial results."; ec=4; break; }
      sleep "$INTERVAL" 9>&- & SLEEP_PID=$!
      wait "$SLEEP_PID"; SLEEP_PID=""
    done
    if [[ -n "$INTERRUPTED" && ! "$STATE" =~ ^(READY|DEAD|MISSING)$ ]]; then
      echo "Checking the job once more (up to ${INT_T}s) ..."
      job_state "$INT_T"; write_cache
      [[ -n "$LOGS" ]] && printf '%s\n' "$LOGS"
      echo "[$(date +%H:%M:%S)] $J: $STATE ${RC:-}"
      if [[ ! "$STATE" =~ ^(READY|DEAD|MISSING)$ ]]; then
        echo "Interrupted by SIG$INTERRUPTED while the job is $STATE: nothing fetched."
        HANDLED=1
        if [[ $STOP_ON_INT -eq 1 ]]; then stop_vm; else print_resume; fi
        echo "FINISH exit=8"
        exit 8
      fi
      ec=0
    fi
    case "$STATE" in
      READY) [[ "$RC" == 0 ]] || ec=3 ;;
      DEAD|MISSING) ec=3 ;;
    esac
    if fetch_results; then
      HANDLED=1
      stop_vm
    elif [[ -n "$INTERRUPTED" && $STOP_ON_INT -ne 1 ]]; then
      echo "Download failed after SIG$INTERRUPTED: keeping the VM so the results are not lost."
      HANDLED=1
      print_resume
      echo "FINISH exit=6"
      exit 6
    else
      echo "Download failed. Without --keep-vm the VM stops now and its files are lost; rerun with --keep-vm to retry the download."
      HANDLED=1
      stop_vm
      (( ec == 0 )) && ec=6
    fi
    [[ -n "$INTERRUPTED" ]] && echo "Interrupted by SIG$INTERRUPTED after the job ended: results fetched before stopping."
    echo "FINISH exit=$ec"
    exit "$ec"
    ;;
  *) die "usage: colab-job.sh {start|status|finish|stop} -s SESSION [-j JOB] ..." ;;
esac
