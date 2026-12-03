---
name: festa-brasa
description: >-
  Loads the working context of the Festa Brasa portfolio case (fictional mobile-first cultural party site with RSVP and secret-location unlock, repo igorbeduin/festa-brasa) so the owner never has to write a context message: where code, GitHub issues, trama graph and the Notion ADR 016 board live, the MVP/v1/v2 roadmap (edition page, lineup, RSVP/guest list, secret address unlock), the owner's standing rules, and which workflow to follow for each request. Use whenever the user mentions "festa-brasa", "Festa Brasa", "site de festa", "edição solstício", "local secreto", or says "vamos trabalhar na festa brasa", "como está a festa brasa", or runs /festa-brasa.
---

# Festa Brasa

## Overview

A fictional mobile-first cultural party website concept for Igor's developer portfolio (`igorbeduin.com`, Wave 2): **Festa Brasa (Edição Solstício)**. Built primarily for links shared on WhatsApp and Instagram, featuring an edition countdown, lineup timetable, scannable guest guide, simulated guest-list RSVP with guest limits and confirmation codes, and an interactive secret-location unlock flow.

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
| Public GitHub repository | `igorbeduin/festa-brasa` (`https://github.com/igorbeduin/festa-brasa`) |
| Local checkout (when cloned; stays on clean `main`) | `~/Coding/festa-brasa` |
| Per-issue worktrees | `~/Coding/festa-brasa-<N>` from `origin/main`, removed after merge |
| Live issue graph (read-only on public repo) | trama (`https://trama.beduinigor.workers.dev/r/igorbeduin/festa-brasa/grafo`); load the `trama` skill when work touches trama |
| Notion project page (`Dashboard → Projetos`) | `https://app.notion.com/p/42b2916085e181cdb7f3f7144152eb78` |
| Notion task board (ADR 016 scheme, prefix `BRASA`) | `Tarefas — Festa Brasa`, `collection://42b29160-85e1-81ac-ad9b-000b48e4d8f4`. Fields: `Estado`, `Papel`, `Tipo`, `Prioridade`, `Ordem`, `Pai`/`Filhas`, `Bloqueada por`/`Bloqueia`, `Commit ou PR`, `Notas` |
| Version epics (`MVP → v1 → v2`) | #1 (MVP), #5 (v1), #8 (v2) (native GitHub `sub_issues` and `blocked_by`, mirrored in Notion) |
| Parent portfolio project | `igorbeduin.com` (`portfolio-igor` skill; Notion `https://app.notion.com/p/4252916085e1819e8075c204a63eb5ea`) |
| UI & design standards | `web-ui-house` (`expressive` mode) + `frontend-design` skills; project `DESIGN.md` once initialized |

## Workflow

### 1. Orient (always, before acting)

1. If `~/Coding/festa-brasa` exists, read its `AGENTS.md` and `DESIGN.md` (if present),
   and check `git -C ~/Coding/festa-brasa status -sb` and `git -C ~/Coding/festa-brasa worktree list`.
   Report anything off `main`, dirty or left over; never discard anything.
2. Fetch the Notion project page ("Status", "Decisões", "Regras do dono") to
   pick up owner decisions recorded there.
3. Check the live GitHub issues before acting — GitHub is what trama reads live
   today (`trama` does not yet sync Notion ADR 016 boards automatically).

### 2. Snapshot (read-only; when the user gave no specific task, or asks for status)

Run these REST queries and summarize in a few lines, times in BRT:

```bash
gh api 'repos/igorbeduin/festa-brasa/issues?state=open&per_page=100' \
  --jq '.[] | select(.pull_request == null) | {number, title, labels: [.labels[].name]}'
gh api 'repos/igorbeduin/festa-brasa/pulls?state=open&per_page=100' \
  --jq '.[] | {number, title}'
gh api 'repos/igorbeduin/festa-brasa/issues?labels=needs-triage&state=open&per_page=100' \
  --jq '.[] | {number, title}'
gh api 'repos/igorbeduin/festa-brasa/issues?labels=ready-for-human&state=open&per_page=100' \
  --jq '.[] | {number, title}'
gh api 'repos/igorbeduin/festa-brasa/issues?labels=needs-info&state=open&per_page=100' \
  --jq '.[] | {number, title}'
```

