#!/usr/bin/env bash
# Background jobs on a Colab session: start without blocking, poll a sentinel
# file, fetch the results and ALWAYS stop the VM.
#
#   colab-job.sh start  -s SESSION -j JOB [--cwd DIR] -- CMD [ARGS...]
#   colab-job.sh status -s SESSION -j JOB
#   colab-job.sh finish -s SESSION -j JOB -o LOCAL_DIR [--results /content/out]
#                       [--max-wait 3600] [--interval 30] [--keep-vm]
#   colab-job.sh stop   -s SESSION
#
# start   runs remote/start_job.py: CMD runs detached on the VM, output in
#         /content/JOB.log, exit code in /content/JOB.done when it ends.
# status  prints the job state (READY/RUNNING/DEAD/MISSING) and the log tail.
# finish  polls until READY/DEAD/MISSING or --max-wait, then zips --results on
#         the VM, downloads and unzips it into LOCAL_DIR (plus JOB.log), stops
#         the session (unless --keep-vm) and prints the compute-unit balance.
#         It fetches and stops on timeout and on errors too. Run it in the
#         background (Bash run_in_background); it can take as long as the job.
#         Exit: 0 ok, 3 job failed/dead/missing, 4 timeout, 5 too many poll
#         errors, 6 download failed.
#
# Env: COLAB (CLI path, default `colab` on PATH or ~/.local/bin/colab),
#      COLAB_AUTH (default oauth2; no gcloud/ADC on the owner's machine).
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COLAB="${COLAB:-$(command -v colab || echo "$HOME/.local/bin/colab")}"
COLAB_AUTH="${COLAB_AUTH:-oauth2}"
C() { "$COLAB" --auth="$COLAB_AUTH" "$@"; }
die() { echo "colab-job: $*" >&2; exit 2; }
clean() { tr -d '\r' | sed 's/\x1b\[[0-9;?]*[A-Za-z]//g'; }

cmd="${1:-}"; shift || true
S="" J="" OUT="" RESULTS="/content/out" MAXWAIT=3600 INTERVAL=30 KEEP=0 CWD="/content"
while [[ $# -gt 0 ]]; do
  case "$1" in
    -s) S="$2"; shift 2 ;;
    -j) J="$2"; shift 2 ;;
    -o) OUT="$2"; shift 2 ;;
    --results) RESULTS="$2"; shift 2 ;;
    --max-wait) MAXWAIT="$2"; shift 2 ;;
    --interval) INTERVAL="$2"; shift 2 ;;
    --keep-vm) KEEP=1; shift ;;
    --cwd) CWD="$2"; shift 2 ;;
    --) shift; break ;;
    *) die "unknown option: $1" ;;
  esac
done
[[ -n "$S" ]] || die "-s SESSION is required"
[[ "$cmd" == stop || "$J" =~ ^[A-Za-z0-9._-]+$ ]] || die "-j JOB is required ([A-Za-z0-9._-]+)"

# Prints "<STATE> <RC>" (RC only for READY); log tail goes to stderr.
job_state() {
  local out state rc
  out="$(C exec -s "$S" --timeout 60 --env "JOB=$J" -f "$HERE/remote/job_status.py" </dev/null 2>&1 | clean)"
  state="$(printf '%s\n' "$out" | grep -oE '^STATUS=(READY|RUNNING|DEAD|MISSING)$' | tail -1 | cut -d= -f2)"
  rc="$(printf '%s\n' "$out" | grep -oE '^RC=[0-9a-z]+$' | tail -1 | cut -d= -f2)"
  printf '%s\n' "$out" | grep -E '^LOG\| ' >&2 || true
  [[ -n "$state" ]] || { printf '%s\n' "$out" | tail -3 >&2; echo "ERROR"; return; }
  echo "$state ${rc:-}"
}

stop_vm() {
  [[ $KEEP -eq 1 ]] && { echo "VM kept running (--keep-vm): stop it yourself."; return; }
  echo "Stopping session $S ..."
  C stop -s "$S" </dev/null 2>&1 | clean | tail -2
  C usage </dev/null 2>&1 | clean | grep -iE 'balance|rate|assignments' || true
}

case "$cmd" in
  start)
    [[ $# -gt 0 ]] || die "start needs -- CMD [ARGS...]"
    argv_hex="$(python3 -c 'import json,sys; print(json.dumps(sys.argv[1:]).encode().hex())' "$@")"
    C exec -s "$S" --timeout 120 --env "JOB=$J" --env "JOB_ARGV_HEX=$argv_hex" \
      --env "JOB_CWD=$CWD" -f "$HERE/remote/start_job.py" </dev/null 2>&1 | clean
    ;;
  status)
    job_state
    ;;
  stop)
    stop_vm
    ;;
  finish)
    [[ -n "$OUT" ]] || die "finish needs -o LOCAL_DIR"
    mkdir -p "$OUT"
    trap stop_vm EXIT
    start=$(date +%s) errors=0 ec=0
    while :; do
      read -r state rc <<<"$(job_state)"
      now=$(date +%s)
      echo "[$(date +%H:%M:%S)] $J: $state ${rc:-} ($(( now - start ))s)"
      case "$state" in
        READY) [[ "$rc" == 0 ]] || ec=3; break ;;
        DEAD|MISSING) ec=3; break ;;
        ERROR) errors=$(( errors + 1 )); (( errors >= 5 )) && { ec=5; break; } ;;
        RUNNING) errors=0 ;;
      esac
      (( now - start >= MAXWAIT )) && { echo "TIMEOUT after ${MAXWAIT}s: fetching partial results."; ec=4; break; }
      sleep "$INTERVAL"
    done
    zip="/content/$J-results.zip"
    C exec -s "$S" --timeout 600 --env "RESULTS_DIR=$RESULTS" --env "ZIP_PATH=$zip" \
      -f "$HERE/remote/pack_results.py" </dev/null 2>&1 | clean | grep -E '^PACKED' || true
    C download -s "$S" "/content/$J.log" "$OUT/$J.log" </dev/null >/dev/null 2>&1 || true
    if C download -s "$S" "$zip" "$OUT/$J-results.zip" </dev/null 2>&1 | clean | tail -1 \
       && [[ -s "$OUT/$J-results.zip" ]]; then
      python3 -I -m zipfile -e "$OUT/$J-results.zip" "$OUT" && rm -f "$OUT/$J-results.zip"
      echo "Results in $OUT: $(find "$OUT" -type f | wc -l) files"
    else
      echo "Download failed. Without --keep-vm the VM stops now and its files are lost; rerun with --keep-vm to retry the download."
      (( ec == 0 )) && ec=6
    fi
    echo "FINISH exit=$ec"
    exit "$ec"
    ;;
  *) die "usage: colab-job.sh {start|status|finish|stop} -s SESSION [-j JOB] ..." ;;
esac
