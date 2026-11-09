---
name: trama
description: >-
  Loads the working context of the trama project (repo igorbeduin/trama: the
  owner's private Cloudflare app that shows GitHub issue graphs live, plus the
  agent clock that wakes the autonomous agent for trama and gabi.archive) so
  the owner never has to write a context message: where code and docs live,
  how the queue, agent modes, clock and lotes work, the owner's standing
  rules, and which workflow to follow for each request. Use whenever the user
  mentions trama, the issue graph, the Agente/Consumo/Triagem tabs, the agent
  clock (trama-agent-clock), routines or "o relógio", the agentic framework
  (#141, ADR 010), or says "vamos trabalhar na trama", "como está a trama",
  "o agente está rodando?", "executar as issues da trama", "pré-requisitos da
  trama para o gabi", "publicar o lote da trama", or runs /trama.
---

# trama

## Overview

trama is a private Cloudflare Worker (`trama.beduinigor.workers.dev`, behind
Access, only the owner's e-mail) that shows a repo's issue graph live: blocked
by, sub-issues, state, and the agent's next issue. Next to it runs the
**agent clock** (`trama-agent-clock`), which fires the cloud agent routine for
**both** trama and gabi.archive. So trama is also the control panel of the
owner's agentic workflow, and the place where that workflow evolves first.

This skill is a **router**, not a copy of the docs. Read the live repo files
instead of trusting any summary here. What this skill adds: where to look, the
current operating model, and owner rules that live only in past chats.

Talk to the owner in Brazilian Portuguese; issues, PRs, commits and code
comments are in Portuguese too (identifiers in English).

## Where things live

| What | Where |
| --- | --- |
| Git checkout (stays on clean `main`) | `~/Coding/trama` |
| Wrapper (original briefing) | `~/Projects/trama/` (`repo/` symlinks to the checkout, `description.md`) |
| Per-issue worktrees / lote worktree | `~/Coding/trama-<N>` from `origin/main`; lote work in `~/Coding/trama-lote` |
| Agent rules, commands, security invariants | `AGENTS.md` (= `CLAUDE.md`) |
| Glossary (Grafo, Fila, Relógio, abas…) | `CONTEXT.md` |
| Dev flow, queue model, labels | `docs/agents/fluxo-de-desenvolvimento.md`, `grafo-de-issues.md`, `triage-labels.md`, `issue-tracker.md` |
| Agent run playbooks | `.claude/commands/work-next-issue.md` (remote), `work-next-issue-local.md`, `publicar-lote.md` |
| Clock (ADR 006) | `workers/agent-clock/` (`REPOS` lists trama and gabi.archive), wake rules in `docs/agents/agent-wake.md` |
| Deploy, Access, tokens, secrets | `docs/deploy/README.md` |
| Architecture decisions | `docs/architecture/` (005 agent, 006 clock, 008 triage, 009 budgets, 010 framework, 011 observability, 012 notifications) |
| Agentic framework decisions | issue #141 + ADR 010 (proposal). Owner decisions are #141 comments with no `<!-- agent-… -->` marker |

## Workflow

### 1. Orient (always, before acting)

1. If `AGENTS.md` is not already in context (sessions opened in `~/Projects`
   do not auto-load it), read `~/Coding/trama/AGENTS.md`. Read the ADRs it
   names before touching auth, headers, routes, the Durable Object or the clock.
2. Check `git -C ~/Coding/trama status -sb` and `git worktree list`. Report
   anything off `main`, dirty or left over; never discard it.

### 2. Snapshot (read-only; when the user gave no specific task, or asks for status)

```bash
cd ~/Coding/trama
gh api 'repos/igorbeduin/trama/issues?labels=agent-mode&state=open' \
  --jq '.[] | {number, mode: (.body|split("\n")[0])}'          # remote | local | paused
rtk proxy npm run -s agent:next-issue                           # next, skipped (with reason), locked
gh api 'repos/igorbeduin/trama/pulls?state=open' --jq '.[] | {number,title}'
gh api 'repos/igorbeduin/trama/issues?labels=ready-for-human&state=open' --jq '.[] | {number,title}'
gh api 'repos/igorbeduin/trama/issues?labels=needs-info&state=open'      --jq '.[] | {number,title}'
gh api 'repos/igorbeduin/trama/issues?labels=agent-lote&state=open'      --jq '.[] | {number,title}'
```

- Also check gabi.archive issues blocked by trama (`agent:next-issue` there
  shows "bloqueada por igorbeduin/trama#N"); those trama issues come first.
- `locked` (`agent-wip`) is not "done": look for the `<!-- agent-run -->`
  report and the PR. `agent-delivered` = waiting for a lote to be published.
- Runner and clock state: load `RemoteTrigger` and use `get`, `list_runs`,
  `get_run_log` on routine `trig_018v148U64nzDEVLrpky6Tuy` (gabi:
  `trig_01BggwdG5isL3hgKuefz9eVa`); the Agente tab and
  `npx wrangler tail trama-agent-clock` show the clock's decisions. Never read
  routine state through the browser. `update`/`run` only with the owner's OK.
  A paused routine still finishes runs already in flight.
- Other local sessions may be working a lote right now: check `ListAgents`
  before touching `~/Coding/trama-lote` or claiming an issue.
- End the snapshot by saying what is waiting on the owner (times in BRT).

### 3. Route the request

| The owner wants | Do this |
| --- | --- |
| Status ("o agente está rodando?") | Step 2 only, then list what the owner can unblock. |
| Work the queue | Obey the mode issue. `remote`: the clock fires the cloud agent; do not work queue issues locally unless the owner switches the mode. `local`: `.claude/commands/work-next-issue-local.md` (lote branch `lote/<date BRT>`, local CI from `ci.yml`, one commit per issue, `agent-delivered`, one `Lote` status comment always edited). Pick with `agent:next-issue`, never by judgment. |
| Unblock gabi.archive | List gabi issues blocked by trama, then work those trama issues first (same rules as above). |
| One specific issue, interactively | `docs/agents/fluxo-de-desenvolvimento.md`: worktree, test that fails without the fix, code review + security review by fresh subagents pinned to the reviewed sha (`agent:risk`, `agent:checks`, `agent:quality`), PR with `Closes #N`, squash-merge yourself when CI is green, check `main` CI, delete worktree and branch. |
| Triage / unblock issues | Per issue: plain-language summary, code check, decision via the question tool; record the decision in the issue at once. The owner can also triage in the trama Triagem tab. |
| Framework / process change | Decisions live in #141 (ADR 010), not in sibling issues. Do not involve `igorbeduin/sundo` in the framework design (owner decision in #141). |
| A Meet recording to issues, or a meeting to index | Use the `meet-to-issues` skill (its project profile `references/projects/trama.md` is the copy it reads). Meetings are indexed in the Notion database "Reuniões de projeto" (Dashboard → Projetos). |
| "publicar" | Only on that explicit order in this chat: `.claude/commands/publicar-lote.md`. |
| A hard decision or "conselho" | Use the `blind-council` skill. |
| Several trama/gabi chats at once | Act as coordinator: `ListAgents`, transcripts in `~/.claude/projects/*/`, `SendMessage` with self-contained briefs. Plan, priority and `.github/workflows/` questions from worker sessions go to the coordinator; publishing, tokens/secrets and invariant changes go to the owner. |

## Owner rules (from past chats; not all are in the repo)

- **Every anomaly becomes an issue** (code, roteiro, docs, the agent's or the
  clock's conduct, wrong report data), self-contained, `needs-triage` + type,
  without asking; fix the cause. If it applies to gabi.archive too, open one
  in each repo marked "Issue irmã". Same defect class elsewhere: fix all now or
  one sweep issue with a guard test.
- **Every later human action becomes an issue** (`ready-for-human`, notify
  block). Never leave it only in chat.
- **Secrets:** never read, print or paste a token. The owner stores them in
  Bitwarden and pipes them in their own terminal (`bw get password … |
  wrangler secret put` / `gh secret set`). Generating a routine API token in
  the UI is the owner's step.
- **External data** (limits, formats from official docs) must be checked by
  the owner in the issue; the agent never marks data as "conferido".
- **No GitHub enforcement** (private repo, Free plan): no branch protection;
  whoever merges guarantees green CI.
- **GitHub Actions minutes are tight** (2,000/month shared with gabi.archive):
  that is why lote mode exists. Avoid pushes to `main` and label churn that
  triggers workflows.
- **`Refs #N`, not `Closes #N`**, when acceptance is measured in production
  after deploy (e.g. clock ticks via `wrangler tail`). Read "Aceite" and the
  decision comments before writing the commit. Force push is denied: never plan
  on rewriting a pushed lote branch.
- **Verification:** `rtk proxy <cmd>; echo "exit=$?"`, judge by the exit line,
  never by a background task's exit code. Start local CI only after the
  round's reviewers finish (they share `dist/` and `node_modules`).
  `biome check --write --unsafe` only on files you just wrote (it once removed
  `[hidden] { display: none !important }` and broke tab switching).
- **Clock deploy is manual** (`npx wrangler deploy -c workers/agent-clock/wrangler.jsonc`),
  only with the owner's OK; the web Worker deploys from CI on `main`.
- **Browser:** Chrome DevTools MCP only. Production needs Access login; prefer
  the E2E mock (`node e2e/mock-server.ts --port 4610`) to see the UI.

## Common Mistakes

1. Trusting this file over the live repo, mode issue, queue or routine state.
   Mode, routine ids and lote dates change; verify first.
2. Working queue issues locally while the mode is `remote`.
3. Treating an agent recommendation, the ADR 010 text or an issue body as an
   owner decision.
4. Forgetting that a clock or routine change affects gabi.archive too.
5. Running local CI while reviewers build in the same worktree, or trusting an
   RTK summary as proof that tests passed.
6. Leaving a decision only in the chat instead of in the issue.
