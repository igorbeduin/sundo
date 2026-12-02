# Script patterns

Patterns 1-4 handle secrets and start with the same Bitwarden header. Patterns
5-7 are owner steps without a secret and use `scripts/run-owner-step.sh`.
Adapt names, IDs and targets; keep any secret out of argv and out of any
printed output.

When a script for the owner's window is written by the agent's shell, write
it with the agent's file tool (or a heredoc whose delimiter cannot appear in
the content, such as `<<'OWNER_SCRIPT_END'`): an inner `EOF` line closes an
outer `<<'EOF'` early, and the rest runs as commands in the agent's shell.

```bash
#!/usr/bin/env bash
set -euo pipefail
echo "== Unlocking Bitwarden (type the master password) =="
BW_SESSION="$(bw unlock --raw)"
export BW_SESSION
trap 'bw lock >/dev/null 2>&1 || true' EXIT
bw sync >/dev/null
```

Find an item ID without printing secrets:

```bash
bw list items --search "<name>" \
  | python3 -c 'import json,sys; [print(i["id"], i["name"]) for i in json.load(sys.stdin)]'
```

## 1. Store a new secret (login item)

```bash
SUGGESTED_NAME="<project> - <service> <kind> (<where it is used>)"
USERNAME="<public id or username>"; URI="<console url>"
echo "Item name in the vault (Enter accepts the suggestion, or edit it):"
read -r -e -i "$SUGGESTED_NAME" -p "> " NAME
NAME="${NAME:-$SUGGESTED_NAME}"
if bw list items --search "$NAME" | python3 -c 'import json,sys; sys.exit(0 if json.load(sys.stdin) else 1)'; then
  echo "An item named \"$NAME\" already exists; nothing saved."; exit 1
fi
read -r -s -p "Paste the secret and press Enter: " SECRET; echo
read -r -s -p "Paste it again to confirm: " SECRET2; echo
[[ -n "$SECRET" && "$SECRET" == "$SECRET2" ]] || { echo "Empty or mismatch; nothing saved."; exit 1; }
unset SECRET2
export SECRET NAME USERNAME URI
python3 - <<'PY' | bw encode | bw create item \
  | python3 -c 'import json,sys; d=json.load(sys.stdin); print("Saved in Bitwarden as \"%s\" (id %s)" % (d["name"], d["id"]))'
import json, os
print(json.dumps({"type": 1, "name": os.environ["NAME"], "notes": "",
  "login": {"username": os.environ["USERNAME"], "password": os.environ["SECRET"],
            "uris": [{"match": None, "uri": os.environ["URI"]}]}}))
PY
unset SECRET
```

Use `"type": 2, "secureNote": {"type": 0}` with the secret in a hidden custom
field (`"fields": [{"name": "...", "value": "...", "type": 1}]`) when it is not
a login.

## 2. Read a secret into a pipe (agent sees only the result)

```bash
bw get password "<item id>" | gh secret set <NAME> --repo <owner/repo>
bw get password "<item id>" | npx wrangler secret put <NAME>
echo "Done."
```

`bw get password` writes to stdout, so it must always end in a pipe or a
redirect to a file the agent will not read (`> path && chmod 600 path`).

## 3. Show a secret for manual paste (dashboard field)

There is no clipboard CLI on this machine, so show it in the owner's window
and clear the screen afterwards:

```bash
echo "Secret below. Select and copy it (Ctrl+Shift+C), then press Enter."
bw get password "<item id>"; echo
read -r -s _
clear
echo "Cleared. Paste it into the dashboard field now."
```

## 4. Update an existing item's password

```bash
ID="<item id>"
read -r -s -p "Paste the new secret: " SECRET; echo
export SECRET
bw get item "$ID" | python3 -c 'import json,os,sys; d=json.load(sys.stdin); d["login"]["password"]=os.environ["SECRET"]; print(json.dumps(d))' \
  | bw encode | bw edit item "$ID" >/dev/null && echo "Updated."
unset SECRET
```

## 5. Run a command that prompts for a password

No script to write: `run-owner-step.sh` runs the command in the owner's window,
where `sudo` (or `gh auth login`, `npx wrangler login`) can prompt.

