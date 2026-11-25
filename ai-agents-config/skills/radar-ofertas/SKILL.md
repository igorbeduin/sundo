---
name: radar-ofertas
description: >-
  Checks every product the owner is monitoring in the Notion "Radar de Compras
  & Alertas de Preço" (Situacao = Monitorando, any context), reads the price
  alerts that arrived by e-mail from Pelando, Promobit and Buscapé, verifies
  hits live on the store pages, and answers item by item whether it is worth
  buying now, close to the target, or better to wait; also adds a new product
  to the radar (Notion row + alerts on the three sites), changes a target, or
  removes a product and its alerts. Reads the product list fresh every time, so
  products the owner adds or removes are picked up automatically. Use when the
  user runs /radar-ofertas or asks "como estão as promoções?", "como estão as
  ofertas?", "vale comprar algo?", "bateu a meta?", "chegou algum alerta?",
  "status dos alertas", "status das promoções", "o que está barato?", "posso
  comprar a TV / a lava e seca / o soundbar?", "adiciona X no radar",
  "cria alerta para X", "muda a meta de X", "tira X do radar", "remove os
  alertas de X".
---

# Radar de ofertas

## Overview

The owner keeps a list of things to buy with a target price. Each one is a row
in the Notion database **Radar de Compras & Alertas de Preço**, and each has
price alerts on Pelando, Promobit and (when the product has a catalog page)
Buscapé. This skill turns that into a buying decision on demand, and keeps the
radar and the alerts in step when products come and go.

It holds **no product list**. Products, targets, deadlines and buy plans live
in Notion and are read on every run. Never answer from memory or from an
earlier turn.

Talk to the owner in Brazilian Portuguese, short and direct. Clock times in
BRT.

Non-goals: buying, paying, adding to cart, or messaging stores. Researching
which product to buy in the first place (that is the job of the home skill,
for example `apartamento-502` with `home-interior-design`).

## Dependencies

- Notion MCP (`notion-fetch`, `notion-query-data-sources`, `notion-update-page`,
  `notion-create-pages`, `notion-update-data-source`).
- Gmail MCP (`search_threads`, `get_thread`).
- **Built-in browser first, `chrome-devtools` MCP as fallback:** always prefer
  the native built-in browser of the host tool where this skill is running
  (e.g., Antigravity's `browser` subagent, or another IDE/agent's embedded
  browser) for browsing and live price checks. Use `chrome-devtools` MCP
  (attached to the owner's logged-in Chrome) only as a fallback when the host
  has no built-in browser, or when a step strictly requires the owner's
  existing logged-in Chrome session (e.g., managing alerts on Pelando,
  Promobit, or Buscapé, or viewing login-gated pages). Never use the Claude in
  Chrome extension. If neither a built-in browser nor `chrome-devtools` MCP is
  available, say so and continue with Notion + Gmail + web fetch only, marking
  prices as not verified live.
- `references/radar-notion.md`: database IDs, columns, value semantics, buy
  plan pages. Read it at the start of every run.
- `references/platforms.md`: how to search, create, edit and delete alerts on
  each site, with their quirks. Read it before touching any alert.

## Workflow A: status check ("como estão as promoções?")

1. **Load the radar.** Query the Radar for `Situacao = 'Monitorando'` (all
   contexts). For each row keep: Modelo, Codigo, Marca, Categoria, Contexto,
   Meta Black Friday, Menor Preco Hoje, Piso Historico, Loja, links, Alertas
   Ativos, Ultima Checagem, Diferenciais.
2. **Load buy plans.** Fetch the **Compras** page and list its dossier pages.
   When a dossier covers a monitored row (same Categoria or model codes), read
   the plan at its top: priorities, "compre se ≤" triggers, deadline. A
   dossier trigger overrides the row's `Meta Black Friday`. Note any deadline.
3. **Collect alert hits and active coupons.**
   - **Alert hits:** Search Gmail since the oldest `Ultima Checagem` among the
     rows (at least the last 3 days) with
     `from:(alertas@promobit.com.br OR notificacoes@pelando.com.br OR alerta-de-preco@pravc.buscape.com.br)`.
     Open each thread and extract product, price, store, link, date. Skip
     Buscapé messages that only confirm an alert was created or changed. Then
     open Pelando › Meus alertas › "Promoções de alertas" in the browser (prefer
     the host's built-in browser; fall back to `chrome-devtools` MCP only if a
     built-in browser is unavailable or not logged in) and read the non-expired
     posts (see `references/platforms.md`).
   - **Active coupons (Gmail + sites):** Search Gmail (last 5 days) for store
     coupon newsletters and codes — including `news@insider.promobit.com.br`,
     store emails (Magalu, Amazon, Mercado Livre, KaBuM!, Fast Shop, LG,
     Samsung), and queries like
     `(cupom OR cupons OR "OFF" OR "código") newer_than:5d`. Also check on-page
     coupon boxes/banners on the store product pages and current store coupon
     roundups (see `references/platforms.md`).
4. **Match hits to rows.** A hit counts only if the exact model matches the
   row's `Codigo` (or the row's kit composition). Watch for look-alike codes
   from other markets or years and for different variants (voltage, color,
   size, kit vs. product alone).
5. **Refresh each row's price and check coupon eligibility.** For every
   monitored row, open its `Link Buscape` (lowest price now) and run one quick
   search on Amazon and Mercado Livre for the code. Keep the lowest trustworthy
   price: new condition, Brazilian model code, official store or the retailer
   itself (Amazon, Magalu, ML Full or official store, LG, Samsung, Fast Shop),
   Pix price when shown. For every candidate store coupon found in step 3,
   **check whether it actually applies to that exact listing** before
   subtracting it:
   - First-party vs. marketplace seller (most Magalu, KaBuM!, and Amazon
     coupons exclude third-party marketplace sellers, e.g., Fast Shop selling
     inside KaBuM!).
   - Minimum spend, category or curated-list restriction, Prime/app-only
     requirement, and remaining activation cap.
   - Never treat an untested or conditional coupon as a verified net price.
