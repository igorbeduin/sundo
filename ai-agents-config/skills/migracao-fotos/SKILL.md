---
name: migracao-fotos
description: >-
  Loads the working context of the owner's photo migration project (copy the
  whole iCloud Photos library to Google Photos, prove nothing is missing, then
  downgrade the iCloud plan) so the owner never has to write a context message:
  where the mounts, inventory, comparison script and Notion kanban live, what
  was decided, what is pending and which workflow to follow. Use whenever the
  user mentions the photo migration, "migração de fotos", "iCloud Fotos",
  "Google Fotos", "Takeout", "conferir as fotos", "o que falta subir",
  "reduzir o plano do iCloud", "~/iCloudFotos", the rclone Google Drive OAuth
  client ("rclone-pessoal", "chave do Google Drive", "token do Drive"), or says
  "vamos trabalhar na migração", "como está a migração das fotos", or runs
  /migracao-fotos.
---

# Photo migration (iCloud Photos → Google Photos)

## Overview

Goal: every item of the owner's iCloud Photos library (≈24k files, 245 GB on
2026-11-11) must exist in Google Photos; after a comparison with no gaps, the
iCloud plan is downgraded (not cancelled: iCloud Drive holds another ~25 GB
plus iPhone backups). The Google account has 5 TB, so space is not a
constraint.

This skill is a **router**: read the live sources below instead of trusting
facts written here. Talk to the owner in Brazilian Portuguese; give times in
BRT.

## Where things live

| What | Where |
| --- | --- |
| Kanban (source of truth for tasks) | Notion page "Migração de fotos iCloud → Google Fotos" (Dashboard → Projetos) `https://app.notion.com/p/4152916085e181cfa476ff9f4d494312`; database "Tarefas da migração de fotos", data source `collection://5d2cfcc5-5bf9-4d42-9eba-85354295d69c` (Status: A fazer / Esperando / Em andamento / Feito / Cancelado; Responsável: Igor / Claude / Automático; Fase 1–4) |
| iCloud Photos, read-only | `~/iCloudFotos` (one folder per album, `All Photos` = whole library), unit `rclone-icloud-photos.service`; CLI form `~/.local/bin/rclone lsf "icloud,service=photos:PrimarySync/<album>"` |
| iCloud Drive, read-only | `~/iCloudDrive`, unit `rclone-icloud.service` |
| Google Drive, read-write | `~/GoogleDrive`, unit `rclone-gdrive.service` (rclone v1.75 at `~/.local/bin/rclone`) |
| Inventory + comparison | `~/Projects/migracao-fotos/`: `inventarios/*.json` (rclone lsjson snapshots), `conferir.py` (see its docstring), `relatorio-*.csv` outputs |
| Drive OAuth client | Google Cloud project `rclone-pessoal-514418`, Desktop client `rclone-linux`, app "rclone pessoal (Igor)", In production, unverified, scope `drive`; home/privacy pages on Cloudflare Worker `beduinigor-rclone` (`https://beduinigor-rclone.beduinigor.workers.dev/`) |
| Token health check | `gdrive-token-check.timer` → `~/.local/bin/check-gdrive-token.sh` → `~/.local/state/gdrive-token-check.log` + desktop notification |
| rclone config | `~/.config/rclone/rclone.conf` (mode 600; also holds the iCloud session). Never print it. |

## Workflow

### 1. Orient (always, read-only)

1. Query the Notion data source for open tasks (Status not Feito/Cancelado),
   grouped by Responsável.
2. Check the machine:
   ```bash
   systemctl --user is-active rclone-gdrive.service rclone-icloud.service rclone-icloud-photos.service
   tail -3 ~/.local/state/gdrive-token-check.log
   systemctl --user list-timers gdrive-token-check.timer --no-pager
   ls ~/Projects/migracao-fotos/inventarios ~/Projects/migracao-fotos/relatorio-*.csv 2>/dev/null
   ls ~/GoogleDrive/Takeout 2>/dev/null
   ```
3. Summarize in a few lines: phase, what is waiting on the owner, what Claude
   can do now. A failed mount or token check outranks everything else.

### 2. Route the request

| The owner wants | Do this |
| --- | --- |
| Status ("como está?") | Step 1 only; end with what waits on the owner. |
| Compare after the Takeout | `python3 -I conferir.py --refresh`, then `python3 -I conferir.py ~/GoogleDrive/Takeout/*.zip` (zips are read in place; do not extract 245 GB). Report counts per category and the CSV path; RAW (`.cr2`/`.dng`) and large videos are the usual gaps. Missing Live Photo video parts may live inside Google's motion photos: sample a few before calling them missing. |
| Upload what is missing | Propose the method and get the owner's OK first (Google Photos web upload from `~/iCloudFotos`, or an rclone `gphotos` remote with its own OAuth client — the Library API only allows uploads and app-created items since 2025-03-31). Never delete anything from iCloud. |
| Drive auth broke (`invalid_grant`, mount empty) | Stop the unit, `rclone config reconnect gdrive:` with v1.75 (three prompts: replace token Y, browser Y, shared drive N; the token is saved right after "Got code"), test `lsd` + small write/delete, start the unit. |
| Rotate the Drive client secret | The owner adds the secret and downloads the JSON in the Cloud console; Claude never reads that page. Apply with a script that reads the newest `~/Downloads/client_secret*<client_id>*.json`, writes only `client_secret` into `[gdrive]` and deletes the download without printing values. |
| Downgrade iCloud / final cleanup | Only after a comparison with no real gaps. Cleanup: delete `rclone.conf.bak-20261111` (old shared-client credential), disable `gdrive-token-check.timer`, owner removes the old "rclone" grant in Google Account third-party access. |
| A hard or risky decision | Use the `blind-council` skill. |

### 3. Close the loop

After any change, update the matching Notion task (Status, Data, Notas) in the
same turn, and add new tasks for every later action (owner's or automatic).
Record durable facts in memory, not only in chat.

## Owner rules

- **Secrets:** never read, print or paste client secrets, tokens or cookies;
  the owner handles secret screens. Values move only file-to-file in scripts.
- **External or irreversible actions need explicit confirmation:** Google
  Cloud / Cloudflare changes, uploads, iCloud plan changes, any delete.
- **iCloud stays read-only** until the owner decides to downgrade.
- **Browser:** Chrome DevTools MCP only; the Google Cloud console loads
  slowly, so wait on page text instead of retrying navigation.
- **Decisions** go through the question tool with a "do nothing" option;
  step-by-step instructions for the owner go in plain final text.

## Common Mistakes

1. Trusting numbers here over a fresh `conferir.py --refresh` (the library
   keeps growing).
2. Treating the Takeout as live: it is a snapshot; items added later need a
   new export.
3. Restoring the whole `rclone.conf` from a backup: restore only the
   `[gdrive]` section, or the iCloud session rolls back.
4. Leaving the Notion board stale after finishing a task.
