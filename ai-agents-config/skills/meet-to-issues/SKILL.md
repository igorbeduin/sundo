---
name: meet-to-issues
description: >-
  Turns a recorded Google Meet walkthrough (shared screen + voice) of one of the
  owner's projects (registered in references/projects/, or a project created on
  the spot) into self-contained GitHub issues in that
  project's repo, each grounded in a transcript quote and illustrated with
  frames cropped from the recording and attached natively through Chrome, and
  indexes every project meeting in the Notion database "Reuniões de projeto"
  (explanation, summary, decisions, time index, what was done; files stay in
  Drive). Identifies the project from the recording and confirms it with the
  owner before any write. Idempotent and resumable. Use when the user runs
  /meet-to-issues, or asks to "criar issues da gravação", "transformar a call
  em issues", "processar a gravação do Meet", "issues a partir do vídeo",
  "gravação de um projeto", "indexar a reunião no Notion",
  "registrar a reunião", "reindexar as gravações", or turn a Meet recording,
  transcript or walkthrough into issues or a Notion index entry.
---

# Meet to Issues

## Overview

One command turns a Meet recording in which the owner (sometimes with a
client) walks through a project and says what to change into GitHub
issues, created directly with `needs-triage`, and into one page of the Notion
index of project meetings. The owner's triage is the review step.

- **Projects:** each project is one file in `references/projects/<slug>.md`
  (repo, clone, board, app hostnames, speakers, project-only rules). Repo
  conventions (labels, templates, glossary, how to create issues) are always
  read live from the clone. Adding a project: `references/projects/_template.md`.
- **Identification:** the project comes from the recording and is always
  confirmed by the owner once, before any write. Procedure:
  `references/identify-project.md`.
- **Source of truth:** the Meet transcript. The Gemini summary is only a recall
  checklist. Nothing is invented; anything unclear becomes an open question or
  `needs-info`.
- **Images:** every issue carries frames from the video, cropped to the shared
  screen and uploaded as native GitHub attachments through the Chrome DevTools
  MCP. A screenshot of the live app may be added only as extra evidence,
  captioned "Não é da gravação" with its date; it never replaces the recording's
  frames (owner, 2026-11-06).
- **Notion index:** Drive keeps the files; Notion keeps explanation, summary,
  decisions, time index and what was done, one row per Drive meeting folder.
  Details: `references/notion-index.md`.
- **Privacy:** audio and video stay in Google and on this machine. No
  third-party transcription, no local speech-to-text.
- **Idempotent:** a re-run never duplicates issues or Notion rows; an
  interrupted run resumes.

Non-goals: implementing the requests, setting priorities (`P*` is the owner's
call), triaging, and searching the owner's files without them.

Write all issue and Notion text in Brazilian Portuguese; talk to the owner in
Portuguese.

## Dependencies

- `gh` (authenticated) and the clone of each project you write to (profile
  `clone`).
- Google Drive MCP connector (search, read_file_content) for the docs.
- Notion MCP connector (fetch, query-data-sources, create-pages, update-page).
- `rclone` remote `gdrive:` for the video (see `references/setup.md`).
- Chrome DevTools MCP (`mcp__chrome-devtools__*`), Chrome logged in to GitHub.
- Venv `~/.cache/meet-to-issues/venv` with `av` and `pillow`; script
  `scripts/meet_video.py` in this skill's base directory. Run it as
  `~/.cache/meet-to-issues/venv/bin/python -I <skill-dir>/scripts/meet_video.py`.
- `scripts/fill_images.py` (plain `python3 -I`): replaces the image
  placeholder in a body file with captioned `<img>` tags, keeping the marker.

## Quick Start

```
/meet-to-issues                        # newest meeting in Drive "Google Meet"
/meet-to-issues npj-gcyn-vgo           # meeting code
/meet-to-issues <Drive folder or doc URL>
/meet-to-issues ~/Downloads/call.mp4   # local video (doc still read from Drive)
/meet-to-issues --project <slug> <code> # project named up front (still guarded)
/meet-to-issues --index-only <code>    # Notion only: no video, no GitHub writes
/meet-to-issues --index-only --all     # backfill every run in ~/.cache/meet-to-issues/runs/
```

## Workflow

Run directory: `~/.cache/meet-to-issues/runs/<docId>/` (`state.json`, `video`,
`scenes/`, `frames/`); a meeting without transcript uses its Drive folder id.
State format: `references/state-format.md`. Write `state.json` **before** every
GitHub or Notion write and update it right after.

### 1. Generic preflight (create nothing if any check fails)

1. `gh auth status` succeeds.
2. Venv imports `av` and `PIL` (only needed when issues will be created). If
   missing, show the setup command from `references/setup.md` and ask before
   installing.
3. Notion: fetch the database in `references/notion-index.md`.
4. Chrome: `list_pages` works (the dedicated tab is opened in step 6).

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
  no issues can be made. Explain how to turn on Meet's automatic transcription
  (`references/setup.md`) and offer `--index-only` (Notion row with Drive links,
  Status "Sem transcrição"). Do not transcribe locally.

