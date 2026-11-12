# Runs in the Colab kernel (colab exec -f, --env JOB=<id>): prints one
# machine-readable status line plus the last log lines. finish-job.sh greps
# for the exact line "STATUS=<state>"; do not change the format.
#   STATUS=READY    finished; next line RC=<exit code>
#   STATUS=RUNNING  still running
#   STATUS=DEAD     process gone without writing .done (killed, VM reset)
#   STATUS=MISSING  no such job on this VM
import os

job = os.environ["JOB"]
tail = int(os.environ.get("JOB_TAIL", "3"))
base = os.path.join(os.environ.get("JOB_DIR", "/content"), job)

if os.path.exists(base + ".done"):
    print("STATUS=READY")
    print("RC=" + (open(base + ".done").read().strip() or "unknown"))
elif os.path.exists(base + ".pid"):
    pid = int(open(base + ".pid").read().strip() or 0)
    print("STATUS=RUNNING" if pid and os.path.exists(f"/proc/{pid}") else "STATUS=DEAD")
else:
    print("STATUS=MISSING")

if tail and os.path.exists(base + ".log"):
    with open(base + ".log", errors="replace") as f:
        lines = [l.rstrip("\r\n") for l in f.read().splitlines() if l.strip()]
    for l in lines[-tail:]:
        print("LOG| " + l[-300:])