```bash
SKILL=~/.claude/skills/owner-terminal/scripts
DIR="<session scratchpad>/owner-steps"
"$SKILL/open-terminal.sh" "$SKILL/run-owner-step.sh" "<project>: <step> (sudo)" \
  --name playwright-install --result-dir "$DIR" --cwd "<repo worktree>" --log \
  --explain "Instala o navegador do Playwright e os pacotes do sistema. Digite a sua senha do Linux quando o sudo pedir." \
  --expect "BEWARE: your OS is not officially supported by Playwright (normal no Linux Mint)" \
  -- npx playwright install --with-deps chromium
```

Then, when the work continues after the step, a background command:

```bash
until [ -f "$DIR/playwright-install.exit" ]; do sleep 5; done
echo "playwright-install exit=$(cat "$DIR/playwright-install.exit")"
<the rest of the pipeline>
```

`--log` is fine here because the output holds no secret (`sudo` does not echo
the password). Leave it out when the command could print a secret.

If the password lives in Bitwarden, write a script with the header above and
feed it on stdin, never with a flag:

```bash
bw get password "<item id>" | sudo -S <command>
```

## 6. Diagnose, repair and retry

When an owner step fails because of the machine (2026-11-11: `apt` refused
with "dpkg was interrupted, you must manually run 'sudo dpkg --configure -a'"):

1. **Diagnose read-only, in the agent's shell**, without root: logs and status
   (for dpkg, `grep -E " status (half|unpacked)" /var/log/dpkg.log | tail`;
   otherwise `systemctl status`, `--dry-run`, the failed step's log). Say in
   the chat what broke, since when, and what the repair does.
2. **Ask the owner** (question tool, with a "do nothing" option): a system
   repair is the owner's decision.
3. **One window, one result file per step**, so the agent knows which one
   failed. Write this script with the file tool:

   ```bash
   #!/usr/bin/env bash
   set -uo pipefail
   S=~/.claude/skills/owner-terminal/scripts
   D="<session scratchpad>/owner-steps"
   "$S/run-owner-step.sh" --name dpkg-repair --result-dir "$D" \
     --explain "Termina a atualização de pacotes interrompida em <data>." \
     -- sudo dpkg --configure -a || exit $?
   "$S/run-owner-step.sh" --name playwright-install --result-dir "$D" \
     --cwd "<worktree>" --log \
     --expect "BEWARE: your OS is not officially supported by Playwright" \
     -- npx playwright install --with-deps chromium
   ```

   and open it with `open-terminal.sh <script> "<project>: repair and retry (sudo)"`.
4. Wait for the last `.exit` file, rerun only what the failure affected, and
   record both attempts wherever the step's result is reported.

## 7. Owner-confirmed action (denied to the agent, destructive or external)

Only under the guardrail in `SKILL.md` ("Owner-confirmed actions"): the agent
explained the denial, and the owner chose to run it. The `--confirm` plan is
required text right after the flag (never `--confirm -- <command>`: that is
rejected with exit 2) and lists every object and why it is safe; check the
call with `--self-test` first. The command re-checks preconditions at
run time and runs only after the owner types `sim` (otherwise exit `130`,
nothing done).

Example (2026-11-11, merged remote branches), with the helper written by the
file tool as `<scratchpad>/delete-merged-branches.sh`:

```bash
#!/usr/bin/env bash
set -euo pipefail
cd "<repo>"
git fetch -q --prune origin
targets=()
for b in "$@"; do
  git show-ref -q "refs/remotes/origin/$b" && targets+=("$b") || echo "já não existe: $b"
done
[ ${#targets[@]} -gt 0 ] || { echo "Nada a apagar."; exit 0; }
git push origin --delete "${targets[@]}"
git fetch -q --prune origin && git branch -r
```

```bash
"$SKILL/open-terminal.sh" "$SKILL/run-owner-step.sh" "<project>: apagar branches remotas" \
  --name delete-branches --result-dir "$DIR" \
  --confirm "Apagar no GitHub: a (inteira na main), b (PR #N mergeado), c (entregue em <sha>)" \
  -- "<scratchpad>/delete-merged-branches.sh" a b c
```

Each branch's "why it is safe" is checked by the agent before opening the
window (ancestor of `main`, merged PR, or the issue delivered in another
commit) and stated in the plan. After the window, read the `.exit` (`0` done,
`130` the owner cancelled) and verify from the outside
(`gh api repos/<owner>/<repo>/branches --jq '.[].name'`).