### 4. Read the transcript

Read the transcript (both doc shapes). If the last timestamp is well short of
the video duration, re-read it as a text export to disk (both tabs are
included): `rclone cat --drive-export-formats txt "gdrive:Google Meet/<folder>/<doc title>.txt" > <run>/doc.txt`;
if still short, process the covered span and report the uncovered tail.

### 5. Identify the project

Follow `references/identify-project.md`: settled facts (state, markers,
`--project`), then transcript evidence, then **one question to the owner**
(evidence inside the question; options include "mais de um projeto", "só
indexar no Notion", "nenhum destes / criar projeto novo" and "não fazer nada").
No question tool → stop before any write. Store the decision in state. "Não
associar a nenhum projeto" → write nothing and stop. "Só indexar" → jump to
step 12 (index-only path).

### 6. Per-project preflight (each repo the run will write to)

1. Read the profile `references/projects/<slug>.md`.
2. `git -C <clone> remote get-url origin` matches `repo`; `gh project view
   <board> --owner igorbeduin --format json --jq .title` equals `board_title`;
   `gh api repos/<repo>/labels` has `needs-triage`, `needs-info` and the type
   labels you will use. Any mismatch: stop and tell the owner the profile is
   stale. Read the clone as is; never pull, switch branches or edit it.
3. Read the conventions **now, from the repo** (never from memory):
   `AGENTS.md`, `docs/agents/issue-tracker.md` (it wins on how to create and
   list issues, e.g. `gh issue create` or REST), `docs/agents/triage-labels.md`,
   `CONTEXT.md`, `.github/ISSUE_TEMPLATE/*.yml`.
4. Chrome: open `https://github.com/<repo>/issues` in a **new dedicated tab**
   (background); the title must contain `<repo>` (private repo, so this proves
   login). One dedicated tab per repo; check its URL before every action. Page
   ids are per session and the owner keeps using this Chrome: if the tab is gone
   ("No page found"), open a new dedicated tab and continue; only treat it as a
   Chrome failure (step 11.4) if a new tab cannot be opened or is logged out.

### 7. Reconcile with GitHub

List every issue and every issue comment through REST (not the search API) in
**every registered repo** and collect markers `<!-- meet-to-issues src=<docId> … -->`.
Commands: `references/issue-format.md`. Markers of this recording in a repo
other than the confirmed one → stop and ask. Merge with `state.json`: anything
on GitHub that the state lacks is adopted; items the state marks
`deleted_by_owner` are never re-created. Issues with `images=pending` get their
images first (step 11).

### 8. Extract the requests (skip if the list is already frozen in state)

1. Recordings of about 20 min or more: windows of 10–15 min with ~2 min
   overlap; checkpoint each window's candidates in state. Shorter: one window.
2. For each request record: speaker, verbatim quote(s) with timestamps, what to
   change, page/route mentioned, open questions, and its `repo` (the recording
   default unless the speech names another project or the owner split it).
   Rules:
   - A request needs a transcript quote. Gemini-summary items with no
     transcript match go to the report as open questions; partial support →
     issue with `needs-info`.
   - Merge repeats (keep all timestamps); a later correction or retraction wins.
   - Ignore off-topic talk and thinking aloud. A known non-owner speaker
     (profile `speakers`) merely agreeing is not a request; a request they make
     gets the profile's label (profile `speakers`), otherwise "Pedido de
     <nome>.".
   - Keep the original quote. Fix a misrecognized word only when a frame or the
     project's vocabulary (`CONTEXT.md`, component and route names via `rg` in
     the clone, profile notes) confirms it.
   - A reference to a file only on the owner's computer (PDF, board, print):
     **find it together with the owner before creating the issue** (owner's
     standing rule, 2026-11-06). Ask where it is, or search read-only where they
     say and in the profile's `local_reference_paths`. Open it (PDFs over
     100 MB: Chrome's PDF viewer in a new tab, then screenshot), show the owner
     the page you picked, crop the relevant part into the staging folder and
     attach it to the issue under "Referência", naming the file and page. Only
     if it cannot be found now → `needs-info` asking for it.
   - Apply the profile's "Project-only rules".
3. Merge pass across windows: split into one issue per independently
   deliverable change; keep inseparable parts together; note dependencies.
4. Freeze the list in state with stable ids `<docId>@<seconds of first quote>`.
5. Notion: create or update the row now (step 12, first write).

### 9. Video, scenes and frames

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
4. **Address-bar guard** (`references/identify-project.md`, phase C): read the
   address bar of each shared-screen segment; a strong host of another project
   inside a request's window → ask again for those items before any write.
5. Per request: candidates = scenes overlapping its quotes plus ~3 min before
   (or back to the previous mention of the same page). Pick 2–3 on the sheets,
   view them at medium size (`frame … --crop … --scale 0.6`), then save the
   final 1–2 images (`--crop`, optionally a `--zoom` detail at 3–4×) to
   `<run>/frames/<id>-N.png`. No matching scene → no image, and the issue
   says so.
