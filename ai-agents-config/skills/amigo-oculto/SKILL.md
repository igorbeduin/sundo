---
name: amigo-oculto
description: >-
  Loads the owner's family secret-friend exchange ("Amigo oculto Raposada",
  sorteio on Drawnames, WhatsApp group, reveal on 25/12) from the live Notion
  pages, so the owner never has to write a context message, then answers
  questions and records new things there. Covers who the owner drew, what is
  still pending (confirmation, wish list, buying, wrapping), the drawn
  person's wish list with links, prices and availability, the owner's own
  shareable wish list, the tips other members posted, and the daily check
  task. Use whenever the user mentions "amigo oculto", "amigo secreto",
  "Raposada", "Drawnames", "sorteio", "quem eu tirei", "quem eu sorteei",
  "o que dar de presente", "presente do amigo oculto", "lista de desejos",
  "minha lista de desejos", "dicas do meu amigo oculto", "o que ela pediu",
  "o que ele pediu", "o tênis baixou?", "vale comprar agora?", "o que falta
  no amigo oculto", "já comprei o presente", "revelação", "dia 25", or says
  "como está o amigo oculto", "vamos ver o amigo oculto", or runs
  /amigo-oculto.
---

# Amigo oculto

## Overview

Everything about the owner's secret-friend exchange lives in Notion. The
WhatsApp group is where members post confirmations and tips; Drawnames holds
the draw itself. Notion is the single source of truth for what was decided
and found.

This skill is a **router**, not a copy of the data. It holds no facts about
the exchange (not even who was drawn), only where each kind of information
lives (`references/sources.md`), how to load it, and the owner's rules.
Anything recalled from memory, earlier chats or this skill must be re-read
from Notion before it is stated.

Talk to the owner in Brazilian Portuguese, short and direct. Notion content
is written in Portuguese too.

## Where things live

| What | Where |
| --- | --- |
| Summary, who the owner drew, the drawn person's sizes, pending checklist, tips posted by every member, timeline | Notion private page "Amigo oculto Raposada <year> (privado)" |
| The drawn person's wish list (item, link, current and list price, store, size/color, priority, availability, source, dates, price history in Notas) | Database inside the private page ("Lista de desejos da <name>") |
| The owner's own wish list, meant to be shared with whoever drew him | Notion page "Lista de desejos do Igor — Amigo oculto <year>" with a plain Notion table "Ideias de presente" (Presente, Categoria, Preço, Link). Published to the web; separate top-level page with no link back to the private one |
| Confirmations, tips, organizer messages | WhatsApp group "Amigo oculto Raposada <year>" (read through the owner's Chrome) |
| The draw, members, wish lists on the site | Drawnames, through the group page link written in the private page |
| Daily update of the drawn person's wish list | Local scheduled task (see `references/sources.md`), 09:04 every day until 25/12 |

Exact IDs and data-source URLs: `references/sources.md`.

## Workflow

### 1. Load the context (always, at invocation, before answering)

Mandatory even when the invocation already carries a request. Read live, in
parallel where possible:

1. `notion-fetch` the private page (summary, "Quem eu tirei", "Pendências",
   "Dicas já postadas no grupo", "Histórico").
2. Query the drawn person's wish-list database (all rows, with Preço atual,
   Preço cheio, Disponibilidade, Prioridade, Última verificação, Notas).
3. Fetch the owner's public wish-list page only when the question is about
   his own wish list.
4. `list_scheduled_tasks` and, if the owner asks about the daily check,
   `list_task_runs` for the task to report its last run.
5. Do **not** open WhatsApp or Drawnames during loading. Only open them when
   the request needs fresh data (step 3 table).

### 2. Snapshot (no specific question, or "como está o amigo oculto?")

Short blocks:

- **Quem eu tirei** and the sizes recorded.
- **Pendências** still open, in checklist order.
- **Lista de desejos dela/dele**: each item with current price, list price,
  availability and the date of the last check; flag the preferred item.
- **Minha lista de desejos**: whether it was already sent to the group (from
  the checklist).
- **Dias até a revelação** (count from today to 25/12).
- End with what waits on the owner (buy, send the link, wrap).

If the owner asked something specific, answer it directly after loading.

### 3. Route the request

