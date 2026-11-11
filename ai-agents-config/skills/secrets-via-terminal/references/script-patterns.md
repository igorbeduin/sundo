# Script patterns

Every script starts with the same header. Adapt names, IDs and targets; keep
the secret out of argv and out of any printed output.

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

No Bitwarden needed: put the command in the script and let it prompt in the
owner's window (`sudo …`, `gh auth login`, `npx wrangler login`). If the
password lives in Bitwarden, feed it on stdin, never with a flag:

```bash
bw get password "<item id>" | sudo -S <command>
```
