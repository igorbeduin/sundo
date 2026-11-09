---
name: meet-to-issues
description: >-
  Turns a recorded Google Meet walkthrough (shared screen + voice) of the
  gabi.archive project into self-contained GitHub issues in
  igorbeduin/gabi.archive, each grounded in a transcript quote and illustrated
  with frames cropped from the recording and attached natively through Chrome.
  Reads the Meet transcript and Gemini notes from Drive, downloads the video
  with rclone, builds a scene index, checks duplicates, creates issues
  idempotently and resumes interrupted runs. Use when the user runs
  /meet-to-issues, or asks to "criar issues da gravação", "transformar a call
  em issues", "processar a gravação do Meet", "issues a partir do vídeo", or
  turn a Meet recording, transcript or walkthrough into issues.
---

# Meet to Issues

## Overview

One command turns a Meet recording in which the owner (sometimes with Gabi)
walks through gabi.archive and says what to change into GitHub issues, created
directly with `needs-triage`. The owner's triage is the review step.

- **Source of truth:** the Meet transcript. The Gemini summary is only a recall
  checklist. Nothing is invented; anything unclear becomes an open question or
  `needs-info`.
- **Images:** every issue carries frames from the video, cropped to the shared
  screen and uploaded as native GitHub attachments through the Chrome DevTools
  MCP. A screenshot of the live site may be added only as extra evidence
  (reproduction, a difference between environments), captioned "Não é da
  gravação" with its date; it never replaces the recording's frames (owner,
  2026-11-06).
- **Privacy:** audio and video stay in Google and on this machine. No
  third-party transcription, no local speech-to-text in this version.
- **Idempotent:** a re-run never duplicates issues; an interrupted run resumes.

Non-goals: implementing the requests, setting priorities (`P*` is the owner's
call), triaging, and searching the owner's files without them (local
references are looked up together with the owner, step 5).

Write all issue text in Brazilian Portuguese; talk to the owner in Portuguese.

## Dependencies

- `gh` (authenticated) and the clone at `~/Coding/gabi.archive`.
- Google Drive MCP connector (search, read_file_content) for the doc.
- `rclone` remote `gdrive:` for the video (see `references/setup.md`).
- Chrome DevTools MCP (`mcp__chrome-devtools__*`), Chrome logged in to GitHub.
- Venv `~/.cache/meet-to-issues/venv` with `av` and `pillow`; script
  `scripts/meet_video.py` in this skill's base directory. Run it as
  `~/.cache/meet-to-issues/venv/bin/python -I <skill-dir>/scripts/meet_video.py`.
- `scripts/fill_images.py` (plain `python3 -I`): replaces the image
  placeholder in a body file with captioned `<img>` tags, keeping the marker.

## Quick Start

```
/meet-to-issues                      # newest meeting in Drive "Google Meet"
/meet-to-issues npj-gcyn-vgo         # meeting code
/meet-to-issues <Drive folder or doc URL>
/meet-to-issues ~/Downloads/call.mp4 # local video (doc still read from Drive)
```

## Workflow

Run directory: `~/.cache/meet-to-issues/runs/<docId>/` (`state.json`, `video`,
`scenes/`, `frames/`). State format: `references/state-format.md`. Write
`state.json` **before** every GitHub write and update it right after.

### 1. Preflight (create nothing if any check fails)

1. `gh auth status` succeeds and the clone `~/Coding/gabi.archive` exists
   (read it as is; do not pull, switch branches or edit anything).
2. Venv imports `av` and `PIL`. If missing, show the setup command from
   `references/setup.md` and ask before installing.
3. Chrome: `list_pages`, open `https://github.com/igorbeduin/gabi.archive/issues`
   in a **new dedicated tab** (background); the title must contain
   `igorbeduin/gabi.archive` (private repo, so this proves login). Use only
   this tab for the whole run; check its URL before every action. Page ids
   are per session and the owner keeps using this Chrome: if the tab is gone
   ("No page found"), open a new dedicated tab and continue; only treat it as
   a Chrome failure (step 8.4) if a new tab cannot be opened or is logged out.
