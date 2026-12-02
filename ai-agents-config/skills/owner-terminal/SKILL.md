---
name: owner-terminal
description: >-
  Hands a step to the owner through a desktop terminal window the agent opens
  but never sees, for anything the agent must not or cannot do itself: typing
  or pasting a secret (password, API token, OAuth client secret, Bitwarden
  master password), commands that prompt for a password (sudo, apt, logins),
  repairing the machine and retrying a failed step, and actions the owner
  chooses to run personally after the agent was blocked or that are
  destructive or external (deleting remote branches, pushing, dashboards via
  CLI). The window reports back only an exit code (and a log when no secret is
  involved), so the agent continues on its own. Covers Bitwarden save, read
  into a pipe, show for manual paste and update. Use whenever a task needs a
  token, password or client secret, the Bitwarden vault ("bw", "cofre",
  "abrir o cofre", "salvar no Bitwarden", "pegar a senha do Bitwarden"), sudo
  or a password prompt, or when the user says "abre um terminal para eu
  digitar", "eu colo o secret", "não quero que você veja a senha", "roda no
  meu terminal", "eu confirmo no terminal", "eu mesmo rodo", or runs
  /owner-terminal (formerly /secrets-via-terminal).
---

# Owner Terminal

## Overview

Some steps belong to the owner, not the agent: a secret the agent must never
hold, a password prompt the agent has no terminal for, a system repair, or an
action the agent was blocked from or should not take alone. The agent prepares
everything around the step and hands only that step to the owner, in a
terminal window the agent opens but cannot see. The window writes the step's
exit code to a file, so the agent can wait for it and continue.

Proven on 2026-11-11:

- Google OAuth client secret saved to Bitwarden, then pasted into Cloudflare
  Zero Trust (secret patterns).
- `npx playwright install --with-deps` inside a local CI run: `sudo` needs a
  password, and the agent's background shell has no terminal (owner step).
- That step failed on an interrupted `dpkg`; a read-only diagnosis, then
  `sudo dpkg --configure -a` plus the retry in one window (repair and retry).
- `git push origin --delete` on four merged branches, denied to the agent by
  auto mode; the owner chose to run it, with a typed confirmation (owner-
  confirmed action).

Requirements on this machine: a desktop terminal (`gnome-terminal` on
Cinnamon), `python3`, and for secrets the Bitwarden CLI `bw` (logged in;
usually `locked`). There is no `jq` and no clipboard CLI; use `python3` for
JSON.

## Pick the pattern

| The step | Pattern (`references/script-patterns.md`) | Tool |
| :--- | :--- | :--- |
| Save, read, show or update a secret | 1-4 | a script with the Bitwarden header |
| A command that prompts for a password (sudo, logins) | 5 | `run-owner-step.sh` |
| A step failed because the machine is broken | 6 | read-only diagnosis, then `run-owner-step.sh` twice |
| An action the agent was denied, or a destructive or external action the owner wants to run personally | 7 | `run-owner-step.sh --confirm` |

## Workflow

1. **Check state without secrets.** For Bitwarden:
   `bw status | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["status"])'`
   (never print the whole status: it includes the account email). If
   `unauthenticated`, the script must run `bw login` first. For a failed
   command, diagnose read-only first (logs, `--dry-run`, status commands that
   need no root).
