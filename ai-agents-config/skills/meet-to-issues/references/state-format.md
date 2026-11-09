# state.json

One file per recording at `~/.cache/meet-to-issues/runs/<docId>/state.json`.
It is the resume log; GitHub markers stay authoritative for what exists.
Write it before every GitHub write and right after it.

```json
{
  "schema": 2,
  "mode": "issues | index_only",
  "doc_id": "1bfUVYig…",
  "meeting": {"code": "npj-gcyn-vgo", "date": "2026-11-06T14:32-03:00", "folder": "npj-gcyn-vgo - 2026/11/06 14:32 GMT-03:00", "folder_id": "1mShj0gO…"},
  "project": {"slugs": ["example-project"], "confirmed_by": "owner | argument | legacy", "evidence": ["falas: '…' (00:41)"], "decision": "issues | index_only | none"},
  "notion": {"page_id": "41329160-…", "synced_at": "2026-11-09", "pending": false},
  "status": "waiting | extracting | frames | creating | linking | done",
  "transcript": {"shape": "tab | separate", "end": 286, "offset": 0, "uncovered": []},
  "video": {"source": "rclone | local", "path": "…/video/…", "duration": 286.3},
  "windows_done": [0],
  "frozen": true,
  "items": [
    {
      "id": "1bfUVYig…@149",
      "repo": "igorbeduin/example",
      "title": "fix: …",
      "type": "bug",
      "speaker": "Igor Beduin",
      "quotes": [{"t": 149, "text": "…"}],
      "needs_info": false,
      "action": "create | comment | skip",
      "target": null,
      "related": [30],
      "blocked_by_ids": ["1bfUVYig…@41"],
      "frames": [{"path": "…/frames/…-1.png", "t": 180, "crop": [56, 26, 904, 716], "dropped": null}],
      "assets": ["https://github.com/user-attachments/assets/…"],
      "stage": "planned | creating | created | images_pending | done",
      "issue": 264,
      "deleted_by_owner": false
    }
  ],
  "open_questions": ["…"],
  "report": {"dropped_images": [], "pending_images": []}
}
```

Rules:

- `frozen: true` means the item list (ids, titles, split) is never re-extracted;
  later runs only continue stages.
- Item id = `<docId>@<seconds of the first quote>`; it goes into the marker.
- On start, an item whose marker is on GitHub but whose stage is `creating`
  becomes `created` (crash after create). An item in state with an issue number
  that no longer exists or was closed by the owner as not planned becomes
  `deleted_by_owner: true` and is never re-created.
- **Schema 2 (2026-11-09, multi-project):** `project`, `notion`, `mode`,
  `meeting.folder_id` and per-item `repo` were added. An item without `repo`
  inherits the only slug in `project.slugs`; with several slugs, every item must
  carry its own `repo`.
- **Legacy rule:** a state without `project` (any schema) belongs to the
  profile with `legacy_default: true` (`confirmed_by: legacy`), because the v1
  skill could target only that project. On the first v2 write (including an
  index-only backfill), write `schema: 2`, `project {slugs:[<that slug>],
  confirmed_by:"legacy"}` and `repo` on every item, before anything else. Never
  ask the owner about a legacy state.
- `project.decision: "none"` (owner chose not to associate the meeting) means
  nothing is written to GitHub or Notion and the run is not asked again.
- A meeting without transcript has no `doc_id`; its run directory and state use
  the Drive folder id instead.
