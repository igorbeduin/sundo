---
name: colab-gpu-jobs
description: >-
  Runs heavy GPU jobs on the owner's Google Colab (Colab Pro, included in
  Google AI Pro) from the terminal with the `colab` CLI: checks the
  compute-unit balance, handles the oauth2 login through the owner's terminal
  window, starts a GPU VM (L4 by default), uploads inputs, runs the job in the
  background with a sentinel file, fetches the results, always stops the VM
  and reports the units spent. First recipe: Blender Cycles renders on the GPU
  (OptiX, OIDN denoiser). Use when the user mentions Google Colab, Colab Pro,
  "usar meu colab", "roda no Colab", "renderizar no Colab", "render na GPU",
  "render pesado", GPU render, Blender render on GPU, compute units,
  "unidades de computação", a job too heavy for the laptop, or when a render
  or other long CPU/GPU job is about to run locally on the owner's weak
  machine.
---

# Colab GPU Jobs

## Overview

The owner's laptop is weak (a Cycles render that takes ~7 min there takes
~24 s on a Colab L4). The owner has Colab Pro through Google AI Pro
(200 compute units a month; each grant expires after 90 days, so the balance
plateaus near 600). The account runs **at most 2 GPU sessions at once**,
shared by every agent and chat. This skill runs a job on a rented Colab VM with
the `google-colab-cli` (`colab`), keeps cost under control and brings the
results back. Proven end to end on 2026-11-12 (16 Blender renders on an L4,
0.3 units).

Before a long local render or other heavy job, ask the owner whether to run it
on Colab instead. Quick work (Workbench previews, plan views, small scripts)
stays local.

Files in this skill (paths relative to this directory):

| File | Role |
| :--- | :--- |
| `scripts/colab-login.sh` | oauth2 login in the owner's window, code read hidden |
| `scripts/colab-job.sh` | `start` / `status` / `finish` / `stop` for background jobs |
| `scripts/remote/*.py` | sent to the VM kernel by `colab-job.sh` (start, status, zip) |
| `scripts/blender/setup_blender.py` | installs Blender on the VM |
| `scripts/blender/render_jobs.py` | renders a JSON list of shots with Cycles on the GPU |
| `references/colab-cli.md` | CLI facts, auth, GPU choice, cost and units, 2-session cap, recovery |
| `references/blender-render.md` | Blender recipe, timings, variants, pitfalls, scene preparation lessons |
| `references/example-ape-502.md` | a real `jobs.json` (apartment renders) |

## Rules

1. Always pass `--auth=oauth2` before the subcommand
   (`colab --auth=oauth2 <cmd>`). There is no `gcloud` here, so the default
   `adc` fails. The scripts do this for you (`COLAB_AUTH`).
2. Always name the session (`-s <name>`) and always stop it at the end, also
   after errors and timeouts. Idle VMs burn units.
3. Check `colab --auth=oauth2 usage` before and after; tell the owner the
   units spent.
4. Never block on a long `colab exec`; start the job in the background and
   poll the sentinel file (`colab-job.sh`).
5. Never `pkill -f '<pattern>'` locally with a pattern that is also in your
   own command line: it killed the agent's own shell twice. Stop a background
   task with `TaskStop` or kill by PID.