4. Read the conventions **now, from the repo** (never from memory):
   `AGENTS.md`, `docs/agents/issue-tracker.md`, `docs/agents/triage-labels.md`,
   `CONTEXT.md`, `.github/ISSUE_TEMPLATE/*.yml`.

If Chrome or GitHub login fails here, stop and tell the owner; nothing is
created.

### 2. Resolve the meeting

- No argument: in Drive, list the children of the `Google Meet` folder and take
  the **newest** meeting folder (`<code> - <date>`). Print its code and date.
  Never fall back to an older meeting on your own.
- Code, URL or local path: resolve to that folder/doc; a local video path
  replaces only the video download.
- Inside the folder: the notes doc (`… - Anotações do Gemini`, transcript in a
  tab) and/or a separate transcript doc, plus one or more MP4s (no extension).
  Several transcripts or MP4s (Meet makes one per start): order by time and
  treat them as segments with their own offsets.

### 3. Readiness

- **Transcript late** (doc says "Algumas gravações estão indisponíveis", or no
  transcript yet) or **video missing / size still changing** (two `rclone lsl`
  30 s apart): save state as `waiting`, tell the owner to re-run in a few
  minutes, stop.
- **Transcript never made** (meeting over for a while, no transcript at all):
  stop and explain how to turn on Meet's automatic transcription and Gemini
  notes (`references/setup.md`). Do not transcribe locally.

### 4. Reconcile with GitHub

List every issue and every issue comment through REST (not the search API) and
collect markers `<!-- meet-to-issues src=<docId> … -->`. Commands:
`references/issue-format.md`. Merge with `state.json`: anything on GitHub that
the state lacks is adopted; items the state marks `deleted_by_owner` are never
re-created. Issues with `images=pending` get their images first (step 8).

### 5. Extract the requests (skip if the list is already frozen in state)

1. Read the transcript (both doc shapes). If the last timestamp is well short
   of the video duration, re-read it as a text export to disk (both tabs are
   included): `rclone cat --drive-export-formats txt "gdrive:Google Meet/<folder>/<doc title>.txt" > <run>/doc.txt`;
   if still short, process the covered span and report the uncovered tail.
2. Recordings of about 20 min or more: windows of 10–15 min with ~2 min
   overlap; checkpoint each window's candidates in state. Shorter: one window.