| The owner wants | Do this |
| --- | --- |
| Who he drew, sizes, a pending item | Answer from the private page read in step 1; quote it exactly. |
| "O que ela/ele pediu?", ideas, "vale comprar?" | Answer from the wish-list database. Prices are as of `Última verificação`; say that date. If older than today and the owner wants to decide now, re-check the link (product page via WebFetch or a background tab of the owner's Chrome through chrome-devtools), update the row and append the change to Notas. |
| New tips in the group | Read the WhatsApp group (rules below), keep messages from the drawn person since the last check, add new rows (match by Link, or by name when there is no link), check each link's price and stock, update `Última verificação`. Also add a line for other members' tips to "Dicas já postadas no grupo" only if the owner asks. |
| Add an idea for the drawn person | New row in the wish-list database (Fonte = WhatsApp or Drawnames as applicable; Prioridade `Ideia geral` unless the person said otherwise). Verify the link before saving. |
| "Já comprei" | Ask which item and the price paid if not given; mark the checklist item done, write the purchase in the row's Notas (date, store, price) and a line in "Histórico". |
| Change his own wish list | Edit the plain table on the public page (`update_content` on the table rows; keep it a simple table, not a database, so visitors do not click into row pages). It is published to the web, so edits go live at once. Verify every link opens and shows the stated price. Never add anything about the drawn person or the private page there. |
| Send something in the group (confirmation, his wish-list link) | Only when the owner explicitly asks to write it. Paste the exact text in the group composer, verify it, press Enter, then confirm it shows as sent and mark the checklist. Otherwise give a draft. |
| Drawnames (draw, wish list on the site, anonymous question) | Use the group page link in the private page. If the site asks for a sign-in code, find it in Gmail (sender `drawnames@drawnames.com.br`) and show it to the owner; the owner types it. |
| The daily check (status, change time, stop) | `list_scheduled_tasks` / `list_task_runs` / `update_scheduled_task`. Changes to the task need the owner's confirmation. |
| A new year's exchange | Create a new private page and wish-list database for that year with the same structure, plus a new public wish-list page; update `references/sources.md` through a Sundo PR. |

After any write, say what was saved with the Notion link.

## Owner rules (from past chats)

- **Secrecy.** Who the owner drew stays only in the private page and its
  database. Never put the name, sizes or anything private in the public
  wish-list page, in a group message, or in anything shared. The public page
  must not link to the private one.
- **WhatsApp is read-only** unless the owner explicitly asks to write in that
  chat for this task. Read through the chrome-devtools MCP attached to the
  owner's Chrome (the app's built-in browser is blocked by WhatsApp; never
  the Claude in Chrome extension). Open chats by clicking the row in the chat
  list (synthetic JS clicks do not open chats); do not type in the search
  box. Keep one connection; do not open many.
- **Drafts the owner sends himself:** no colons, casual, no lists or bold
  (rule `drafts-no-colons`). Copying the group's own confirmation list format
  is the exception.
- **Verification codes** for Drawnames are typed by the owner, never by the
  agent. Showing him the code read from Gmail is fine.
- **Notion money:** always write `R\$` (escaped). Two plain `$` in one text
  become an inline equation.
- **Links must be verified** (opened, product and price confirmed) before
  they are written to Notion or shown to the owner.
- **Never buy anything.** Point out good moments to buy; the owner decides.
- **Decisions go through the question tool** with a "do nothing" option.
- Times in BRT (UTC-3).

## Common Mistakes

1. Answering who was drawn or a price from memory or this file instead of
   re-reading Notion.
2. Stating a price without its check date, or calling an old promo price
   current.
3. Leaking the drawn person's identity into the public wish list or a group
   message.
4. Sending a WhatsApp message the owner did not explicitly ask to send.
5. Using the built-in browser for WhatsApp (blocked) or entering a Drawnames
   code for the owner.
6. Writing unescaped `R$` twice in one Notion text.
7. Adding a link to Notion without opening it first.

## Scope

- **In:** the family secret-friend exchange of the current year: the draw,
  pending items, the drawn person's wish list, the owner's own wish list, the
  group's tips, and the daily check.
- **Out:** buying the gift, other gift occasions (birthdays live in their own
  Notion planning), and general price alerts (skill `radar-ofertas`) unless
  the owner links them to the exchange.
