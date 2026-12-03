---
name: forum-cerrado-criativo
description: >-
  Loads the working context of the Fórum Cerrado Criativo portfolio case (fictional 2-day conference website, repo igorbeduin/forum-cerrado-criativo) so the owner never has to write a context message: where code, GitHub issues, trama graph and the Notion ADR 016 board live, the MVP/v1/v2 roadmap (multi-stage schedule, speakers, My Agenda with conflict alerts, ticket tiers), the owner's standing rules, and which workflow to follow for each request. Use whenever the user mentions "forum-cerrado-criativo", "Fórum Cerrado Criativo", "site de evento", "site de conferência", "minha agenda do evento", or says "vamos trabalhar no fórum cerrado", "como está o site do evento", or runs /forum-cerrado-criativo.
---

# Fórum Cerrado Criativo

## Overview

A fictional 2-day design, technology and culture conference website concept for Igor's developer portfolio (`igorbeduin.com`, Wave 2): **Fórum Cerrado Criativo**. Built both to convert ticket buyers before the event and to act as a fast mobile pocket guide during the event, with a multi-stage filterable schedule, speaker drawers, `localStorage` 'Minha Agenda' with time-conflict warnings, simulated ticket registration and `Event` JSON-LD.

This skill is a **router**, not a copy of the docs. Facts here were recorded on
2026-12-03 and can become stale as the repo grows: re-read the live GitHub
issues, the Notion project page and the repository's own `AGENTS.md` / `DESIGN.md`
before stating anything as current. When this file and a live source disagree,
the live source wins.

Talk to the owner in **Brazilian Portuguese**. GitHub issues, Notion content,
PRs, commits and code comments are in Portuguese too (identifiers in English).

## Where things live

| What | Where |
| --- | --- |
| Public GitHub repository | `igorbeduin/forum-cerrado-criativo` (`https://github.com/igorbeduin/forum-cerrado-criativo`) |
| Local checkout (when cloned; stays on clean `main`) | `~/Coding/forum-cerrado-criativo` |
| Per-issue worktrees | `~/Coding/forum-cerrado-criativo-<N>` from `origin/main`, removed after merge |
| Live issue graph (read-only on public repo) | trama (`https://trama.beduinigor.workers.dev/r/igorbeduin/forum-cerrado-criativo/grafo`); load the `trama` skill when work touches trama |
| Notion project page (`Dashboard → Projetos`) | `https://app.notion.com/p/42b2916085e18116907edfabbdda9816` |
| Notion task board (ADR 016 scheme, prefix `FORUM`) | `Tarefas — Fórum Cerrado Criativo`, `collection://42b29160-85e1-8170-8fdd-000bce0b8395`. Fields: `Estado`, `Papel`, `Tipo`, `Prioridade`, `Ordem`, `Pai`/`Filhas`, `Bloqueada por`/`Bloqueia`, `Commit ou PR`, `Notas` |
| Version epics (`MVP → v1 → v2`) | #1 (MVP), #5 (v1), #8 (v2) (native GitHub `sub_issues` and `blocked_by`, mirrored in Notion) |
| Parent portfolio project | `igorbeduin.com` (`portfolio-igor` skill; Notion `https://app.notion.com/p/4252916085e1819e8075c204a63eb5ea`) |
| UI & design standards | `web-ui-house` (`expressive` mode) + `frontend-design` skills; project `DESIGN.md` once initialized |

## Workflow

### 1. Orient (always, before acting)

1. If `~/Coding/forum-cerrado-criativo` exists, read its `AGENTS.md` and `DESIGN.md` (if present),
   and check `git -C ~/Coding/forum-cerrado-criativo status -sb` and `git -C ~/Coding/forum-cerrado-criativo worktree list`.
   Report anything off `main`, dirty or left over; never discard anything.
2. Fetch the Notion project page ("Status", "Decisões", "Regras do dono") to
   pick up owner decisions recorded there.
3. Check the live GitHub issues before acting — GitHub is what trama reads live
   today (`trama` does not yet sync Notion ADR 016 boards automatically).

### 2. Snapshot (read-only; when the user gave no specific task, or asks for status)

Run these REST queries and summarize in a few lines, times in BRT:

```bash
gh api 'repos/igorbeduin/forum-cerrado-criativo/issues?state=open&per_page=100' \
  --jq '.[] | select(.pull_request == null) | {number, title, labels: [.labels[].name]}'
gh api 'repos/igorbeduin/forum-cerrado-criativo/pulls?state=open&per_page=100' \
  --jq '.[] | {number, title}'
gh api 'repos/igorbeduin/forum-cerrado-criativo/issues?labels=needs-triage&state=open&per_page=100' \
  --jq '.[] | {number, title}'
gh api 'repos/igorbeduin/forum-cerrado-criativo/issues?labels=ready-for-human&state=open&per_page=100' \
  --jq '.[] | {number, title}'
gh api 'repos/igorbeduin/forum-cerrado-criativo/issues?labels=needs-info&state=open&per_page=100' \
  --jq '.[] | {number, title}'
```

