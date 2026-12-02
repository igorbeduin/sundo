---
name: morphing-menace
description: >-
  Loads the working context of The Morphing Menace 2.0, the owner's 2019 UnB
  C++/SDL2 metroidvania rebuilt for the browser (freestanding C++ to
  WebAssembly, WebGL2, Cloudflare), so the owner never has to write a context
  message: the Notion project page and task board that are the single source
  of truth, the repo and its budgets, how to build, test and deploy, the
  owner's standing rules, and which workflow to follow for each request. Use
  whenever the user mentions "Morphing Menace", "Morphin Menace", "o jogo",
  "meu jogo", "jogo do parasita", "hivemind", "versão 2.0 do jogo", "jogo no
  browser", "jogo no navegador", "fase/mapa/inimigo/boss do jogo", "física do
  pulo", "fps do jogo", "leveza do jogo", or says "vamos trabalhar no jogo",
  "como está o jogo", "o que falta no jogo", "publica o jogo", or runs
  /morphing-menace.
---

# The Morphing Menace 2.0

## Overview

A 2D metroidvania by Igor and Raphael R. C. Barbosa (UnB, 2019/1): a
shapeshifting parasite absorbs enemies and takes their form to defeat the
hivemind. Version 2.0 runs in the browser and must be as light as possible.
The simulation is C++ with no libc, heap or SDL, compiled to WebAssembly; a
small TypeScript host does WebGL2, audio, input and the HTML screens. Art and
sound are the originals, processed by `tools/bake.py`.

This skill is a **router**, not a copy of the docs. Facts here were recorded
on 2026-12-01: re-read Notion and the repo before stating anything as
current. When this file and a live source disagree, the live source wins;
open a task about the stale line.

Talk to the owner in **Brazilian Portuguese**. Notion content, commits and
code comments are in Portuguese (identifiers in English).

## Where things live

| What | Where |
| --- | --- |
| Project page, single source of truth (Dashboard → Projetos) | Notion `https://app.notion.com/p/4292916085e18149a6d5dbd295eceefa` |
| Tasks (trama's ADR 016 scheme, prefix `MORPH`, board view) | Notion "Tarefas do Morphing Menace", `collection://42929160-85e1-814a-9003-000b692b48ef`. Fields: `Estado`, `Papel`, `Tipo`, `Prioridade`, `Ordem`, `Bloqueada por`/`Bloqueia`, `Pai`/`Filhas`, `Commit ou PR`, `Notas` |
| Code checkout | `~/Coding/MorphingMenace`, branch `v2` of the public repo `igorbeduin/MorphingMenace` (default branch `master` is the 2019 game) |
| Wrapper folder | `~/Projects/morphing-menace/` (`repo` symlinks to the checkout) |
| Rules, commands, budgets | `AGENTS.md` (= `CLAUDE.md`) |
| Why this engine; measured numbers | `docs/architecture/001-motor-web.md` |
| Every deviation from the 2019 game | `docs/architecture/002-diferencas-do-original.md` |
| Deploy | `docs/deploy/README.md`; Worker `morphing-menace`, live at `https://morphing-menace.beduinigor.workers.dev` |
| Original game, reference only | `src/`, `include/`, `assets/` |
| State model this board copies | trama `docs/agents/grafo-de-issues.md`, `triage-labels.md`, ADR 016 (load the `trama` skill) |

## Workflow

### 1. Orient (always, before acting)

1. Fetch the Notion project page ("Status", "Decisões", "Regras do dono").
2. Read `~/Coding/MorphingMenace/AGENTS.md`, plus ADR 002 when touching
   gameplay.
3. `git -C ~/Coding/MorphingMenace status -sb`. Report a dirty tree or an
   unexpected branch; never discard anything.

### 2. Snapshot (read-only; when no specific task is given or status is asked)

1. Query the tasks whose `Estado` is not `Fechada`, by `Estado`, then
   `Prioridade`, then `Ordem`.
2. Next for the agent: `Pronta p/ agente` with no open `Bloqueada por` and no
   open `Filhas`. Order by effective priority (a task inherits the highest
   priority among the tasks it blocks), then `Ordem`.
3. End by saying what waits on the owner (`Pronta p/ humano`,
   `Espera resposta`, `Triagem`). Times in BRT.

### 3. Route the request

| The owner wants | Do this |
| --- | --- |
| Status | Step 2 only, then what the owner can unblock. |
| Work on the game | Pick or create the task, set `Em andamento`, write a test that fails without the change, implement, run the checks, set `Entregue` (or `Fechada` once deployed and verified) with what was verified in `Notas`. |
| Gameplay tuning ("o pulo está baixo") | Constants at the top of `core/core.cpp`. Then `npm run check` **and** `node test/playthrough.mjs`: a change that makes the game unwinnable is not done. Update ADR 002. |
| Art, map or sound | Change `tools/bake.py`, never `assets/`. Run only the needed stage (`bake.py map world atlas screens audio`), look at `build/world-preview.png` and at `node test/replay.mjs` shots. |
| "Está leve?" / performance | `node test/perf.mjs`, only with a quiet machine (`uptime` load below 1). Measure an empty page in the same run as a control; if the control is slow, the number says nothing about the game. Record date, machine and method in ADR 001. |
| File a task | Self-contained (problem, acceptance, decisions, options). `Estado` and `Papel` must agree; new work is born `Triagem` / `needs-triage` with a `Tipo`. |
| Decision | Ask with the question tool; write the answer into the task and the page's "Decisões" in the same turn. |
| Deploy | Only with the owner's explicit OK in this chat. Follow `docs/deploy/README.md`, then run the e2e against production and update "Status". |
| Push, PR, domain, DNS | Only with the owner's explicit OK in this chat. The repo is public and has a co-author. |

## Owner rules

- **Everything lives in Notion.** No GitHub Issues for this project; no
  decision or pending owner action only in chat.
- **Every anomaly becomes a task**; fix the cause. Same class of defect
  elsewhere: one sweep task with a guard test.
- **Light above all.** Budgets in `AGENTS.md`; breaking one needs an ADR.
- **Honest numbers.** Never compare measurements taken in different
  conditions as one before/after.
- **No AI-generated images** without the owner's explicit OK. Filling the map
  reuses the game's own rock texture.
- **Credits** name only people with a source; ask the owner before adding.
- **Questions** through the question tool, always with a "do nothing" option.
- **Browser:** built-in browser or `chrome-devtools` MCP; never Claude in
  Chrome.

## Common Mistakes

1. Trusting this file over Notion or the repo.
2. Editing `src/`, `include/` or `assets/` (the 2019 record).
3. Believing a low headless fps: check the empty-page control first.
4. Committing without checking `git ls-files`: the 2019 `.gitignore` ignores
   `*.json`, and only four root files are allowed back.
5. Running wrangler without `NODE_OPTIONS=--dns-result-order=ipv4first`, or
   using `npx`.
6. Editing `dist/`, `build/` or `core/gen/` by hand: they are generated.
