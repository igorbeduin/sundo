# Runs in the Colab kernel (colab exec -f): starts a long job in the
# background and returns at once, so `colab exec` never blocks on it.
#
# Environment (pass with `colab exec --env KEY=VALUE`):
#   JOB       job id, [A-Za-z0-9._-]+ (files: <JOB_DIR>/<JOB>.log/.pid/.done)
#   JOB_ARGV  JSON list with the command, e.g. '["/content/blender/blender","-b","x.blend"]'
#   JOB_ARGV_HEX  the same JSON, hex-encoded (what colab-job.sh sends; no quoting issues)
#   JOB_CWD   working directory (default /content)
#   JOB_DIR   where the .log/.pid/.done files go (default /content)
#
# When the command ends, <JOB>.done holds its exit code (written atomically).
# Poll it with `colab-job.sh finish`; never parse the log for a "DONE" word.
import json
import os
import re
import subprocess

job = os.environ["JOB"]
if not re.fullmatch(r"[A-Za-z0-9._-]+", job):
    raise SystemExit(f"invalid JOB: {job!r}")
raw = os.environ.get("JOB_ARGV_HEX")
argv = json.loads(bytes.fromhex(raw).decode() if raw else os.environ["JOB_ARGV"])
if not isinstance(argv, list) or not argv or not all(isinstance(a, str) for a in argv):
    raise SystemExit("JOB_ARGV must be a non-empty JSON list of strings")
cwd = os.environ.get("JOB_CWD", "/content")
base = os.path.join(os.environ.get("JOB_DIR", "/content"), job)

old_pid = base + ".pid"
if os.path.exists(old_pid) and not os.path.exists(base + ".done"):
    pid = int(open(old_pid).read().strip() or 0)
    if pid and os.path.exists(f"/proc/{pid}"):
        raise SystemExit(f"job {job} is already running (pid {pid})")
for ext in (".done", ".done.tmp", ".pid", ".log"):
    if os.path.exists(base + ext):
        os.remove(base + ext)

wrapper = '"$@"; rc=$?; echo "$rc" > "$DONE.tmp"; mv "$DONE.tmp" "$DONE"'
log = open(base + ".log", "w")
p = subprocess.Popen(
    ["/bin/sh", "-c", wrapper, "job", *argv],
    stdout=log,
    stderr=subprocess.STDOUT,
    stdin=subprocess.DEVNULL,
    cwd=cwd,
    env={**os.environ, "DONE": base + ".done"},
    start_new_session=True,
)
with open(base + ".pid", "w") as f:
    f.write(str(p.pid))
print(f"STARTED {job} pid={p.pid} log={base}.log", flush=True)
