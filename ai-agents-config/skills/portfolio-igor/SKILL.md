---
name: portfolio-igor
description: >-
  Loads the working context of the owner's own developer portfolio site
  (igorbeduin.com, Cloudflare, in production from day one) so the owner never
  has to write a context message: the private Notion project page that is the
  single source of truth (issues kanban, references, decisions, profile facts
  with sources), the repo and deploy flow, the Lighthouse 100/100/100/100 and
  SEO bar, the Gabi project that motivated it, the owner's standing rules, and
  which workflow to follow for each kind of request. Use whenever the user
  mentions "meu portfólio", "portfolio", "meu site", "site pessoal",
  "igorbeduin.com", "página sobre mim", "case study", "referências de
  portfólio", "Lighthouse do meu site", "SEO do meu site", "me apresentar para
  a Gabi", "currículo no site", "projetos de portfólio", "projetos do
  portfólio", "todos os projetos de portfólio", "ondas do portfólio",
  "primeira onda", "segunda onda", "terceira onda", or says "vamos trabalhar
  no portfólio", "como está o portfólio", "o que falta no portfólio", or runs
  /portfolio-igor.
---

# Portfolio (igorbeduin.com)

## Overview

The owner (Igor) is a software developer whose whole career was at CLT
companies with closed systems, so he has no public work to show. This project
builds his personal portfolio at `igorbeduin.com` to (1) prove he is good,
(2) position him for custom-made, creative websites like gabi.archive, and
(3) present himself for a project Gabi invited him to (Nov 2026).

Hard requirements: a fully static site (Astro, no adapter, no backend; propose any backend to the owner first, ADR 001), Lighthouse 100 in Performance, Accessibility, Best
Practices and SEO on mobile and desktop, plus strong SEO, while still looking
impressive. It runs on the owner's Cloudflare account and goes to production
from the start; work is organized as it goes.

This skill is a **router**, not a copy of the data. Facts below were recorded
on 2026-11-27 and can be stale: re-read Notion and the repo before stating
anything as current. When this file and a live source disagree, the live
source wins; open a card about the stale line.

Talk to the owner in **Brazilian Portuguese**. Notion content, cards, commits
and code comments are in Portuguese (identifiers in English). Site copy
languages are a product decision recorded in Notion.

## Where things live

| What | Where |
| --- | --- |
| Project root, single source of truth (private) | Notion page "Portfólio dev — igorbeduin.com", `https://app.notion.com/p/4252916085e1819e8075c204a63eb5ea` |
| Issue tracker (the owner chose Notion for EVERYTHING, not GitHub issues) | Notion database "Issues do portfólio", `collection://42529160-85e1-81da-bba0-000be9b5901a`. Fields: `Status` (Ideias / Triagem / A fazer / Fazendo / Em revisão / Aguardando Igor / Feito), `Tipo`, `Prioridade` (P0–P3), `Quem` (Agente / Igor), `Prazo`, `Link`, `Notas`, auto `ID` (PORT-N) |
| Master index of portfolio projects & waves (real, technical, and 9 concept sites) | Notion database "Projetos do portfólio", `collection://42b29160-85e1-8118-9918-000b1c9f2e9c` (`https://app.notion.com/p/42b2916085e1817bb6e6e4af067fdc29`). Fields: `Projeto`, `Categoria` (`Real` / `Conceito` / `Projeto técnico`), `Onda` (`Carro-chefe` / `Onda 1` / `Onda 2` / `Onda 3`), `Status`, `Nicho`, `Skill`, `Prefixo`, `Repositório`, `Trama`, `Notion`, `Banco` (`collection://...`), `Notas` |
| References (dev portfolios and technical sources, every link verified) | Notion database "Referências", `collection://42529160-85e1-819e-9f66-000bec87f7de`. Fields: `URL`, `Estilo`, `O que pegar`, `Risco de performance`, `Voto do Igor`, `Notas` |
| Code checkout | `~/Coding/portfolio` (repo `igorbeduin/portfolio`, public by owner decision). Rules in its `AGENTS.md`, design in `DESIGN.md`, ADRs in `docs/architecture/` |
| Wrapper folder | `~/Projects/portfolio/` (`repo` symlinks to the checkout; `assets-src/` holds raw captures, e.g. gabi.archive screenshots) |
| Domain | `igorbeduin.com` on Cloudflare Registrar (bought 2026-11-27); zone id `1cab3800a04b82cd2fc99b0969053c7f`, account id `370d5c101aea1e534bbffe2ef0c7850c`. Subdomain `aniversario.` is taken by another project |
| Format being replicated | gabi.archive (load the `gabi-archive` skill to read its AGENTS.md, docs and playbooks) |
| Design canvas (all prototypes, references, moodboard) | Private Artifact "Referências de design — portfólio igorbeduin.com", `https://claude.ai/artifact/2ak3Liy2Zb3knB5rA3uSok`. Local sources in `~/Projects/portfolio/assets-src/canvas/project/` (`*.dc.html` + `canvas.json`). Always read the live `project/canvas.json` before republishing it |
| Briefs for each design round | `~/Projects/portfolio/assets-src/canvas/` (`P-BRIEF.md`, `R3-BRIEF.md` … `R5-BRIEF.md`, `BUILD-BRIEF.md`) |
| Research behind the design (videos, galleries, copy, scorecard) | `~/Projects/portfolio/assets-src/research/` (`videos-*.md`, `galerias.md`, `COPY-v2.md`, `PLACAR.md`); raw video transcripts in `~/portfolio-videos-ref/` |
| Scorecard history (0–100 per prototype per round) | Notion database "Placar dos protótipos", `collection://42629160-85e1-81af-b0f2-000bc81925b8`; the scale lives in the `dev-portfolio-critic` skill (`references/scorecard.md`) |
| Real gabi.archive media used on the site (screenshots, animated WebP loops, posters) | `~/Projects/portfolio/assets-src/gabi-archive/`. Showing it publicly needs Gabi's OK (card "Aguardando Igor") |