6. **Verify anything at or near the target live.** For each row whose best
   price (hit, refresh, or base price minus a potentially eligible coupon) is
   ≤ target × 1.10, open the store page and confirm: price now, Pix or coupon
   actually applied (including seller eligibility), freight to the owner's region,
   exact model code, voltage when it matters (appliances in the DF are 220 V),
   seller, stock. Do not add to cart.
7. **Decide per row.**
   - **COMPRAR AGORA**: verified total ≤ target (or the dossier trigger), right
     model, trusted seller, and any counted coupon confirmed eligible and
     applied live.
   - **PERTO**: verified total ≤ target × 1.10 (or base price would reach ≤
     target with a plausible coupon that could not be tested live — label it
     clearly as conditional, never `COMPRAR AGORA`).
   - **ESPERAR**: above that, or not verifiable.
   Rows in the same Categoria and Contexto are alternatives for one need (one
   TV, one washer, one soundbar): recommend at most one per need. A kit row
   (Modelo with "+") covers every need it contains; compare it with the sum of
   the separate rows. Weigh deadlines from step 2 and the next big sale date.
8. **Update Notion (allowed without asking).** For each row checked, set
   `Menor Preco Hoje`, `Status do Alerta` (`Bateu a Meta (COMPRAR!)`,
   `Perto da Meta (Ficar de Olho)` or `Acima da Meta`) and `Ultima Checagem`
   (`dd/mm/aaaa (fontes conferidas)`). Nothing else.
9. **Report.** Lead with the verdict ("nada bateu a meta" or "compre X agora").
   Then one table per need, **ordered according to the priority list** from the
   dossier or shopping list when one exists: item, best verified price, where,
   applicable coupon (or why a store coupon does not apply), target, gap,
   verdict. Then hits that were false alarms and why. Every link must be one
   opened in this run. End with what is waiting on the owner (a decision, a
   deadline). Never buy or ask to buy through the agent.

## Workflow B: add a product ("adiciona X no radar")

1. Identify the exact model and code. Read the Radar first; if the product is
   already there, update it instead of duplicating.
2. Propose a target from evidence: price today (live), Pelando history
   (`pelando.com.br/busca/<term>`), Buscapé history when available. Ask the
   owner to confirm the target with the question tool (options plus "Do
   nothing / Wait").
3. If a needed select option is missing (Categoria, Marca, Contexto), ask
   whether to create it, leave it empty, or stop.
4. Create the Radar row: `Situacao = Monitorando`, `Status do Alerta`
   computed, `Confianca do Preco = Confirmado (com link)` only when a price was
   opened live, Piso Historico + Evidencia do Piso when found, `Alertas Ativos`
   listing every alert created.
5. Create the alerts following `references/platforms.md`: Pelando and Promobit
   with two terms (the full model code and a short generic term), Buscapé on
   the product's catalog page when one exists. Verify each list after a
   reload.
6. If the product belongs to a home with its own skill (Contexto Apartamento →
   `apartamento-502`), also create or update the matching shopping-list row as
   that skill describes.

## Workflow C: change a target or remove a product

- **Change target:** confirm the new value, edit it on every platform listed
  in `Alertas Ativos`, then update `Meta Black Friday` and `Alertas Ativos`.
- **Remove:** confirm which rows. Delete their alerts on every platform
  (Pelando, Promobit, Buscapé), reload each list and check that only those
  alerts are gone and every other product's alerts are intact. Then set the
  row to `Situacao = Descartado`, `Alertas Ativos = Removidos em dd/mm/aaaa`,
  and the reason in `Ultima Checagem`. Never delete the Notion row.
- **Bought:** same as remove, plus mark the shopping-list row as bought when a
  home skill owns it.

## Guardrails

- Never buy, pay, add to cart, or message a seller.
- Only the three price fields of step A8 change without the owner asking.
- A price counts only if it was opened in this run. Label anything else
  ("do e-mail de 17/11, não reconferido").
- Distrust prices far below the history (scam or error), look-alike model
  codes, international listings and marketplace sellers without history; say
  so instead of recommending.
- Alert terms are deliberately broader than the targets; an alert e-mail is a
  lead, not a verdict.
- Before deleting alerts, map each delete button to its product; some sites
  do not name the item in the confirmation dialog.

## Common Mistakes

1. Hardcoding the current products or targets in the answer instead of
   reading the Radar.
2. Ignoring a dossier's buy plan and deadline and using only the row's target.
3. Treating an alert e-mail or a search snippet as a verified price.
4. Recommending two alternatives for the same need, or ignoring that a kit
   covers two needs.
5. Pelando: picking an autocomplete suggestion instead of the exact typed term,
   or keeping a category that hides the product (see platforms).
6. Concluding that alerts vanished from a partially loaded page; reload and
   count again.
7. Controlling the owner's Chrome via `chrome-devtools` MCP when the host tool
   has a built-in browser available (or using the Claude in Chrome extension,
   which is never allowed).
8. Ignoring store coupon emails/newsletters or on-page coupon boxes — or
   subtracting a store coupon without checking whether it applies to that exact
   listing (first-party vs. marketplace seller, curated list, minimum spend,
   Prime/app-only, or activation cap).

## Scope

- **In:** status of monitored price alerts, buy-now verdicts, keeping the Radar
  price fields current, adding/changing/removing products and their alerts.
- **Out:** choosing what to buy, home measurements and decoration (home
  skills), purchases and payments.
