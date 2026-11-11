---
name: gabi-archive
description: >-
  Loads the working context of the gabi.archive project (Gabi's digital
  portfolio, repo igorbeduin/gabi.archive) so the owner never has to write a
  context message: where the code and docs live, how the issue queue and the
  autonomous agent work, how trama tracks it, the owner's standing rules, and
  which workflow to follow for each kind of request. Use whenever the user
  mentions gabi.archive, "gabi", "o site/portfólio da Gabi", the admin panel,
  Acervo/Archive, Showcase, colagens, the gabi issue queue or agent, or says
  things like "vamos trabalhar no gabi", "como está o gabi.archive", "está
  parado?", "executar as issues do gabi", "triar/desbloquear issues do gabi",
  "criar issue no gabi", "publicar o lote", or runs /gabi-archive.
---

# gabi.archive

## Overview

Gabi's portfolio (`apps/web`, an Astro SSR Worker reading everything from R2)
plus a separate media admin (`apps/admin`, Cloudflare Pages behind Access), in
one monorepo. Work is driven entirely by GitHub issues and an autonomous agent;
the owner (Igor) triages, decides and publishes.

This skill is a **router**, not a copy of the docs. The repo documents itself;
read the live files instead of trusting any summary here. What this skill adds:
where to look, the current operating model, and owner rules that live only in
past chats.

Talk to the owner in Brazilian Portuguese; issues, PRs, commits and code
comments are in Portuguese too (identifiers in English).

## Where things live

