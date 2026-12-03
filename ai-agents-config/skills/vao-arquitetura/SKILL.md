---
name: vao-arquitetura
description: >-
  Loads the working context of the Vão Arquitetura portfolio case (fictional residential architecture studio site, repo igorbeduin/vao-arquitetura) so the owner never has to write a context message: where code, GitHub issues, trama graph and the Notion ADR 016 board live, the MVP/v1/v2 roadmap (filterable works catalog, specs, before/after comparator, interactive floorplan), the owner's standing rules, and which workflow to follow for each request. Use whenever the user mentions "vao-arquitetura", "Vão Arquitetura", "site de arquitetura", "escritório de arquitetura", "planta baixa interativa", "antes e depois de reforma", or says "vamos trabalhar no vão", "como está o vão arquitetura", or runs /vao-arquitetura.
---

# Vão Arquitetura

## Overview

A fictional residential and renovation architecture studio website concept for Igor's developer portfolio (`igorbeduin.com`, Wave 2): **Vão Arquitetura**. Balances spatial storytelling with technical rigor through a filterable project catalog (typology, status, area in m^2), full technical sheets, an accessible before/after renovation comparator, and an interactive SVG floorplan linked to room photos.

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
| Public GitHub repository | `igorbeduin/vao-arquitetura` (`https://github.com/igorbeduin/vao-arquitetura`) |
| Local checkout (when cloned; stays on clean `main`) | `~/Coding/vao-arquitetura` |
| Per-issue worktrees | `~/Coding/vao-arquitetura-<N>` from `origin/main`, removed after merge |
| Live issue graph (read-only on public repo) | trama (`https://trama.beduinigor.workers.dev/r/igorbeduin/vao-arquitetura/grafo`); load the `trama` skill when work touches trama |
| Notion project page (`Dashboard → Projetos`) | `https://app.notion.com/p/42b2916085e1810287f2deff3bd5ff46` |
| Notion task board (ADR 016 scheme, prefix `VAO`) | `Tarefas — Vão Arquitetura`, `collection://42b29160-85e1-812d-b138-000b98cb5a8c`. Fields: `Estado`, `Papel`, `Tipo`, `Prioridade`, `Ordem`, `Pai`/`Filhas`, `Bloqueada por`/`Bloqueia`, `Commit ou PR`, `Notas` |
| Version epics (`MVP → v1 → v2`) | #1 (MVP), #5 (v1), #9 (v2) (native GitHub `sub_issues` and `blocked_by`, mirrored in Notion) |
| Parent portfolio project | `igorbeduin.com` (`portfolio-igor` skill; Notion `https://app.notion.com/p/4252916085e1819e8075c204a63eb5ea`) |
| UI & design standards | `web-ui-house` (`expressive` mode) + `frontend-design` skills; project `DESIGN.md` once initialized |

## Workflow

### 1. Orient (always, before acting)

1. If `~/Coding/vao-arquitetura` exists, read its `AGENTS.md` and `DESIGN.md` (if present),
   and check `git -C ~/Coding/vao-arquitetura status -sb` and `git -C ~/Coding/vao-arquitetura worktree list`.
   Report anything off `main`, dirty or left over; never discard anything.
2. Fetch the Notion project page ("Status", "Decisões", "Regras do dono") to
   pick up owner decisions recorded there.
3. Check the live GitHub issues before acting — GitHub is what trama reads live
   today (`trama` does not yet sync Notion ADR 016 boards automatically).

### 2. Snapshot (read-only; when the user gave no specific task, or asks for status)

Run these REST queries and summarize in a few lines, times in BRT:

```bash
gh api 'repos/igorbeduin/vao-arquitetura/issues?state=open&per_page=100' \
  --jq '.[] | select(.pull_request == null) | {number, title, labels: [.labels[].name]}'
gh api 'repos/igorbeduin/vao-arquitetura/pulls?state=open&per_page=100' \
  --jq '.[] | {number, title}'
gh api 'repos/igorbeduin/vao-arquitetura/issues?labels=needs-triage&state=open&per_page=100' \
  --jq '.[] | {number, title}'
gh api 'repos/igorbeduin/vao-arquitetura/issues?labels=ready-for-human&state=open&per_page=100' \
  --jq '.[] | {number, title}'
gh api 'repos/igorbeduin/vao-arquitetura/issues?labels=needs-info&state=open&per_page=100' \
  --jq '.[] | {number, title}'
```

- Group open items by version epic (`MVP`, `v1`, `v2`), flagging blocked issues
  and noting any drift between GitHub and the Notion board (`VAO`).
- Always end the snapshot by saying what is waiting on the owner (`needs-triage`,
  `ready-for-human`, `needs-info`).

### 3. Route the request

| The owner wants | Do this |
| --- | --- |
| Status ("como está?", "o que falta?") | Step 2 only, then list what the owner can unblock. |
| Triage / unblock issues | Per issue: plain-language summary, check dependencies/acceptance, ask decisions via the question tool (with a "do nothing" option), then update labels/comments in GitHub **and** mirror the status/decision in Notion in the same turn. |
| Work a specific issue, interactively | Clone `~/Coding/vao-arquitetura` if not yet cloned; work in a worktree `~/Coding/vao-arquitetura-<N>`; follow the repo's `AGENTS.md`, `web-ui-house` (`expressive` mode) and `frontend-design`; test responsiveness (`320`, `390`, `768`, `1280`, `1440` px), accessibility and Lighthouse; verify checks with `; echo "exit=$?"`; open PR with `Closes #N` and update both GitHub and the Notion task (`Notas` + `Estado`). |
| File a new issue | Create a self-contained GitHub issue (`needs-triage` + type: `bug`/`feat`/`chore`/`docs`), link it to its version epic via `sub_issues` and wire native `blocked_by` where order matters, then mirror the row and relations in `Tarefas — Vão Arquitetura`. |
| Design or UI changes | Follow `web-ui-house` (`expressive` mode) + `frontend-design`; keep a repo `DESIGN.md`; close every UI change with desktop + mobile screenshots and an accessibility check. |
| Deploy, custom domain, DNS or secrets | Only with the owner's explicit OK in this chat. Measure live mobile and desktop Lighthouse after deploy and record the numbers and date on the Notion project page. |
| Hard architectural or scope decision | Use the `blind-council` skill, then record the owner's choice in GitHub and Notion. |

## Owner rules

- **Dual tracking until ADR 016 sync lands:** GitHub Issues power the live trama
  graph, while the Notion page and ADR 016 database (`VAO`) mirror
  decisions, status and tasks. Keep both in sync when triaging, deciding or closing work.
- **Public repo boundaries in trama:** because `igorbeduin/vao-arquitetura` is public, trama opens
  its live graph automatically (read-only), but trama's Triage write buttons
  (`TRIAGE_REPOS`) and autonomous agent clock (`PRETRIAGE_REPOS`) do **not** run
  on it. Triage via GitHub/`gh` and execute in interactive local sessions.
- **Responsive & touch-first bar:** validate `320 px`, `375-390 px`, `768 px`,
  `1280 px` and `1440 px` with zero accidental horizontal scroll, no essential
  actions hidden behind `hover`, keyboard accessibility, `prefers-reduced-motion`
  and measured Lighthouse scores.
- **No AI-generated images** without the owner's explicit request and approval;
  use verified free-license media (with source, author and license) or code/SVG.
- **Touch interactions without scroll hijacking:** the before/after slider and interactive SVG floorplan must work smoothly on 360-390 px screens without fighting vertical scrolling or forcing awkward pinch-zoom.
- **Free-license architectural media only:** no AI-generated architectural renders without explicit owner OK; record source, author and license for every image.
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
5. Letting the before/after touch gesture break vertical scrolling on mobile or shipping uncredited architectural photos.
6. Leaving decisions only in chat instead of recording them in the issue and the
   Notion project page's "Decisões" section.