- Group open items by version epic (`MVP`, `v1`, `v2`), flagging blocked issues
  and noting any drift between GitHub and the Notion board (`FORUM`).
- Always end the snapshot by saying what is waiting on the owner (`needs-triage`,
  `ready-for-human`, `needs-info`).

### 3. Route the request

| The owner wants | Do this |
| --- | --- |
| Status ("como está?", "o que falta?") | Step 2 only, then list what the owner can unblock. |
| Triage / unblock issues | Per issue: plain-language summary, check dependencies/acceptance, ask decisions via the question tool (with a "do nothing" option), then update labels/comments in GitHub **and** mirror the status/decision in Notion in the same turn. |
| Work a specific issue, interactively | Clone `~/Coding/forum-cerrado-criativo` if not yet cloned; work in a worktree `~/Coding/forum-cerrado-criativo-<N>`; follow the repo's `AGENTS.md`, `web-ui-house` (`expressive` mode) and `frontend-design`; test responsiveness (`320`, `390`, `768`, `1280`, `1440` px), accessibility and Lighthouse; verify checks with `; echo "exit=$?"`; open PR with `Closes #N` and update both GitHub and the Notion task (`Notas` + `Estado`). |
| File a new issue | Create a self-contained GitHub issue (`needs-triage` + type: `bug`/`feat`/`chore`/`docs`), link it to its version epic via `sub_issues` and wire native `blocked_by` where order matters, then mirror the row and relations in `Tarefas — Fórum Cerrado Criativo`. |
| Design or UI changes | Follow `web-ui-house` (`expressive` mode) + `frontend-design`; keep a repo `DESIGN.md`; close every UI change with desktop + mobile screenshots and an accessibility check. |
| Deploy, custom domain, DNS or secrets | Only with the owner's explicit OK in this chat. Measure live mobile and desktop Lighthouse after deploy and record the numbers and date on the Notion project page. |
| Hard architectural or scope decision | Use the `blind-council` skill, then record the owner's choice in GitHub and Notion. |

## Owner rules

- **Dual tracking until ADR 016 sync lands:** GitHub Issues power the live trama
  graph, while the Notion page and ADR 016 database (`FORUM`) mirror
  decisions, status and tasks. Keep both in sync when triaging, deciding or closing work.
- **Public repo boundaries in trama:** because `igorbeduin/forum-cerrado-criativo` is public, trama opens
  its live graph automatically (read-only), but trama's Triage write buttons
  (`TRIAGE_REPOS`) and autonomous agent clock (`PRETRIAGE_REPOS`) do **not** run
  on it. Triage via GitHub/`gh` and execute in interactive local sessions.
- **Responsive & touch-first bar:** validate `320 px`, `375-390 px`, `768 px`,
  `1280 px` and `1440 px` with zero accidental horizontal scroll, no essential
  actions hidden behind `hover`, keyboard accessibility, `prefers-reduced-motion`
  and measured Lighthouse scores.
- **No AI-generated images** without the owner's explicit request and approval;
  use verified free-license media (with source, author and license) or code/SVG.
- **Mobile event-day UX:** the desktop multi-column schedule must collapse cleanly into a per-day/track timeline on mobile and stay lightweight for flaky cellular connections.
- **Concept transparency:** clearly label the event, speakers and ticket tiers as fictional.
- **Tooling & verification:** prefer `node_modules/.bin/<tool>` over `npx` once
  initialized; judge commands by `; echo "exit=$?"`, never by empty output.
- **Browser:** built-in browser first, or `chrome-devtools` MCP; never the
  Claude in Chrome extension.
- **Questions & decisions:** use the interactive question tool with a "do
  nothing" option; never leave a decision only in chat.
- **External actions** (production deploy, DNS, secrets, deleting anything):
  explicit owner OK in the current chat; never read, print or paste secret values.

## Common Mistakes

1. Trusting this skill over the live GitHub issues, Notion page or repository files.
2. Updating GitHub without mirroring the decision/status in Notion (or vice versa),
   assuming trama already syncs ADR 016 Notion boards automatically.
3. Expecting trama's Triage write buttons or autonomous clock to operate on this
   public repository (they are restricted to private allowlisted repos).
4. Designing only for desktop and skipping `320-390 px` touch-first verification.
5. Cramming a multi-stage desktop timetable onto a 390 px screen instead of adapting it into a clean mobile timeline.
6. Leaving decisions only in chat instead of recording them in the issue and the
   Notion project page's "Decisões" section.
