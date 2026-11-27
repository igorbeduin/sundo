---
name: aniversario
description: >-
  Loads the working context of the owner's birthday party (Sunday 2026-12-27)
  and its invite site so the owner never has to write a context message: the
  Notion planning page and databases (tasks, guests, venue options, invite-site
  kanban), the cost split, the invite/RSVP Worker at aniversario.igorbeduin.com
  (repo, spec, Cloudflare resources, Google login, secrets in Bitwarden), the
  owner's standing rules, and which workflow to follow for each kind of
  request. Use whenever the user mentions "meu aniversário", "aniversário",
  "festa", "convidados", "lista de convidados", "quem vai", "local da festa",
  "Iracema", "Giovana", "bar", "open bar", "rateio", "quanto cada um paga",
  "convite", "site do convite", "RSVP", "confirmação de presença",
  "comprovante", "Pix", "QR code do convite", "aniversario.igorbeduin.com",
  "painel do convite", "fase do evento", or says "vamos trabalhar no
  aniversário", "como está o aniversário", "o que falta para a festa", or runs
  /aniversario.
---

# Aniversário

## Overview

The owner (Igor) is planning his birthday party for **Sunday 2026-12-27**.
Invites must go out by **2026-12-07**. Two things are being built at once:

1. **The plan** (venue, guests, cost split, tasks), kept in Notion.
2. **The invite site**: a Cloudflare Worker at
   `https://aniversario.igorbeduin.com` where guests sign in with Google,
   confirm presence (RSVP), pay their share by Pix and upload the receipt,
   which an AI model checks; the owner runs it from an admin panel.

This skill is a **router**, not a copy of the data. Facts below were recorded
on 2026-11-27 and can be stale: re-read Notion, `docs/SPEC.md` and the live
resources before stating anything as current. When this file and a live
source disagree, the live source wins; open a card for the stale line here.

Talk to the owner in **Brazilian Portuguese**, short and direct. Notion
content, kanban cards, commits and code comments in the invite repo are in
Portuguese too (identifiers in English).

## Where things live

| What | Where |
| --- | --- |
| Planning root (single source of truth for the plan) | Notion page "Meu aniversário — planejamento", `https://app.notion.com/p/41f2916085e181a48911d6b92d6bebad` |
| Planning tasks | Notion database "Planejamento do aniversário", `collection://41f29160-85e1-81a5-8261-000b65badfc4` |
| Invite-site tracker (the issue tracker of the site; the owner chose Notion, not GitHub issues) | Notion kanban "Site de convite e confirmação (QR code)", `collection://41f29160-85e1-81b6-9005-000bab78f238`. Card fields: `Status` (Ideias / A fazer / Fazendo / Em revisão / Feito), `Tipo`, `Prioridade`, `Prazo`, `Notas` |
| Guest list | Notion database "Convidados", `collection://42029160-85e1-819b-8b10-000b238cc679`. Unnamed plus-ones go in the guest's `Acompanhantes` field, never as their own rows |
| Venue options | Notion database "Opções de local", `collection://42029160-85e1-8163-9fe3-000b06c0b7ce` |
| Venue contact | WhatsApp chat "Giovana Lima - Iracema" (read-only, see Owner rules) |
| Invite-site code (local git, no remote yet) | `~/Coding/aniversario` |
| Wrapper folder | `~/Projects/aniversario/` (`repo` symlinks to the checkout) |
| Behavior spec (source of truth for what the site does) | `~/Coding/aniversario/docs/SPEC.md` |
| Agent rules and commands for the repo | `AGENTS.md` and `README.md` in the repo, once they exist |
| Production | Cloudflare Worker `aniversario`, `https://aniversario.igorbeduin.com`, with D1, R2, Queues, Cron and Email Sending (sender `convite@igorbeduin.com`) |
| Domain | `igorbeduin.com`, bought 2026-11-27 on Cloudflare Registrar; zone id `1cab3800a04b82cd2fc99b0969053c7f`, account id `370d5c101aea1e534bbffe2ef0c7850c` |
| Google login | Google Cloud project `aniversario-igor`, OAuth app "Aniversário do Igor" (published to production), web client `convite-web`, client id `785908084239-r9upsc952n9hr6bug0hlft3cie7qgokp.apps.googleusercontent.com` |
| Receipt-check model | `claude-sonnet-5-5` (Anthropic API, key below) |
| Secrets (Bitwarden items) | "aniversario - Anthropic API key (Worker convite)", "aniversario - Google OAuth client secret (Worker convite)", "aniversario - SESSION_SECRET (Worker convite)" |

Notes on the facts above, as of 2026-11-27:

- **Venue.** Iracema is `Candidato`: closed event on Sunday, entry price
  R$ 175 per person, minimum of 30 people; how long the reservation lasts is
  still unanswered. Eye Patch Panda is `Descartado`.
- **Cost split.** Every guest pays **R$ 75**, plus-ones included; the owner
  covers the rest.
- **Event phases.** `proposta` until 30 people commit, then `confirmado`.
  The switch is made by the owner in the site's admin panel (see SPEC.md,
  "Fases do evento").
- **Anthropic key.** Key name `convite-aniversario`, expires 2027-01-31,
  Claude Console org "Igor’s Individual Org". A redemption of the Max plan's
  monthly API credits was started but the balance still showed US$ 0: check
  the balance before relying on the receipt check.

## Workflow

### 1. Orient (always, before acting)

1. Read `~/Coding/aniversario/docs/SPEC.md` when the task touches the site,
   plus `AGENTS.md` and `README.md` in the repo if they exist (sessions opened
   in `~/Projects` do not auto-load them).
