---
name: favo
description: >-
  Loads the working context of the Favo project (Igor's real personal
  cross-platform app — responsive Web + native iOS and Android — for organizing
  friend-group meetups, known places with map APIs, place voting, chat/files,
  pinned messages, minutes, session/place history, per-group activity modules
  and group merging; repo igorbeduin/favo) so the owner never has to write a
  context message: where code, GitHub issues, trama graph and the Notion ADR
  016 board live, the MVP/v0/v1/v2 roadmap, the owner's standing rules, and
  which workflow to follow for each request. Use whenever the user mentions
  "favo", "Favo", "app de encontros", "marcar encontros", "colmeia de amigos",
  "votação de locais", "módulos de grupo", "mesclar grupos", or says "vamos
  trabalhar no favo", "como está o favo", "triar issues do favo", "entrevista
  do favo", or runs /favo.
---

# Favo

## Overview

**Favo** is a real personal product built by Igor and featured in his developer
portfolio (`igorbeduin.com`, Category `Real`, Wave `Onda 1`). It is a
cross-platform app (**responsive Web** + **native iOS and Android**) for
organizing meetups among friend groups ("favos"), combining known places with
strong map API support, place proposals and voting, group chat with files and
pinned messages, cover photos, structured minutes ("atas"), place/event history
with notes, modular per-group features (Magic: The Gathering, board games,
in-person sports, e-sports, cinema, book clubs, birthdays/events, bars, picnics,
meetings) and merging two groups while preserving history and statistics.

This skill is a **router**, not a copy of the docs. Facts here were recorded on
2026-12-04 and can become stale as the repo and interview decisions evolve:
re-read the live GitHub issues, the Notion project page and the repository's
own `AGENTS.md` / `CONTEXT.md` / `DESIGN.md` before stating anything as
current. When this file and a live source disagree, the live source wins.

Talk to the owner in **Brazilian Portuguese**. GitHub issues, Notion content,
PRs, commits and code comments are in Portuguese too (identifiers in English).

## Where things live

| What | Where |
| --- | --- |
| Public GitHub repository | `igorbeduin/favo` (`https://github.com/igorbeduin/favo`) |
| Local checkout (when cloned; stays on clean `main`) | `~/Coding/favo` |
| Per-issue worktrees | `~/Coding/favo-<N>` from `origin/main`, removed after merge |
| Live issue graph (read-only on public repo) | trama (`https://trama.beduinigor.workers.dev/r/igorbeduin/favo/grafo`); load the `trama` skill when work touches trama |
| Notion project page (`Dashboard → Projetos`) | `https://app.notion.com/p/42c2916085e18136bf6eeba0fd55cd7d` |
| Notion task board (ADR 016 scheme, prefix `FAVO`) | `Tarefas — Favo`, `collection://42c29160-85e1-8190-84b2-000b75db3af6`. Fields: `Estado`, `Papel`, `Tipo`, `Prioridade`, `Ordem`, `Pai`/`Filhas`, `Bloqueada por`/`Bloqueia`, `Commit ou PR`, `Notas` |
| Version epics (`MVP → v0 → v1 → v2`) | #1 (MVP), #7 (v0), #12 (v1), #17 (v2) (native GitHub `sub_issues` and `blocked_by`, mirrored in Notion) |
| Parent portfolio project & index | `igorbeduin.com` (`portfolio-igor` skill; Notion `https://app.notion.com/p/4252916085e1819e8075c204a63eb5ea`, row in `Projetos do portfólio`: `Real` / `Onda 1`) |
| Repo docs (once initialized) | `AGENTS.md` (= `CLAUDE.md`), `CONTEXT.md`, `DESIGN.md`, `docs/architecture/` (ADRs) |
| UI & design standards | `web-ui-house` + `frontend-design` skills; project `DESIGN.md` once initialized |

## Workflow

### 1. Orient (always, before acting)

1. If `~/Coding/favo` exists, read its `AGENTS.md`, `CONTEXT.md` and `DESIGN.md`
   (if present), and check `git -C ~/Coding/favo status -sb` and
   `git -C ~/Coding/favo worktree list`. Report anything off `main`, dirty or
   left over; never discard anything.
2. Fetch the Notion project page ("Status", "Decisões", "Regras do dono") to
   pick up owner decisions recorded there.
3. Check the live GitHub issues before acting — GitHub is what trama reads live
   today (`trama` does not yet sync Notion ADR 016 boards automatically).

### 2. Snapshot (read-only; when the user gave no specific task, or asks for status)

Run these REST queries and summarize in a few lines, times in BRT:

```bash
gh api 'repos/igorbeduin/favo/issues?state=open&per_page=100' \
  --jq '.[] | select(.pull_request == null) | {number, title, labels: [.labels[].name]}'
gh api 'repos/igorbeduin/favo/pulls?state=open&per_page=100' \
  --jq '.[] | {number, title}'
gh api 'repos/igorbeduin/favo/issues?labels=needs-triage&state=open&per_page=100' \
  --jq '.[] | {number, title}'
gh api 'repos/igorbeduin/favo/issues?labels=ready-for-human&state=open&per_page=100' \
  --jq '.[] | {number, title}'
gh api 'repos/igorbeduin/favo/issues?labels=needs-info&state=open&per_page=100' \
  --jq '.[] | {number, title}'
```