2. **Prepare the step.**
   - Owner steps without a secret (patterns 5-7): use
     `scripts/run-owner-step.sh`. It prints the explanation and the messages
     that are normal, optionally asks for a typed `sim`, runs the command and
     writes `<result-dir>/<name>.exit` (and `<name>.log` with `--log`). It
     ends with `PRONTO` or `FALHOU`. `--confirm` always takes the plan text
     (`--confirm "<what will happen and why it is safe>" -- <command>`); a
     missing, empty or `--`-prefixed value is rejected with exit 2, as is any
     other option left without its value. Run the same arguments with
     `--self-test` first: it parses them and exits 2 on such a mistake.
   - Secret steps (patterns 1-4): write a script in the session scratchpad
     (it holds no secret, only names, IDs and URLs), with these rules:
     - `set -euo pipefail`; never `set -x`.
     - Unlock with `BW_SESSION="$(bw unlock --raw)"` and `trap 'bw lock' EXIT`.
     - Read secrets with `read -r -s`, ask twice when the owner pastes a new
       value, and pass them through environment variables or stdin, never as
       command arguments (argv is visible in `ps`).
     - Filter every command output that could echo the secret (`bw create`,
       `bw get item`) through `python3` printing only non-secret fields.
     - **Naming a new item:** suggest a searchable name
       (`<project> - <service> <kind> (<where it is used>)`, for example
       `gabi.archive - Google OAuth (Cloudflare Access)`) and prompt with it
       pre-filled (`read -r -e -i "$SUGGESTED_NAME"`). Print the final name in
       the success line and give it in the chat instructions too.
     - Put multi-line Python in a quoted heredoc
       (`python3 <(cat <<'PY' … PY)`, stdin stays free for the `bw` pipe),
       never inside `python3 -c '…'`, where nested quotes break.
     - Add a `--self-test` mode that runs the parsing on fake JSON from stdin.
     - End with a clear success line, and write an `.exit` file when the
       agent has to continue after it.
   Run `bash -n` and the self-test (fake data, in the agent's Bash tool)
   before launching: a crash in the owner's window wastes a vault unlock or a
   sudo prompt.
3. **Open the terminal** with
   `scripts/open-terminal.sh <script> "<window title>" [script args...]`
   (from this skill directory). It detaches the window and keeps it open
   until the owner presses Enter. The window's own shell writes a marker
   before the script starts and the script's exit code when it ends, and
   `open-terminal.sh` reads only those files (a process search would match
   the agent's own shell, whose command line holds the script path):
   - exit 0, `Terminal opened ... (step running)` or `(... finished with
     exit=0)`: tell the owner what to do.
   - exit 2, `no terminal window started the script`: no window exists; do
     not send the owner to look for one. Check the display and the terminal.
   - exit 3, `ended right away with exit=N`: the step died at once (a bad
     option, a missing file); the window shows the error. Fix the call and
     launch again; never report this as opened.
   Never run the script in the agent's own Bash tool: its output would enter
   the agent's context, and a password prompt would fail there.
4. **Wait for the result when the work continues after the step.** Start a
   background command that waits for the exit file and then runs the rest,
   for example
   `until [ -f "$DIR/<name>.exit" ]; do sleep 5; done; echo "exit=$(cat "$DIR/<name>.exit")"; <next steps>`.
   Do not chain the next steps to a fixed sleep or poll the window.
5. **Tell the owner exactly what to do**, as plain final text (not before a
   question dialog, which hides it): the window title, what to type, which
   messages are normal (say it in the chat too, for example "the Playwright
   BEWARE line is expected on Linux Mint"), what success looks like (`PRONTO`),
   and what to do after (press Enter to close, paste into a dashboard and
   save).
6. **Verify from the outside.** Read the `.exit` file (and the `.log` only for
   steps without a secret). Check the effect: the target lists the secret
   name (`gh secret list`, `wrangler secret list`), the dashboard shows the
   value saved, `git branch -r` no longer lists the deleted branches, the
   retried command now passes. Never snapshot or screenshot a browser form
   that holds a pasted secret before it is saved, and never read the
   clipboard, `/proc/*/environ` or the unlocked vault.
7. **Clean up.** Scripts and result files contain no secret and live in the
   session scratchpad under `/tmp`, which this machine empties at boot (and
   after 30 days); delete them when the task is done if the owner prefers.

## Owner-confirmed actions: the guardrail

Pattern 7 exists so the owner can act, not so the agent can get around a
permission decision. It is only valid when all of these hold:

1. The agent stopped, said in the chat what it tried, that it was denied (or
   why the action is the owner's), and what the command does.
2. The owner chose, in the chat, to run it personally (a reply, a question
   tool answer, or invoking this skill right after the agent's explanation).
3. The window prints the plan, re-checks the preconditions at run time (the
   branches still exist and are merged, the target is the expected one) and
   runs only after the owner types `sim`.

Never open a pattern 7 window on the agent's own initiative after a denial,
never hide extra commands in it, and never use it for something the owner's
rules forbid outright. A cancelled window writes exit `130`; treat it as "the
owner said no".

## Honesty about the guarantee

The agent runs as the owner's user, so while the window is open or the vault
is unlocked it technically could reach the secret (clipboard, process memory,
vault) or the sudo session. The protection is that it does not, and every
tool call is visible in the transcript. Say so if the owner asks; offer
rotating the secret afterwards when they want a hard guarantee.

## Common Mistakes

1. Running the script through the agent's Bash tool instead of the owner's
   window (output enters the context; `sudo` fails without a terminal: "a
   terminal is required to read the password").
2. Passing a secret as an argument (`bw create item "$JSON"` with the secret
   inside, `gh secret set -b "$S"`, or inside `run-owner-step.sh -- …`); use
   stdin or env.
3. Letting `bw create item` / `bw get item` print the full JSON.
4. Taking a page snapshot of a form after the owner pasted the secret.
5. Forgetting `bw lock` (the trap) or leaving `BW_SESSION` exported in a
   shell the agent controls.
6. Asking the owner to paste the secret into the chat.
7. Launching an untested script: on 2026-11-11 a `python3 -c '…'` with an
   escaped quote inside an f-string crashed after the unlock (SyntaxError,
   then `bw` EPIPE). Self-test with fake data first.
8. Not saying which warnings are normal: the owner stops at a harmless
   `BEWARE` line and asks whether something broke.
9. Retrying a failed owner step without diagnosing it first, or repairing the
   machine (`dpkg --configure -a`, package installs) without the owner's OK.
10. Running a background job that competes with the owner's step (an E2E
    suite while `apt` runs in the window): timing-sensitive tests can flake.
11. `--confirm` without the plan (`--confirm -- git push ...`): on
    2026-12-02 the parser took `--` as the plan, the step died with
    "opção desconhecida", and the old `open-terminal.sh` still printed
    "Terminal opened" because its `pgrep -f` matched the agent's own shell.
    Both are fixed; `scripts/test-owner-terminal.sh` (add `--live` to open
    real windows) is the regression test after any change to these scripts.
12. Writing a script that contains its own heredoc through an outer
    `<<'EOF'` in the agent's shell: the inner `EOF` line ends the outer one
    and the rest runs as commands in the agent's shell (happened on
    2026-11-11; nothing ran only because `$DIR` was empty). Write owner
    scripts with the file tool, or use a delimiter that cannot occur inside.