6. Never put the owner's e-mail or tokens in files, logs or chat.
7. Never run `colab-job.sh status`, a raw `colab exec` or any other `colab`
   command on a session while `finish` is polling it: concurrent execs on one
   kernel hung for minutes (issue #29). Read the `finish` output instead.
   `colab-job.sh` enforces this with a per-session lock: `status` then prints
   finish's last poll from its status file, and `start`/`stop` exit 7.
9. Plan for at most 2 GPU sessions in total across all agents (the account
   cap). A third `new` fails with "Allocation refused (precondition failed)
   ... too many active sessions"; retry it every 60 s instead of giving up
   (a slot came back after 5 to 16 min on 2026-11-12). Split a batch across
   2 sessions only when it exceeds ~20 min of GPU: setup costs ~1.5 min per
   session and waiting for a slot usually costs more than it saves.
8. Never kill `finish` to "unblock" it. Every `colab` call has a local
   timeout, so it cannot hang forever. If you must end it early, send
   `kill -TERM <pid>` (the pid is on the first line of its output; see
   Interrupted finish below), not `TaskStop`, which may not let it clean up.

## Workflow

1. **Check auth and balance (free, read-only).**
   `colab --auth=oauth2 usage` (`~/.local/bin/colab` if not on `PATH`).
   It prints the balance, the usage rate and active assignments. If it fails
   with an auth error, go to step 2; if a session is already active, ask the
   owner before touching it (it may be someone else's work).
2. **Login, only when needed.** Use the `owner-terminal` skill:
   `~/.config/ai-agents/ai-agents-config/skills/owner-terminal/scripts/open-terminal.sh <this-skill>/scripts/colab-login.sh "Login do Google Colab" <scratchpad>/owner`.
   Then tell the owner, as plain final text: open the link, choose the Google
   AI Pro account, **tick every permission box** (Colab, Google Drive, Google
   Cloud, or "Selecionar tudo"; unchecked boxes fail with "Scope has changed
   ... openid userinfo.profile userinfo.email"), copy the code and paste it in
   the window (it stays hidden), wait for `PRONTO`. Wait for
   `<scratchpad>/owner/colab-login.exit` in a background command, then verify
   with `colab --auth=oauth2 sessions` and `usage`. The token is cached in the
   OS keyring, so later runs need no login.
3. **Plan and estimate.** Pick the GPU (`L4` by default, see
   `references/colab-cli.md`), estimate time and units from the measured
   numbers (L4 ~1.94 units/h), check `Active assignments` in `usage` (rule 9)
   and tell the owner before a job that will cost more than a few units.
4. **Create the session.** `colab --auth=oauth2 new -s <name> --gpu L4`.
   Use exact GPU names; an unknown one silently becomes an A100. When the
   account is at its cap, loop `new` every 60 s in a background command.
5. **Set up and upload.** `colab --auth=oauth2 upload -s <name> <local> /content/<file>`
   for each input. Setup scripts run with
   `colab --auth=oauth2 exec -s <name> --timeout 900 -f <script.py>` (the
   default `--timeout` is 30 s without output). For Blender:
   `BLENDER_VERSION` must match the local version (`--env BLENDER_VERSION=5.2.0`
   with `scripts/blender/setup_blender.py`); see `references/blender-render.md`.
   The first exec right after `new` sometimes dies with "RuntimeError:
   Connection was lost" and the CLI then hangs while the kernel is fine: wrap
   it in a short local `timeout` (~240 s for a ~40 s setup), and on failure
   retry it until the output shows the expected marker (`BLENDER_BIN=`);
   test the output, not `$?`, when piping through `tail`.
6. **Start the job in the background.**
   `scripts/colab-job.sh start -s <name> -j <job> -- <command> [args...]`
   (output in `/content/<job>.log`, exit code in `/content/<job>.done`).
7. **Finish: poll, fetch, stop.** In a background Bash command
   (`run_in_background`):
   `scripts/colab-job.sh finish -s <name> -j <job> -o <local-dir> --results /content/out --max-wait <s> --interval 30`.
   It polls `STATUS=` lines (never a log word), zips `--results` on the VM,
   downloads and unzips into `<local-dir>` (plus `<job>.log`), stops the VM
   and prints the balance. Exit codes: 0 ok, 3 job failed, 4 timeout,
   5 poll errors, 6 download failed, 7 session busy, 8 interrupted while the
   job was running. A normal end (0, 3, 4, 5, 6) always stops the VM. Each
   `colab` call is bounded by a local `timeout` (`COLAB_CALL_TIMEOUT`, 120 s;
   a timed-out poll counts as a poll error). Check the log on non-zero.
   For long batches pass `--keep-vm`: on 2026-11-12 the pack step hung on one
   VM and, without it, the VM stopped and 8 renders were lost. With the VM
   kept, fetch file by file (`colab ls` / `colab download`, which work even
   when `exec` is wedged), then `colab-job.sh stop -s <name>`.
8. **Confirm it stopped and report.** `colab --auth=oauth2 sessions` must
   list no session of yours. Tell the owner, in Portuguese, what ran, how long,
   where the results are and the units spent (balance before minus after,
   valid only when no other agent had a session meanwhile; otherwise
   VM minutes x 1.94/h).
   When the result is visual, open the images on screen for the owner.

## Interrupted finish

`finish` traps SIGTERM, SIGINT and SIGHUP (a background process may ignore
SIGINT, so use `kill -TERM <pid>`). It never stops a VM before its results are
safe:

- Job already done (`READY`, `DEAD`, `MISSING`, checked once more within
  `COLAB_INTERRUPT_TIMEOUT`, 60 s): it packs and downloads, then stops the VM.
- Job still running or state unknown: it fetches nothing, **keeps the VM**,
  prints `VM KEPT` with the exact resume and stop commands, and exits 8. Pass
  `--stop-on-interrupt` (or `COLAB_STOP_ON_INTERRUPT=1`) to stop it instead.
- A second signal, or an unexpected exit, also keeps the VM and prints the
  same commands.

To resume, run the printed `colab-job.sh finish ...` again in the background
(the job keeps running on the VM meanwhile). If the owner does not want the
results, run the printed `colab-job.sh stop -s <name>`. Either way, a kept VM
bills until it is stopped, so never leave exit 8 unhandled.

## Common Mistakes

1. Omitting `--auth=oauth2` (ADC error) or putting it after the subcommand.
2. Forgetting `colab stop` after a failure: the VM keeps billing.
3. Polling with a fragile regex over `colab exec` output and missing the
   end of the job: use `colab-job.sh` (exact `STATUS=` line, sentinel file,
   max wait).
4. Running Blender setup with the default 30 s exec timeout: the download
   alone takes ~26 s.
5. Using the OptiX denoiser on the VM (fails); use OpenImageDenoise.
6. Bare `colab ssh` with no session: it creates a billable runtime.
7. Uploading a `.blend` whose textures are external files: they are missing
   on the VM (pack them first, see `references/blender-render.md`).
8. Starting a long local render without asking, on a machine that is ~15x
   slower than an L4.
9. Calling `status` (or `colab exec`) while `finish` polls the same session,
   then killing `finish` to unblock it: on 2026-11-12 the old trap stopped the
   VM before the download and 16 renders were lost. Read the `finish` output.
10. Ending the turn after a `finish` exit 8 without resuming or stopping:
    the VM keeps billing.
11. Starting 3 or more GPU sessions in parallel (several agents each asking
    for 2 or 3): most `new` calls are refused and agents wait for slots.
12. Waiting on a setup `exec` that printed "Connection was lost": it will
    not exit by itself; kill it by PID and retry (Workflow step 5).
