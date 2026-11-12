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
| `usage` | balance, usage rate per hour, active assignments (read-only, free; safe while a job runs) |
| `sessions` | server-side sessions; `[?]` marks orphans with no local record (safe while a job runs) |
| `ls -s NAME [path]` | lists files on the VM through the contents API (default `content`); works when `exec` is wedged |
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

- Compute units come with the Google AI Pro plan: **200 units a month**
  (Google One AI plans page, checked 2026-11-12: AI Plus 50, AI Pro 200,
  Ultra 1,000 or 2,000). The grant arrives around the plan's renewal day
  (the 4th of each month for the owner).
- Expiry: colab.research.google.com/signup states "As unidades de computação
  expiram após 90 dias" (for Pay As You Go and Colab Pro/Pro+; it does not
  say so explicitly for AI-plan units, but the observed balance matches).
  So the balance plateaus near 600 (three monthly grants); it was 598.4 on
  2026-11-12. Unused units are lost, so spending them on renders is cheap.
- `usage` shows the balance, the usage rate per hour and `Active
  assignments`. An L4 costs **~1.94 units/hour** while assigned (rate 3.88/h
  with two L4 sessions).
- The balance is shared: when other agents have sessions, balance deltas
  cannot be attributed to one session. Estimate from VM minutes x 1.94/h.
- Measured on an L4: 16 Cycles renders (1600x900, 512 samples) with setup,
  0.3 units; 20 renders in an ~18 min session, ~0.6 units; ~26 min of L4,
  ~0.85 units.
- Idle VMs keep billing until `stop`; `colab-job.sh finish` always stops at a
  normal end, but keeps the VM when interrupted while the job runs (exit 8;
  see "Interrupted finish" in `SKILL.md`).

## Concurrent sessions (account cap)

- The account gets **at most 2 concurrent GPU assignments**, shared by every
  agent, chat and session (seen four times on 2026-11-12 with L4). A third
  `new` fails with "Allocation refused (precondition failed) ... too many
  active sessions, or a temporary usage or capacity limit"; `usage` then
  shows `Active assignments: 2`.
- The refusal is temporary: a `new` retried every 60 s in a background loop
  got a slot as soon as another session stopped (after 5, 8 and 16 min).
  Alternative: loop on `sessions` until fewer than 2 GPU sessions are listed,
  then launch.
- Plan for 2 sessions in total across all agents (one per agent, or a
  central queue with 2 workers). A batch of ~10 min of GPU is best rendered
  in one session; split only above ~20 min of GPU.

## Launching several sessions

A small `launch.sh <session>` per session that runs `new` -> setup exec ->
`upload` of the inputs -> `colab-job.sh start`, started with `nohup` (one per
session), brought 2 sessions up in parallel in ~1.5 min each. Give the job
script a shard argument so one input file serves every session, either a list
of shot names (`render_jobs.py` accepts names after `jobs.json`) or
`<part> <nparts>` with "render shot i when i % nparts == part".

## Recovery

- "Session not found" / 404 / 401 on exec: the backend pruned the VM. Run
  `sessions`, then `new` again (inputs must be uploaded again).
- "RuntimeError: Connection was lost" on the first exec right after `new`
  (seen twice on 2026-11-12, ~40 s in): the websocket dropped, the kernel was
  fine (a tiny `print("PING_OK")` exec answered at once), but the CLI process
  hung. Kill it by PID, then retry the exec (or `stop` and start a fresh
  session). Always bound the setup exec with a local `timeout`.
- Two execs on one session at the same time can both hang for minutes, even
  with `--timeout 60`. After an exec is SIGKILLed mid-call, later execs on
  that session may keep hanging. The contents API still works: `colab ls -s
  NAME content` and `colab download` fetch results file by file without exec.
- Pack step hang: on one VM `finish` saw `READY`, then the zip exec gave no
  output for the whole `COLAB_PACK_TIMEOUT` (660 s) while other sessions
  packed fine. Run long batches with `finish --keep-vm`, so a failed pack
  can be recovered with `ls` / `download`, then stop the VM.
- Wedged kernel: `restart-kernel -s NAME` keeps the VM and files. A job
  started by `colab-job.sh start` runs in its own session and should survive
  it (not tested); check with `colab-job.sh status`.
- Parallel agents: isolate session state with the global `--config <path>`.
