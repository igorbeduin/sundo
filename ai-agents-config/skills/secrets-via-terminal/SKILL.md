---
name: secrets-via-terminal
description: >-
  Handles any step that touches a secret (password, API token, OAuth client
  secret, Bitwarden master password) without the agent ever seeing it: the
  agent writes a small bash script, opens a desktop terminal window running
  it, and the owner types or pastes the secret there; the agent only sees
  non-secret results. Covers saving a new secret in Bitwarden, reading a
  secret from Bitwarden into a pipe (gh secret set, wrangler secret put, a
  config file) or into the owner's view to paste into a dashboard, updating a
  Bitwarden item, and running commands that prompt for a password (sudo,
  logins). Use whenever a task needs a token, password or client secret, the
  Bitwarden vault ("bw", "cofre", "abrir o cofre", "salvar no Bitwarden",
  "pegar a senha do Bitwarden"), or when the user says "abre um terminal para
  eu digitar", "eu colo o secret", "não quero que você veja a senha".
---

# Secrets via Terminal

## Overview

The agent must never read, print, paste or hold a secret in its context. When
a task needs one, the agent prepares everything around it and hands only the
secret step to the owner through a terminal window the agent opens but cannot
see. The pattern was proven on 2026-11-11 (Google OAuth client secret saved to
Bitwarden, then pasted into Cloudflare Zero Trust) and the owner asked to make
it the default.

Requirements on this machine: Bitwarden CLI `bw` (logged in; usually
`locked`), `python3`, a desktop terminal (`gnome-terminal` on Cinnamon). There
is no `jq` and no clipboard CLI; use `python3` for JSON.

## Workflow

1. **Check state without secrets.** `bw status | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["status"])'`
   (never print the whole status: it includes the account email). If
   `unauthenticated`, the script must run `bw login` first.
2. **Pick the pattern** in [`references/script-patterns.md`](references/script-patterns.md):
   store a new item, read into a pipe, show for manual paste, update an item,
   or run a password-prompting command.
3. **Write the script** in the session scratchpad (it holds no secret, only
   names, IDs and URLs). Rules for the script:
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
     pre-filled (`read -r -e -i "$SUGGESTED_NAME"`), so the owner presses
     Enter to accept or edits it. Print the final name in the success line,
     and give the suggested name in the chat instructions too, so the owner
     knows what to search for later.
   - End with a clear success line the owner can recognise.
   - Put multi-line Python in a quoted heredoc
     (`python3 <(cat <<'PY' … PY)`, stdin stays free for the `bw` pipe),
     never inside `python3 -c '…'`, where nested quotes break.
   - Add a `--self-test` mode that runs the parsing on fake JSON from stdin.
   Run `bash -n` and the self-test (fake data, in the agent's Bash tool)
   before launching: a crash in the owner's window wastes a vault unlock.
4. **Open the terminal** with
   `scripts/open-terminal.sh <script> "<window title>"` (from this skill
   directory). It detaches the window, keeps it open until the owner presses
   Enter, and confirms the process started. Do not run the script in the
   agent's own Bash tool: its output would enter the agent's context.
5. **Tell the owner exactly what to do**, as plain final text (not before a
   question dialog, which hides it): what to copy first, what to type in the
   window, what success looks like, what to do after (for example paste into a
   dashboard field and click Save).
6. **Verify without the secret.** Check the effect from the outside: the
   target lists the secret name (`gh secret list`, `wrangler secret list`),
   the dashboard shows the provider saved, the login works. Never snapshot or
   screenshot a browser form that holds a pasted secret before it is saved,
   and never read the clipboard, `/proc/*/environ` or the unlocked vault.
7. **Clean up.** The script contains no secret and lives in `/tmp`, which this
   machine empties at boot (and after 30 days); delete it when the task is
   done if the owner prefers.

## Honesty about the guarantee

The agent runs as the owner's user, so while the window is open or the vault
is unlocked it technically could reach the secret (clipboard, process memory,
vault). The protection is that it does not, and every tool call is visible in
the transcript. Say so if the owner asks; offer rotating the secret afterwards
when they want a hard guarantee.

## Common Mistakes

1. Running the script through the agent's Bash tool instead of the owner's
   window.
2. Passing the secret as an argument (`bw create item "$JSON"` with the
   secret inside, `gh secret set -b "$S"`); use stdin or env.
3. Letting `bw create item` / `bw get item` print the full JSON.
4. Taking a page snapshot of a form after the owner pasted the secret.
5. Forgetting `bw lock` (the trap) or leaving `BW_SESSION` exported in a
   shell the agent controls.
6. Asking the owner to paste the secret into the chat.
7. Launching an untested script: on 2026-11-11 a `python3 -c '…'` with an
   escaped quote inside an f-string crashed after the unlock (SyntaxError,
   then `bw` EPIPE). Self-test with fake data first.