3. For each request record: speaker, verbatim quote(s) with timestamps, what to
   change, page/route mentioned, open questions. Rules:
   - A request needs a transcript quote. Gemini-summary items with no
     transcript match go to the report as open questions; partial support →
     issue with `needs-info`.
   - Merge repeats (keep all timestamps); a later correction or retraction wins.
   - Ignore off-topic talk and thinking aloud. Gabi merely agreeing is not her
     request; a request she makes is marked "Pedido da Gabi".
   - Keep the original quote. Fix a misrecognized word ("faturas" → features,
     "relo" → halo) only when a frame or the repo's vocabulary
     (`CONTEXT.md`, component and route names via `rg`) confirms it.
   - A reference to a file only on the owner's computer (portfolio PDF,
     board, print): **find it together with the owner before creating the
     issue** (owner's standing rule, 2026-11-06). Ask where it is, or search
     read-only where they say and in paths cited by repo issues (e.g. #53);
     the Telegram downloads live under
     `~/.var/app/org.telegram.desktop/data/TelegramDesktop/tdata/temp_data/`.
     Open it (PDFs over 100 MB: Chrome's PDF viewer in a new tab, then
     screenshot), show the owner the page you picked, crop the relevant part
     into the staging folder and attach it to the issue under
     "Referência", naming the file and page. Only if it cannot be found now →
     `needs-info` asking for it.
4. Merge pass across windows: split into one issue per independently
   deliverable change; keep inseparable parts together; note dependencies.
5. Freeze the list in state with stable ids `<docId>@<seconds of first quote>`.

### 6. Video, scenes and frames

1. Video: `rclone copy "gdrive:Google Meet/<folder>/<file>" <run>/video/`
   (or the local path). If rclone fails with an auth/client error, tell the
   owner (`references/setup.md`, own client_id) and accept a local path.
2. `meet_video.py probe` → duration; compare with the transcript end and set
   offsets.
3. `meet_video.py scenes <video> <run>/scenes` → `scenes.json` + contact sheets.
   Look at the sheets to find layout segments (camera only, share picker,
   shared screen, new participant) and decide the crop box of the shared
   screen per segment from one full frame (`frame … --scale 1`). The crop
   excludes the browser tab strip and the camera tiles; keep the address bar.
4. Per request: candidates = scenes overlapping its quotes plus ~3 min before
   (or back to the previous mention of the same page). Pick 2–3 on the sheets,
   view them at medium size (`frame … --crop … --scale 0.6`), then save the
   final 1–2 images (`--crop`, optionally a `--zoom` detail at 3–4×) to
   `<run>/frames/<id>-N.png`. No matching scene → no image, and the issue
   says so.
5. Look at every final image: notifications, e-mails, tokens, chats or other
   private data inside the crop → drop that image and say so in the issue and
   the report.

### 7. Duplicates

Compare each request with open and closed issues (titles and bodies from the
step-4 listing; search terms from the request):

- Issue with the same `src` marker that matches → already created; skip.
- Clearly the same as an **open** issue → comment there (quote, timestamp,
  frame) instead of a new issue.
- Similar to a **closed** issue → new issue with "Relacionada a #N".
- Partial similarity → new issue noting "possível duplicata de #N".

### 8. Create, attach, link

For each item, in order (blockers first):

1. State → `creating`. `gh issue create --title … --body-file … --label
   needs-triage --label <type> [--label needs-info]`, body per
   `references/issue-format.md` (marker + image placeholder). Then
   `gh project item-add 1 --owner igorbeduin --url <url>`. State → number.
2. Attach images with the tested Chrome flow (`references/chrome-upload.md`):
   first copy the final PNGs to a staging folder **inside the session's
   workspace** (the scratchpad directory, or a folder under the current
   working directory): the Chrome DevTools MCP refuses files outside its
   workspace roots, including `~/.cache`. Upload one file per call into the
   issue's comment box, read the `user-attachments` markup from the textarea,
   clear the textarea (never submit), then fill the placeholder with
   `scripts/fill_images.py` and `gh api -X PATCH` the body. The marker must
   survive the PATCH. State → `done`. Delete the staging folder at the end.
3. Comments on existing issues: same upload flow, then post the comment with
   `gh api …/comments` including the marker.
4. **Upload failure:** a single failed image → that issue gets the pending
   marker and the run continues. Chrome gone / logged out / upload control
   missing → keep creating the remaining issues **without images**, each with
   `images=pending` and a visible note; the next run attaches them first.
5. After all items exist: dependencies through REST with the blocker's
   internal id (gh 2.63.2 has no blocked-by flag; see
   `references/issue-format.md`).

### 9. Report and cleanup

Report in Portuguese: meeting code/date; created (#, title, labels), commented,
skipped as already created or duplicate, `needs-info` items, open questions
(summary-only items, unclear speech), images dropped as sensitive, pending
images, uncovered transcript spans, and a note that later body edits re-trigger
the repo's pre-triage. Never apply `P*`, `ready-*` or close anything.

Cleanup only when every state item is `done` with no pending images: delete
`<run>/video`, `<run>/scenes`, `<run>/frames`; keep `state.json`. Otherwise keep
everything and say what remains.

## Common Mistakes

1. Writing an issue from the Gemini summary alone (it paraphrases; quotes come
   from the transcript).
2. Using the frame at the request's timestamp without checking the scene
   index (the right view is often earlier).
3. Falling back to an older meeting when the newest is still processing.
4. Creating before writing state, or re-extracting a frozen list (ids change →
   duplicates).
5. Finding markers with `gh search` (index lag) instead of full REST listings.
6. Uploading in the owner's active tab, or leaving text in a comment box.
7. Pulling the video through the Drive connector (`download_file_content`
   returns base64 into the context; `read_file_content` returns nothing).
8. Marking any external fact as "conferido", or applying priority labels.
9. Leaving the tab strip, a notification or the camera tile in an image.

## Scope

- **In scope:** Meet recordings in the owner's Drive about gabi.archive;
  issues and comments in `igorbeduin/gabi.archive`.
- **Out of scope:** other repos (adapt the paths first), recordings without a
  Meet transcript, implementing or triaging the issues.
