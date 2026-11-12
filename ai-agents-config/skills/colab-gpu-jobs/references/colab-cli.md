# Colab CLI notes

Summary of what matters from `colab skill` and `colab readme` (bundled with
`google-colab-cli`; run them for the full text), plus what was learned on the
owner's machine. Version checked: 0.8.0, installed with
`uv tool install google-colab-cli` (binary `~/.local/bin/colab`; upgrade with
`colab update --install`).

## Mental model

- A session is a live Jupyter kernel on a rented VM. `new` starts billing,
  `stop` ends it. Kernel state (imports, variables, `os.environ`) persists
  across `exec` calls in the same session.
- Working directory on the VM is `/content`; use absolute paths.
- Every command authenticates, does one thing and exits. Local session state
  is in `~/.config/colab-cli/sessions.json` (do not edit it).

## Authentication

- Global flag before the subcommand: `colab --auth=oauth2 <cmd>`. The default
  `adc` needs `gcloud` Application Default Credentials, which this machine
  does not have.
- First use (or after the token expires): the CLI prints a Google URL, the
  owner approves in the browser and pastes an authorization code. The consent
  screen has unchecked boxes for Colab, Google Drive and Google Cloud; all of
  them must be ticked, or the CLI fails with "Scope has changed ... to openid
  userinfo.profile userinfo.email". The plain prompt echoes the pasted code, so
  use `scripts/colab-login.sh` in the owner's window (hidden prompt via a
  FIFO).
- The token is cached in the OS keyring. Check with `colab --auth=oauth2 sessions`.
- `colab auth` and `colab drivemount` are VM-side and interactive; they do not
  fix CLI auth and an agent must not run them.

## Commands used by this skill

| Command | Notes |
| :--- | :--- |
| `usage` | balance, usage rate per hour, active assignments (read-only, free) |
| `sessions` | server-side sessions; `[?]` marks orphans with no local record |
| `new -s NAME --gpu L4` | starts a billable VM; `--high-mem` for more RAM (ignored on L4) |
| `upload -s NAME LOCAL REMOTE` | one file per call |
| `exec -s NAME -f script.py [--env K=V] [--timeout S]` | sends a local script to the kernel; default `--timeout` 30 s without output, `0` disables it |
| `echo '!cmd' \| colab --auth=oauth2 exec -s NAME` | shell one-liner through IPython `!` (single quotes locally) |
| `ssh -s NAME -- 'cmd'` | one-shot shell (needs `~/.ssh/id_ed25519`, present); bare `ssh` without a session creates a billable VM |
| `download -s NAME REMOTE LOCAL` | one file per call; zip directories first |
| `status -s NAME`, `log -s NAME -n 20` | hardware, IDLE/BUSY, recent events; use when something fails |
| `stop -s NAME` | always, at the end |
| `run --gpu L4 script.py` | new + exec + stop in one call; fine for short scripts whose output is printed, not for long jobs with files to fetch |

Pass untrusted values with `--env NAME=VALUE`, never inside a `!` line or a
`%%bash` cell (IPython expands `{expr}` and `$name` there).

## GPU choice

| GPU | Use |
| :--- | :--- |
| `L4` | default: good price/performance for Cycles and most jobs |
| `T4` | cheaper, slower; fine for small jobs |
| `A100`, `H100` | expensive; only when memory or speed really needs them |
| `G4` | listed by the CLI; not tested |

Exact names only: an unrecognized `--gpu` value silently falls back to A100.
A `400` on `new` with an accelerator means no entitlement for it; try `T4`.

## Cost

- Colab Pro (included in Google AI Pro): 600 compute units. Check the balance
  with `usage` before and after each job and report the difference.
- Measured: 16 Cycles renders (1600x900, 512 samples) on an L4, setup
  included, cost 0.3 units.
- Idle VMs keep billing until `stop`; `colab-job.sh finish` always stops at a
  normal end, but keeps the VM when interrupted while the job runs (exit 8;
  see "Interrupted finish" in `SKILL.md`).

## Recovery

- "Session not found" / 404 / 401 on exec: the backend pruned the VM. Run
  `sessions`, then `new` again (inputs must be uploaded again).
- Wedged kernel: `restart-kernel -s NAME` keeps the VM and files. A job
  started by `colab-job.sh start` runs in its own session and should survive
  it (not tested); check with `colab-job.sh status`.
- Parallel agents: isolate session state with the global `--config <path>`.