2. Check the checkout: `git -C ~/Coding/aniversario status -sb`. Report a
   dirty tree or an unexpected branch; never discard anything.

### 2. Snapshot (read-only; when the owner gave no specific task or asks for status)

Use the Notion MCP (`notion-fetch`, `notion-query-data-sources`) and
summarize in a few lines:

1. Invite kanban: every card whose `Status` is not `Feito`, ordered by
   `Prazo`. Flag cards past their deadline.
2. Guests: count the rows in "Convidados" plus their `Acompanhantes`, and how
   many confirmed; compare with the 30-person minimum.
3. Venue: the current state of the `Candidato` rows in "Opções de local" and
   any question still open with the venue.
4. Days left until 2026-12-07 (invites) and 2026-12-27 (party), computed
   from `date` in BRT, never guessed.
5. End by saying what is waiting on the owner.

### 3. Route the request

| The owner wants | Do this |
| --- | --- |
| Status ("como está?", "o que falta?") | Step 2 only, then list what the owner can unblock. |
| Add, remove or edit guests | Edit "Convidados" directly. Plus-ones without a name go in `Acompanhantes`. Read the list back after writing and give the new totals. |
| Venue questions, Iracema, Giovana | Read "Opções de local" first, then the WhatsApp chat "Giovana Lima - Iracema" for anything newer. Record new facts in the venue row at once. A question for the venue becomes a draft message (see Owner rules), never a sent one. |
| Cost split simulations ("quanto cada um paga", "e se vierem 25?") | Compute from the live numbers: guests × R$ 75 against venue price × people, and show what the owner covers. State the inputs used (count, prices, date read). Save the scenario to the planning page only if the owner asks. |
| Work on the site | Orient first. Pick or create the card in the invite kanban, move it to `Fazendo`, implement following SPEC.md and the repo's AGENTS.md, run the repo's checks with `; echo "exit=$?"`, then move the card to `Em revisão` with what changed and how it was verified in `Notas`. A behavior change that contradicts SPEC.md needs the owner's decision first, and SPEC.md is updated in the same change. |
| Deploy | Only after the owner's explicit OK in this chat. Run wrangler from the repo as `NODE_OPTIONS=--dns-result-order=ipv4first node_modules/.bin/wrangler deploy` (Node over IPv6 times out on this machine). No GitHub Actions. Verify the production URL afterwards. |
| Create Cloudflare resources (D1, R2, Queues, Email, DNS) | Only after the owner's explicit OK in this chat; same wrangler invocation; record the new ids in the repo and in the card. |
| Secrets (Worker secrets, rotating a key) | Use the `owner-terminal` skill: the owner's window runs `bw get password <item-id> \| NODE_OPTIONS=--dns-result-order=ipv4first node_modules/.bin/wrangler secret put NAME` from the repo. Never read, print or paste a secret value. |
| Switch the event phase (`proposta` → `confirmado`) | Only on the owner's explicit order in this chat; it is done in the admin panel. Confirm the count of committed guests first. |
| Draft a WhatsApp message (to guests, to Giovana) | Write the text in the chat for the owner to send. See the draft rules below. |

## Owner rules (from past chats)

- **Language and questions.** Reply in Brazilian Portuguese. Ask decisions
  only through the question tool, always with a "do nothing" option. Steps the
  owner must follow go in the final plain text, not just before the question
  tool (text there is often hidden).
- **WhatsApp is read-only.** Never send, reply or react unless the owner
  explicitly asks for that specific case. Otherwise draft the message in the
  chat. Drafts sent as the owner have no colons, no em dashes, no lists and no
  bold; plain casual sentences.
- **Browser.** Use the owner's Chrome through one persistent raw CDP
  connection (port from `DevToolsActivePort`), or the `chrome-devtools` MCP if
  available. Never the Claude in Chrome extension. Google sign-in does not
  work in the desktop app's built-in browser, so test the login flow in the
  owner's Chrome.
- **Explicit OK in chat** before any deploy, any new Cloudflare resource, any
  publishing, and any switch of the event phase.
- **Decisions go to Notion at once.** Every decision taken in chat is written
  into the relevant Notion card or row in the same turn.
- **Every later human action becomes a card** in the invite kanban (`Tipo`,
  `Prazo`, what to do and why in `Notas`), never only a line in chat.
- **Every anomaly becomes a card.** Wrong, outdated or inconsistent behavior
  in the site, the spec, Notion or this skill: open a card without asking and
  fix the cause.
- **Money in Notion.** Always write `R\$` in Notion text: two `R$` in one
  text turn into an inline equation.
- **Tooling.** Never `npx`; use `node_modules/.bin/<tool>`. Judge every check
  by its `exit=` line, never by empty output.
- **Times in BRT** (UTC−3) in chat.

## Common Mistakes

1. Trusting this file over Notion, SPEC.md or the live Worker. Prices, counts,
   venue status and the Anthropic balance change; re-read them.
2. Opening GitHub issues for the site. The tracker is the Notion kanban.
3. Adding a row per unnamed plus-one in "Convidados" instead of using
   `Acompanhantes`, which breaks the counts and the cost split.
4. Sending a WhatsApp message, or a draft with colons, dashes or a list.
5. Running wrangler without `NODE_OPTIONS=--dns-result-order=ipv4first`, then
   reading the IPv6 timeout as an auth or network failure.
6. Deploying, creating resources or switching the phase because it "looked
   ready", without the owner's OK in this chat.
7. Leaving a decision or a pending owner action only in the chat.
8. Writing `R$` unescaped in Notion.