6. Look at every final image: notifications, e-mails, tokens, chats or other
   private data inside the crop → drop that image and say so in the issue and
   the report.

### 10. Duplicates

Compare each request with open and closed issues of **its own repo** (titles
and bodies from the step-7 listing; search terms from the request):

- Issue with the same `src` marker that matches → already created; skip.
- Clearly the same as an **open** issue → comment there (quote, timestamp,
  frame) instead of a new issue.
- Similar to a **closed** issue → new issue with "Relacionada a #N".
- Partial similarity → new issue noting "possível duplicata de #N".
- About another project's issue → cross-reference as `<repo>#N`.

### 11. Create, attach, link

For each item, in order (blockers first). Before every write, assert the target
repo equals the item's `repo`; every `gh` call names the repo.

1. State → `creating`. Create the issue the way the repo's
   `docs/agents/issue-tracker.md` says, with `--repo <repo>` (or
   `repos/<repo>/issues` for REST), labels `needs-triage` + type
   [+ `needs-info`], body per `references/issue-format.md` (marker + image
   placeholder). Then `gh project item-add <board> --owner igorbeduin --url
   <url>`. State → number.
2. Attach images with the tested Chrome flow (`references/chrome-upload.md`):
   first copy the final PNGs to a staging folder **inside the session's
   workspace** (the scratchpad directory, or a folder under the current
   working directory): the Chrome DevTools MCP refuses files outside its
   workspace roots, including `~/.cache`. Upload one file per call into the
   issue's comment box, read the `user-attachments` markup from the textarea,
   clear the textarea (never submit), then fill the placeholder with
   `scripts/fill_images.py` and `gh api -X PATCH repos/<repo>/issues/N` the
   body. The marker must survive the PATCH. State → `done`. Delete the staging
   folder at the end.
3. Comments on existing issues: same upload flow, then post the comment with
   `gh api repos/<repo>/issues/N/comments` including the marker.
4. **Upload failure:** a single failed image → that issue gets the pending
   marker and the run continues. Chrome gone / logged out / upload control
   missing → keep creating the remaining issues **without images**, each with
   `images=pending` and a visible note; the next run attaches them first.
5. After all items exist: dependencies through REST with the blocker's
   internal id (gh 2.63.2 has no blocked-by flag; see
   `references/issue-format.md`).

### 12. Notion index

Per `references/notion-index.md`: find the row by Pasta ID (rows mode), create
or update it, rewrite only the managed sections (`update_content`, never
`replace_content`, never "Notas"), store `notion.page_id`. Write after the list
is frozen (step 8.5), after step 11, and at the end of every re-run. Content:
names and everything useful for later reading and search (explanation, summary,
decisions and definitions, time index with issue links, what was done, open
questions, Drive links). A Notion failure never blocks GitHub work: set
`notion.pending`, report it, sync first on the next run.

**Index-only path** (`--index-only`, "Só indexar", or no transcript): steps 1–5
and 12 only; no video, no GitHub writes.

### 13. Report and cleanup

Report in Portuguese: meeting code/date; project(s) and how they were decided;
created (repo#, title, labels), commented, skipped as already created or
duplicate, `needs-info` items, open questions (summary-only items, unclear
speech), images dropped as sensitive, pending images, uncovered transcript
spans, the Notion page link (or `notion.pending`), and a note that later body
edits re-trigger the repo's pre-triage. Never apply `P*`, `ready-*` or close
anything.

Cleanup only when every state item is `done` with no pending images: delete
`<run>/video`, `<run>/scenes`, `<run>/frames`; keep `state.json`. Otherwise keep
everything and say what remains. Close the dedicated tabs.

## Common Mistakes

1. Writing to any repo or to Notion before the owner confirmed the project.
2. Treating issue numbers, titles or `github.com/<repo>` pages on screen as
   project evidence (an app can show another project's issues and links; the
   concrete cases are in the project profiles).
3. A `gh` call without an explicit repo (it falls back to the cwd's repo).
4. Writing an issue from the Gemini summary alone (it paraphrases; quotes come
   from the transcript).
5. Using the frame at the request's timestamp without checking the scene
   index (the right view is often earlier).
6. Falling back to an older meeting when the newest is still processing.
7. Creating before writing state, or re-extracting a frozen list (ids change →
   duplicates).
8. Finding markers with `gh search` (index lag) instead of full REST listings.
9. Uploading in the owner's active tab, or leaving text in a comment box.
10. Pulling the video through the Drive connector (`download_file_content`
    returns base64 into the context; `read_file_content` returns nothing).
11. Marking any external fact as "conferido", or applying priority labels.
12. Leaving the tab strip, a notification or the camera tile in an image.
13. Treating Notion as the idempotency source, using `replace_content`, or
    editing the owner's "Notas" section.

## Scope

- **In scope:** Meet recordings in the owner's Drive about a project registered
  in `references/projects/` (or registered during the run with the owner);
  issues and comments in that project's repo; the Notion index of project
  meetings.
- **Out of scope:** recordings the owner does not associate with a project;
  implementing or triaging the issues; transcribing audio locally.