## Workflow

### 1. Orient (always, before acting)

1. Fetch the Notion project page and read sections "Status", "Arquitetura e
   formato" and "Regras do dono".
2. If the repo exists, read its `AGENTS.md` and check
   `git -C ~/Coding/portfolio status -sb`. Report a dirty tree or unexpected
   branch; never discard anything.

### 2. Snapshot (read-only; when no specific task is given or status is asked)

1. Query "Issues do portfólio": every card not `Feito`, grouped by `Status`,
   ordered by `Prioridade` then `Prazo`. Flag cards past their deadline.
2. List cards with `Quem = Igor` or `Status = Aguardando Igor`.
3. If production is live, give the last recorded Lighthouse scores from the
   Notion page and when they were measured.
4. End by saying what is waiting on the owner.

### 3. Route the request

| The owner wants | Do this |
| --- | --- |
| Status | Step 2 only, then list what the owner can unblock. |
| Batch action or query across portfolio projects / by wave ("todos os projetos de portfólio", "primeira onda") | Query the Notion database "Projetos do portfólio" (`collection://42b29160-85e1-8118-9918-000b1c9f2e9c`), filtering by `Onda` (`Carro-chefe`, `Onda 1`, `Onda 2`, `Onda 3`) and/or `Categoria` (`Real`, `Conceito`, `Projeto técnico`), then inspect or act across the returned `Repositório`, `Banco` (`collection://...`) and `Skill` entries. |
| Work on the site | Orient. Pick or create the card, move it to `Fazendo`, work in a worktree `~/Coding/portfolio-<ID>` (PORT-N id), follow the repo's AGENTS.md, run its checks with `; echo "exit=$?"`, then move the card to `Em revisão` (or `Feito` once deployed and verified) with what changed and how it was verified in `Notas`. |
| Content about Igor (bio, career, case studies) | Only facts with a source (see "Perfil do Igor" on the Notion page). Never invent employers, dates, metrics or clients. Anonymize closed-source work and get the owner's OK on every case-study text before it ships. |
| References / inspiration | Add rows to "Referências" only after loading the URL yourself. Ask the owner to vote in `Voto do Igor`. |
| Decision (visual direction, stack, languages, sections) | Show options visually first (an Artifact with screenshots or prototypes), then ask with the question tool. Write the answer into the card and the Notion page in the same turn. |
| New design iteration ("melhorar o protótipo", "nova rodada") | Write a round brief next to the previous ones, have designer subagents build `.dc.html` boards (exact skeleton, no AI images, real media only), test them with Playwright at 1440/1366/390/320, publish to the canvas, then ask the session running `dev-portfolio-critic` (or run it) for a scored round with `--previous`. Record the score row in "Placar dos protótipos" and the owner's decisions on the Notion page. |
| Deploy to production | Only after the owner's explicit OK in this chat. Run wrangler from the repo as `NODE_OPTIONS=--dns-result-order=ipv4first node_modules/.bin/wrangler deploy`. Then measure Lighthouse on the live URL (mobile and desktop) and record the scores and date on the Notion page. |
| DNS, custom domain, new Cloudflare resources | Only after the owner's explicit OK in this chat; record ids in the repo and the card. |
| Secrets or tokens | Use the `owner-terminal` skill. Never read, print or paste a secret value. |
| Gabi's project context | Read the Notion section "Contexto do projeto com a Gabi"; WhatsApp is read-only. |

## Owner rules (from past chats)

- **Everything lives in Notion**: issues, proposals, references, decisions,
  status. Never leave a decision or a pending owner action only in chat;
  every later human action becomes a card with `Quem = Igor`.
- **Every anomaly becomes a card.** Wrong, outdated or inconsistent behavior
  in the site, Notion or this skill: open a card without asking, fix the cause.
- **Lighthouse 100 x4 is a hard gate.** A change that drops any category below
  100 is not done. Measure, do not assume.
- **No invented content** on the site (see `web-ui-house`). Use
  `frontend-design` and `web-ui-house` (expressive mode) for UI work.
- **Questions** only through the question tool, always with a "do nothing"
  option; steps the owner must follow go in the final plain text.
- **Browser**: built-in browser or `chrome-devtools` MCP; never the Claude in
  Chrome extension. Lighthouse can run through `chrome-devtools`
  (`lighthouse_audit`) or PageSpeed Insights web UI.
- **Tooling**: never `npx`; use `node_modules/.bin/<tool>`. Judge checks by
  their `exit=` line. Write `R\$` in Notion text.
- **Times in BRT** (UTC−3) in chat.
- **No AI-generated images** unless the owner explicitly asks and approves.
  Images come from design tools or free-license sources with source and
  license; Pinterest decoration images are for colours only.
- **Honest numbers.** Show measured Lighthouse results with date, device and
  method, including scores below 100; never compare two measurements taken in
  different conditions as if they were one before/after.
- **Gabi's work** (screenshots, loops, Figma, quotes from private chats) only
  goes public with her OK.

## Common Mistakes

1. Trusting this file over the Notion page or the repo.
2. Opening GitHub issues instead of Notion cards.
3. Shipping a claim about Igor's career that has no source, or a case study
   the owner did not approve.
4. Adding heavy WebGL or third-party scripts that cost the Lighthouse 100.
5. Running wrangler without `NODE_OPTIONS=--dns-result-order=ipv4first`.
6. Deploying because it "looked ready", without the owner's OK in this chat.
