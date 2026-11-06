---
name: apartamento-502
description: >-
  Answers questions about the user's apartment (Apto 502, Bloco D, Condomínio
  Sargento Wolf, QI 25, Guará II, Brasília/DF) by reading the live Notion page
  "Apartamento", which is the single source of truth, and flags any information
  that is not recorded there so the user can go get it. Also records new facts
  or documents back into Notion. Use when the user asks about the apartment's
  address, registry deed, property tax, financing, insurance, condo, utilities,
  documents or tasks, including Portuguese trigger phrases such as
  "meu apartamento", "apto 502", "Sargento Wolf", "endereço/CEP para entrega",
  "matrícula", "escritura", "IPTU", "TLP", "ITBI", "inscrição do imóvel",
  "financiamento Caixa", "contrato", "parcela", "amortização",
  "seguro residencial", "condomínio", "Neoenergia", "CAESB",
  "documentos ou tarefas do apartamento", or asks to add/update apartment
  information.
---

# Apartamento 502 (Notion lookup)

## Overview

Fetches apartment facts from the user's Notion workspace and answers with **only what Notion says**. The skill itself contains **no apartment facts**, only a map of where each kind of information lives (`references/notion-map.md`). Anything the agent "remembers" from earlier chats, memory files, or this skill must be re-read from Notion before it is stated.

Non-goals: browsing the web for apartment data, paying bills, filing government requests, or editing iCloud files. Those can follow from an answer, but only after the user asks.

## Dependencies

- Notion MCP (`notion-fetch`, `notion-query-data-sources`, `notion-search`; `notion-update-page` / `notion-create-pages` only for write-back).
- Optional for write-back of files: the `icloud:` rclone remote (see the user's iCloud memory) and Gmail MCP for source links.

## Quick Start

- "Qual o CEP do apartamento?" → Ficha › Endereço para entregas.
- "Quanto é a parcela da Caixa e quando vence?" → Ficha › Financiamento.
- "O ITBI está quitado? Me mostra o termo." → Documentos (Categoria ITBI) + ITBI table.
- "O que ainda falta fazer no apartamento?" → Tarefas board (Status ≠ Concluído).

## Workflow

1. **Classify the question** and pick the Notion location from `references/notion-map.md` (Ficha table, Painel, a database, or the amortization plan page).
2. **Read it live.** `notion-fetch` the Apartamento page for Ficha/Painel content; use `notion-query-data-sources` (SQL or rows mode) for databases. Never answer from memory or from this skill's text alone.
3. **Answer only with what was read.**
   - Quote values exactly as written in Notion (numbers, dates, codes).
   - Say where it came from in one short phrase (e.g. "Ficha › Financiamento", "Documentos › Termo de Quitação do ITBI") and include the Notion link or the file/iCloud path when a document is involved.
   - When a document row has an attached file or a `Link` (e-mail/portal), mention it.
4. **If the information is missing or partial, say so explicitly.** Use a clear line such as "Isso não está registrado no Notion." Then:
   - list exactly what is missing (e.g. "código de cliente da CAESB");
   - suggest where the user can find it (bill, app, e-mail, contract), labeled as a suggestion, not as fact;
   - offer to record it once the user provides it.
   Do **not** fill gaps with estimates, web results, or recalled values. Rows with `Situação` = "Falta" or "Pendente de terceiros" and cells marked "ainda não registrado" count as missing.
5. **If sources inside Notion disagree** (e.g. Ficha vs a document row), show both values with their locations and ask which is right before relying on either.
6. **Write-back (only when the user provides new info or asks to update):**
   - Facts that describe the apartment → edit the matching row of the Ficha tables (smallest `update_content` edit; fetch first).
   - Documents, receipts, evidence → new row in **Documentos do Apartamento** (Situação, Categoria, Tipo, Data, iCloud path, Link, Notas; attach the file if ≤ 5 MB), and file the original in iCloud `Documents/Apartamento 502/<01–07 folder>` after confirming the write.
   - Action items → card in **Tarefas do Apartamento**.
   - Status changes → update the related task and the Painel "Situação"/timeline line.
   - After writing, re-read the changed spot and confirm what was saved.
7. **Reply in Brazilian Portuguese**, short and direct. If the user asks for a message to send to someone (seller, condo, bank), follow the user's drafting preferences (no colons in the message body).

## Output contract

- Answer first, then the source line, then (if any) the "não está no Notion" notice with what to fetch.
- Never present a value that was not read from Notion in the current turn.

## Common Mistakes

1. Answering from conversation memory or a memory file without re-fetching Notion.
2. Treating a "Falta" row or "ainda não registrado" cell as an answer.
3. Filling a gap with a web lookup (e.g. guessing the CAESB code) instead of asking the user.
4. Editing the page with a broad `replace_content` and wiping databases or subpages; use targeted `update_content` / `insert_content`.
5. Forgetting to mirror a new document in both Notion (row + attachment) and iCloud.
6. Reporting a stale situation; the Painel date line must reflect the latest change.

## Scope

- **In:** read and answer from the Apartamento page and its databases; record new facts, documents, and tasks there.
- **Out:** other properties or the user's general finances (other Notion areas), unless the user explicitly links them to the apartment.
