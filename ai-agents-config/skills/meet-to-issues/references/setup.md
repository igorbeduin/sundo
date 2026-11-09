# One-time setup

## Python venv (frames and crops)

Nothing goes into the system; delete the folder to uninstall (~122 MB).

```bash
uv venv ~/.cache/meet-to-issues/venv
VIRTUAL_ENV=~/.cache/meet-to-issues/venv uv pip install av pillow
~/.cache/meet-to-issues/venv/bin/python -c "import av, PIL; print(av.__version__, PIL.__version__)"
```

PyAV ships its own ffmpeg libraries; no system ffmpeg is needed.

## Meet settings (owner, in the Meet UI)

- Turn on **Transcribe** and **Take notes with Gemini** at the start of each
  call, or enable automatic start in the meeting settings, so every recording
  has a transcript. Without a transcript the skill stops.
- Record with **Record**; the MP4 lands in the same `Google Meet/<code> -
  <date>/` folder a few minutes after the notes doc.

## rclone (video download)

The skill uses the existing remote `gdrive:`. It currently relies on rclone's
shared Google Drive client_id, which rclone announced will stop working during
2026 (the remote prints a NOTICE saying so). When downloads start failing with
an auth or client error, the skill stops and points here; meanwhile the owner
can download the MP4 from Drive and pass the local path.

To switch to an own client_id (one-time, ~15 min), follow rclone's guide
"Making your own client_id" (https://rclone.org/drive/), and:

1. Create an OAuth client (Desktop app) in a Google Cloud project with the
   Drive API enabled.
2. **Publish the app** (OAuth consent screen → Publish). In "Testing" mode the
   grants expire after a week; publishing may ask for a homepage and a privacy
   policy URL. No verification is needed for personal use.
3. Create a new remote with the read-only scope, e.g.
   `rclone config create gdrive-ro drive client_id=… client_secret=… scope=drive.readonly`,
   authorize it in the browser, and replace `gdrive:` with `gdrive-ro:` in the
   skill.

## Notion index (one-time, done on 2026-11-09)

The database "Reuniões de projeto" exists (ids and schema in
`notion-index.md`), inside the "Projetos" toggle of the owner's Dashboard page.
Notion does not allow a database directly inside a toggle heading block through
the API: create it on the Dashboard page and move its tag into the toggle with
`update_content`. Recreate only with the owner's OK.

## Adding a project

Follow the checklist in `projects/_template.md` (profile file, Notion option and
view, hub PR, sundo-doctor). During a run, the "nenhum destes / criar projeto
novo" option of the identification question walks the owner through the same
steps (`identify-project.md`).