- Group open items by version epic (`MVP`, `v0`, `v1`, `v2`), flagging blocked
  issues and noting any drift between GitHub and the Notion board (`FAVO`).
- Always end the snapshot by saying what is waiting on the owner (`needs-triage`,
  `ready-for-human`, `needs-info`).

### 3. Route the request

| The owner wants | Do this |
| --- | --- |
| Status ("como está?", "o que falta?") | Step 2 only, then list what the owner can unblock. |
| Iterative discovery / triage / unblock issues | Go topic by topic or issue by issue: summarize concisely, check dependencies/acceptance, ask decisions via the interactive question tool (always with a "do nothing" option), then write each decision into the GitHub issue(s) **and** mirror the status/decision on the Notion project page ("Decisões") and `Tarefas — Favo` in the same turn. |
| Work a specific issue, interactively | Clone `~/Coding/favo` if not yet cloned; work in a worktree `~/Coding/favo-<N>`; follow the repo's `AGENTS.md`, `web-ui-house` and `frontend-design`; validate responsiveness (`320`, `390`, `768`, `1280`, `1440` px), accessibility, performance/SEO and native mobile parity where applicable; verify checks with `; echo "exit=$?"`; open PR with `Closes #N` and update both GitHub and the Notion task (`Notas`, `Commit ou PR`, `Estado`). |
| File a new issue | Create a self-contained GitHub issue (`needs-triage` + type: `bug`/`feat`/`chore`/`docs`), link it to its version epic via native `sub_issues` and wire native `blocked_by` where order matters, then mirror the row and relations in `Tarefas — Favo`. |
| Design or UI changes | Follow `web-ui-house` + `frontend-design`; keep the repo's `DESIGN.md` updated; close every UI change with desktop + mobile screenshots and an accessibility check. |
| Hard architectural, stack or scope decision | Use the `blind-council` skill when requested or high-stakes, then record the owner's decision in ADRs, GitHub and Notion. |
| Deploy, app store release, DNS, API keys or secrets | Only with the owner's explicit OK in this chat. Measure live mobile and desktop Lighthouse / performance after deploy and record the numbers and date on the Notion project page. |

## Owner rules

- **Dual tracking until ADR 016 sync lands:** GitHub Issues power the live trama
  graph, while the Notion page and ADR 016 database (`FAVO`) mirror decisions,
  status and tasks. Keep both in sync when triaging, deciding or closing work.
- **Public repo boundaries in trama:** because `igorbeduin/favo` is public,
  trama opens its live graph automatically (read-only), but trama's Triage write
  buttons (`TRIAGE_REPOS`) and autonomous agent clock (`PRETRIAGE_REPOS`) do
  **not** run on it. Triage via GitHub/`gh` + Notion and execute in interactive
  local sessions.
- **Cross-platform, performance & SEO bar:** deliver a responsive Web app
  (validating `320 px`, `375-390 px`, `768 px`, `1280 px` and `1440 px+` with
  zero accidental horizontal scroll, keyboard accessibility, WCAG AA+ and
  `prefers-reduced-motion`) **and** native iOS and Android apps, optimizing for
  maximum performance and SEO across every release.
- **Visual direction (beehive / favos):** groups represented as warm hexagonal
  niches/sofas/rooms/tables with bees performing each group's activity (reading,
  gaming, sports, watching movies, having a beer). Keep the canonical design
  decisions in `DESIGN.md`.
- **No AI-generated images** without the owner's explicit request and approval;
  prefer original vector/SVG artwork, design tools or verified free-license
  media (with source, author and license).
- **Every anomaly becomes an issue:** wrong, outdated or inconsistent behavior
  in code, docs or tracking gets a self-contained issue (`needs-triage` + type)
  mirrored in Notion.
- **Every later human action becomes an issue** (`ready-for-human` + type,
  mirrored in Notion). Never leave it only in chat.
- **Tooling & verification:** prefer `node_modules/.bin/<tool>` over `npx` once
  initialized; judge commands by `; echo "exit=$?"`, never by empty output.
- **Browser:** built-in browser first, or `chrome-devtools` MCP; never the
  Claude in Chrome extension.
- **Questions & decisions:** use the interactive question tool with a "do
  nothing" option; never leave a decision only in chat.
- **External actions & secrets:** production deploys, app store releases, maps
  billing/keys, DNS or deleting anything require explicit owner OK in the
  current chat; never read, print or paste secret values.

## Common Mistakes

1. Trusting this skill over the live GitHub issues, Notion page or repository
   files (`AGENTS.md`, `CONTEXT.md`, `DESIGN.md`, ADRs).
2. Updating GitHub without mirroring the decision/status/relations in Notion
   (or vice versa), assuming trama already syncs ADR 016 Notion boards
   automatically.
3. Expecting trama's Triage write buttons or autonomous clock to operate on
   this public repository (they are restricted to private allowlisted repos).
4. Treating Web as desktop-only or forgetting native iOS/Android constraints,
   map APIs and SEO when designing shared architecture or features.
5. Designing group-specific features as hardcoded one-offs instead of modular
   per-group capabilities that cleanly survive group merging.
6. Leaving interview or triage decisions only in chat instead of recording them
   in the GitHub issues and the Notion project page's "Decisões" section.