- Group open items by version epic (`MVP`, `v1`, `v2`), flagging blocked issues
  and noting any drift between GitHub and the Notion board (`BRASA`).
- Always end the snapshot by saying what is waiting on the owner (`needs-triage`,
  `ready-for-human`, `needs-info`).

### 3. Route the request

| The owner wants | Do this |
| --- | --- |
| Status ("como está?", "o que falta?") | Step 2 only, then list what the owner can unblock. |
| Triage / unblock issues | Per issue: plain-language summary, check dependencies/acceptance, ask decisions via the question tool (with a "do nothing" option), then update labels/comments in GitHub **and** mirror the status/decision in Notion in the same turn. |
| Work a specific issue, interactively | Clone `~/Coding/festa-brasa` if not yet cloned; work in a worktree `~/Coding/festa-brasa-<N>`; follow the repo's `AGENTS.md`, `web-ui-house` (`expressive` mode) and `frontend-design`; test responsiveness (`320`, `390`, `768`, `1280`, `1440` px), accessibility and Lighthouse; verify checks with `; echo "exit=$?"`; open PR with `Closes #N` and update both GitHub and the Notion task (`Notas` + `Estado`). |
| File a new issue | Create a self-contained GitHub issue (`needs-triage` + type: `bug`/`feat`/`chore`/`docs`), link it to its version epic via `sub_issues` and wire native `blocked_by` where order matters, then mirror the row and relations in `Tarefas — Festa Brasa`. |
| Design or UI changes | Follow `web-ui-house` (`expressive` mode) + `frontend-design`; keep a repo `DESIGN.md`; close every UI change with desktop + mobile screenshots and an accessibility check. |
| Deploy, custom domain, DNS or secrets | Only with the owner's explicit OK in this chat. Measure live mobile and desktop Lighthouse after deploy and record the numbers and date on the Notion project page. |
| Hard architectural or scope decision | Use the `blind-council` skill, then record the owner's choice in GitHub and Notion. |

## Owner rules

- **Dual tracking until ADR 016 sync lands:** GitHub Issues power the live trama
  graph, while the Notion page and ADR 016 database (`BRASA`) mirror
  decisions, status and tasks. Keep both in sync when triaging, deciding or closing work.
- **Public repo boundaries in trama:** because `igorbeduin/festa-brasa` is public, trama opens
  its live graph automatically (read-only), but trama's Triage write buttons
  (`TRIAGE_REPOS`) and autonomous agent clock (`PRETRIAGE_REPOS`) do **not** run
  on it. Triage via GitHub/`gh` and execute in interactive local sessions.
- **Responsive & touch-first bar:** validate `320 px`, `375-390 px`, `768 px`,
  `1280 px` and `1440 px` with zero accidental horizontal scroll, no essential
  actions hidden behind `hover`, keyboard accessibility, `prefers-reduced-motion`
  and measured Lighthouse scores.
- **No AI-generated images** without the owner's explicit request and approval;
  use verified free-license media (with source, author and license) or code/SVG.
- **Motion & mobile budget:** keep animations lightweight, strictly honor `prefers-reduced-motion`, and avoid heavy third-party audio/player embeds that hurt mobile Lighthouse scores.
- **Do not mix with personal birthday repo:** this is a public fictional portfolio concept, completely separate from `aniversario.igorbeduin.com` (`aniversario` skill).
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
5. Embedding heavy third-party playlist iframes that tank mobile performance, or mixing data from the owner's private birthday site (`aniversario`).
6. Leaving decisions only in chat instead of recording them in the issue and the
   Notion project page's "Decisões" section.