| What | Where |
| --- | --- |
| Git checkout (stays on clean `main`) | `~/Coding/gabi.archive` |
| Wrapper with non-git assets | `~/Projects/gabi.archive/` (`repo/` symlinks to the checkout, `description.md` = original UX dossier) |
| Per-issue worktrees | `~/Coding/gabi.archive-<N>` from `origin/main`, removed after merge |
| Agent rules, commands, invariants | `AGENTS.md` (= `CLAUDE.md`) |
| Domain glossary (official terms) | `CONTEXT.md` |
| Queue, labels, issue conventions | `docs/agents/issue-tracker.md`, `docs/agents/triage-labels.md`, ADR 012 |
| Agent run playbooks | `.claude/commands/work-next-issue.md` (remote), `work-next-issue-local.md`, `publicar-lote.md` |
| Architecture decisions | `docs/architecture/` (ADRs 001-016; 016 = security invariants) |
| Deploy topology, URLs, secrets | `docs/deploy/README.md` |
| Issue graph dashboard + agent clock | trama (`igorbeduin/trama`, `~/Coding/trama`, Worker `trama.beduinigor.workers.dev`, tab "Agente"); load the `trama` skill when the work touches it |
| Production site | `gabi-archive.beduinigor.workers.dev`, the only entry point (the old static Pages project was deleted on 2026-11-11, #82) |
| Static (SSG) reference for future tests | `docs/history/site-estatico-pages.md`, git tag and release `ssg-pages-final`, issue #69 |

## Workflow

### 1. Orient (always, before acting)

1. If `AGENTS.md` is not already in context (sessions opened in `~/Projects`
   do not auto-load it), read `~/Coding/gabi.archive/AGENTS.md`. Read
   `CONTEXT.md` when the task touches domain terms, and the ADRs that
   `AGENTS.md` points to for animation, media, navigation or security work.
2. Check the main checkout: `git -C ~/Coding/gabi.archive status -sb` and
   `git worktree list`. If it is off `main`, dirty or has stashes, report it;
   never discard anything.

### 2. Snapshot (read-only; when the user gave no specific task, or asks for status)

Run these and summarize in a few lines, times in BRT:

```bash
cd ~/Coding/gabi.archive
gh api 'repos/igorbeduin/gabi.archive/issues?labels=agent-mode&state=open' \
  --jq '.[] | {number, mode: (.body|split("\n")[0])}'      # remote | local | paused
rtk proxy npm run -s agent:next-issue                       # next, skipped (with reason), locked
gh api 'repos/igorbeduin/gabi.archive/pulls?state=open' --jq '.[] | {number,title}'
gh api 'repos/igorbeduin/gabi.archive/issues?labels=ready-for-human&state=open' --jq '.[] | {number,title}'
gh api 'repos/igorbeduin/gabi.archive/issues?labels=needs-info&state=open'      --jq '.[] | {number,title}'
gh api 'repos/igorbeduin/gabi.archive/issues?labels=needs-triage&state=open'    --jq '.[] | {number,title}'
```

- `skipped` reasons like "bloqueada por igorbeduin/trama#N" mean gabi waits on
  a trama issue; name it and what unblocks it.
- `locked` (`agent-wip`) means a run claimed it. `agent-wip` alone is not
  "done": look for the `<!-- agent-run -->` report and the PR.
- Remote runner state: load the `RemoteTrigger` tool and use `get`,
  `list_runs`, `get_run_log` on routine `trig_01BggwdG5isL3hgKuefz9eVa`. It is
  fired by trama's `trama-agent-clock` Worker (no cron). Never read routine
  state through the browser. `update`/`run` only with the owner's OK.
- Always end the snapshot by saying what is waiting on the owner.

### 3. Route the request

| The owner wants | Do this |
| --- | --- |
| Status ("está parado?", "o que falta?") | Step 2 only, then list what the owner can unblock. |
| Work the queue | Obey the mode issue. `remote`: the cloud agent does it; do not work queue issues locally unless the owner switches the mode. `local`: follow `.claude/commands/work-next-issue-local.md` (lote branch, local CI, one commit per issue, no PR). Pick with `agent:next-issue`, never by judgment. |
| One specific issue, interactively | `AGENTS.md` "Como executar uma issue": worktree, test that fails without the fix, code review + security review by fresh subagents, PR "Por quê / O que muda / Validação" + `Closes #N`, squash-merge yourself when CI is green, check `main` CI, remove the worktree. Invariant changes (ADR 016) are merged by the owner, not by you. |
| Triage / "me entreviste" / unblock issues | Per issue: plain-language summary first, then code verification, then the decision via the question tool. Write each decision into the issue (body or comment) immediately. |
| File an issue | Self-contained (problem, acceptance, decisions, deps, file paths, what not to do). Labels per `triage-labels.md`; add to Project 1 with `gh project item-add 1 --owner igorbeduin --url <url>`. `ready-for-human` needs the `<!-- notify -->` block. |
| A Meet recording to issues, or a meeting to index | Use the `meet-to-issues` skill (its project profile `references/projects/gabi-archive.md` is the copy it reads). Meetings are indexed in the Notion database "Reuniões de projeto" (Dashboard → Projetos). |
| "publicar" | Only on that explicit order in this chat: `.claude/commands/publicar-lote.md`. |
| A hard decision or "conselho" | Use the `blind-council` skill. |
| Several gabi chats at once | Act as coordinator: find them with `ListAgents` and transcripts in `~/.claude/projects/*/`, brief each with `SendMessage` so they do not collide (worktrees, `agent-wip`, order). |

## Owner rules (from past chats; not all are in the repo)

- **Every anomaly becomes an issue.** Wrong, outdated or nonsensical behavior
  in code, docs, roteiro or the agent's own conduct: open a self-contained
  issue (`needs-triage` + type) without asking, fix the cause, and mention the
  number. Same class of defect elsewhere: fix all now or open one sweep issue
  with a guard test, never one issue per occurrence.
- **Every later human action becomes an issue** (`ready-for-human` + type,
  notify block, on the board). Never leave it only in chat.
- **Local-only references** (a PDF or print on the owner's machine): find it
  together now, crop the relevant part and attach it to the issue; use
  `needs-info` only if it cannot be found.
- **External actions need explicit confirmation**: Cloudflare dashboard, R2
  writes, Access, secrets, deleting anything. Never read, print or paste a
  token; the owner runs secret steps in their own terminal.
- **R2 is the only source of content.** Never run `npm run db:push`; never
  overwrite R2 documents with the mirror; the admin owns media deletes.
- **No GitHub enforcement exists** (private repo, Free plan: no branch
  protection). Never call a repo check "blocking"; say what it really stops
  (the deploy).
- **`Refs #N`, not `Closes #N`**, when acceptance can only be measured in
  production after deploy. Never plan on force-pushing a published branch.
- **Verification output:** run checks via `rtk proxy <cmd>; echo "exit=$?"` and
  judge by the exit line, never by a background task's exit code or empty
  output. Do not run local CI while reviewer subagents build or test in the same
  worktree. `biome check --write --unsafe` only on files you just wrote.
- **Browser:** Chrome DevTools MCP only (never Claude in Chrome).
- **Decisions to the owner** only for publishing, tokens/secrets, security
  invariants/ADRs and product choices; use the question tool with a "do
  nothing" option.

## Common Mistakes

1. Trusting this file over the live repo, mode issue or queue output. Facts
   here (mode, routine id, URLs) can be stale; verify before relying on them.
2. Working queue issues locally while the mode is `remote` (the cloud runner
   and the local session collide on the same issue).
3. Reading comments with `gh issue view`: use the REST calls, which carry
   `author_association` (agent markers only count from `OWNER`).
4. Connecting Git to a Cloudflare Pages project of this repo, or leaving a
   temporary static test deploy online after measuring (the old Git-connected
   Pages build failed on every push and caused a false regression alarm).
5. Editing on the main checkout instead of a worktree, or leaving a merged
   worktree/branch behind.
6. Leaving a decision only in the chat instead of in the issue.
