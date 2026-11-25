---
name: apartamento-502
description: >-
  Loads the whole working context of the owner's apartment (Apto 502, Bloco D,
  Condomínio Sargento Wolf, QI 25, Guará II, Brasília/DF) from the live Notion
  pages, so the owner never has to write a context message, then answers
  questions and records new things there. Covers the documental side (Ficha,
  matrícula, IPTU/TLP, ITBI, financiamento Caixa, condomínio, contas, seguros,
  documents and tasks), the projects (floor plan and measurements, decoração,
  paint colours, 3D visualization in FreeCAD/Blender with renders on Colab, and
  the two tracking pages "Apê 502 em 3D" and "Decisões do Apê 502") and the shopping lists
  (Radar de Compras, price alerts, lava e seca). Use whenever the user mentions
  the apartment, "meu apartamento", "apê", "apto 502", "Sargento Wolf",
  "endereço/CEP para entrega", "matrícula", "escritura", "IPTU", "ITBI",
  "financiamento", "parcela", "amortização", "condomínio", "seguro",
  "boleto", "comprovante", "contrato", "o que diz a escritura",
  "planta", "medidas do cômodo", "cabe na sala?", "decoração", "ideia de
  decoração", "tinta", "cor da parede", "móvel", "render", "renders", "Blender", "Colab",
  "página de decisões", "Decisões do Apê 502", "Apê 502 em 3D", "atualiza o
  artifact", "simulação na sala", "testa no 3D", "galeria em tela cheia",
  "lista de compras do apê", "o que falta comprar", "radar de compras",
  "alerta de preço", "lava e seca", "como estão as ofertas", or says
  "vamos trabalhar no apartamento", "como está o apê", "o que falta no
  apartamento", "adiciona ... no apartamento", or runs /apartamento-502.
---

# Apartamento 502

## Overview

Everything about the apartment lives in Notion, under the page **Apartamento**
(and the shared **Compras** page). Notion is the single source of truth; the
local folders only hold the floor plan model, the 3D scene and photos.

This skill is a **router**, not a copy of the data. It holds no apartment
facts, only where each kind of information lives
(`references/notion-map.md`), how to load it, and the owner's rules. Anything
recalled from earlier chats, memory files or this skill must be re-read from
Notion before it is stated.

Talk to the owner in Brazilian Portuguese, short and direct. Notion content is
written in Portuguese too.

## Where things live

| What | Where |
| --- | --- |
| Root page: Ficha (address, registry, taxes, financing, bills, contacts) + Painel (dated situation, timeline) | Notion › Apartamento |
| To-dos | Notion › Tarefas do Apartamento (kanban) |
| Documents, receipts, evidence | Notion › Documentos do Apartamento; originals in iCloud Drive `Documents/Apartamento 502/` |
| Amortization plan | Notion › Apartamento › Plano de amortização |
| Floor plan, room measurements, doors/windows, open survey items | Notion › Apartamento › Planta do apartamento |
| Decoration ideas, paints, furniture to test | Notion › Planta do apartamento › Decoração (one row per idea) |
| Shopping list (everything to buy) | Notion › Apartamento › Lista de compras do apartamento |
| Price alerts (items with a target price) | Notion › Compras › Radar de Compras & Alertas de Preço (filter `Contexto` = Apartamento) and the dossier pages under Compras (e.g. Radar Black Friday — Máquinas de Lavar, which holds the lava e seca buy plan at the top) |
| Editable floor plan model | `~/Courses/planta-apartamento/ape_502.FCStd` (repo `igorbeduin/planta-ape-502`, `README.md` has wall codes P1…P39 and the area table) |
| 3D scene and renders | `~/Courses/planta-apartamento/blender/ape_502.blend`, previews in `blender/previews/`; driven through the `blender` MCP |
| Photos of the rooms (before/after painting) | `~/Courses/planta-apartamento/fotos/` (README maps original names) |
| Design decisions (owner answers in `Escolha` / `Nota do dono`) | Notion › Planta do apartamento › Decisões do Apê 502 (database); an Artifact with the same name is only a viewer |
| 3D notebook (calibration, finishes, rounds, decision log, what is left) | Notion › Planta do apartamento › Apê 502 em 3D (page); an Artifact with the same name is only a viewer |
| Sources and URLs of every page | `~/Courses/planta-apartamento/blender/artifacts/` (`README.md` lists them) |
| How renders, studies and the pages are run | `references/visualization-workflow.md` |

Exact IDs and data-source URLs: `references/notion-map.md`.

## Workflow

### 1. Load the context (always, at invocation, before answering)

This step is mandatory even when the invocation already carries a request
(e.g. `/apartamento-502 adicione ...`): the owner invokes the skill to have
the whole context loaded, and a write often depends on it (room measurements,
existing items, open tasks). Do not shortcut to the one database the request
names.

Read live, in parallel where possible:

1. `notion-fetch` the **Apartamento** page (Ficha + Painel + "Onde está cada
   coisa"). Note the Painel date.
2. `notion-fetch` the **Planta do apartamento** page (areas, measurements per
   room, doors/windows, "Pendências da planta").
3. Query the databases (SQL mode; if the SQL quota is hit, use `rows` mode with
   filters):
   - Tarefas: `Status` != 'Concluído', ordered by `date:Prazo:start`.
   - Documentos: `Situação` IN ('Falta', 'Pendente de terceiros').
   - Decoração: all rows with `Status` != 'Descartado' (Ideia, Testando,
     Aprovado), with Ambiente, Tipo, Medidas, Preço, `Cabe?`.
   - Decisões do Apê 502: rows with `Situação` = 'Aberta' (and any that
     already have an `Escolha` or `Nota do dono`).
   - Lista de compras: `Status` IN ('Quero comprar', 'Pesquisando'), with
     Cômodo, Prioridade, Preço estimado, Medidas.
   - Radar de Compras: `Contexto` = 'Apartamento' AND `Situacao` = 'Monitorando',
     with Meta, Menor Preco Hoje, Status do Alerta, Ultima Checagem.
4. If the question is about the lava e seca or a specific purchase dossier,
   also fetch that dossier page under **Compras** (the buy plan and triggers
   are at its top).
5. Do **not** open FreeCAD or Blender during loading. Only touch the local
   model when the request needs it.

### 2. Snapshot (when the owner gave no specific question, or asks "como está o apê?")

Summarize in a few short blocks, dates as written in Notion:

- **Situação** (Painel line and its date).
- **Tarefas abertas** (title, status, prazo).
- **Documentos faltando** (if any).
- **Projetos**: open items of "Pendências da planta"; decoração in
  Testando/Aprovado per room.
- **Compras**: what is still to buy (Lista de compras, by room and priority);
  items being monitored in the Radar, current price against the target, any
  "Bateu a Meta"; the lava e seca deadline if still open.
- End with **what is waiting on the owner** (decisions, measurements, buying).

If the owner already asked something specific, answer it directly after
loading; do not dump the snapshot.

### 3. Route the request

| The owner wants | Do this |
| --- | --- |
| A fact (CEP, matrícula, parcela, boleto, contato) | Answer from the Ficha/Painel/database read in step 1. Quote values exactly; add the source in one short phrase ("Ficha › Financiamento"). |
| What a document says (a clause of the escritura, contract terms, a receipt's value, a boleto's barcode or due date) | Find the row in Documentos (or the ITBI table), then open the file itself: the Notion attachment (`notion-get-file-download-urls` / `notion-download-attachment`) or, if not attached, the original at the row's `iCloud` path under the read-only mount `~/iCloudDrive/Documents/Apartamento 502/`. Read the PDF and quote the exact passage, with the document name and page. The document counts as a source because Notion points to it. If the row says `Falta`, say the document is not on file. |
| A boleto or bill that is not in Notion yet (this month's condomínio, a new charge) | Search Gmail (condomínio boletos come from BRCondomínio / the administradora; see Ficha › Contas for senders). Answer with what the e-mail or its PDF says, label it "do e-mail de <data>, ainda não registrado no Notion", and offer to record it (Ficha line, Documentos row or Tarefa). Bills that never arrive by e-mail (Neoenergia, per the Ficha) cannot be found this way; say so. Never pay anything. |
| Design reasoning: layout, colour, paint, lighting, style, furniture sizing, "fica bonito?", "combina?" | Also load `home-interior-design` for the method, rules and sources; this skill supplies the measurements, existing Decoração rows and every write. Its proposals arrive as "Design proposal" blocks: record them with the mapping in `references/notion-map.md` (section "Design proposal → Decoração"). |
| "Cabe?" / furniture or layout question | Use the room's measurements from Planta. State width × depth and what is on each wall (windows, doors). If the Decoração row exists, update `Medidas` and `Cabe?`. For a measurement that is not recorded, ask the owner to measure with a sketch marking each span by letter (see Owner rules). |
| Add a decoration idea, paint, furniture | New row in Decoração (Ideia, Ambiente, Tipo, Status `Ideia`, Medidas, Preço, Link, Notas; attach images ≤ 5 MB). Check the room's measurements and set `Cabe?` only when verified. |
| Add something to buy | New row in **Lista de compras do apartamento** (Item, Status `Quero comprar`, Cômodo, Prioridade if given, Preço estimado, Loja, Link, Notas). Check the room in Planta when size matters and fill `Medidas`. Never put a plain to-buy item in the Radar. |
| Track a price / set a target | Only on the owner's request: follow the `radar-ofertas` skill (Workflow B) for the Radar row and the alerts on Pelando, Promobit and Buscapé, with `Contexto` = Apartamento. Then set the Lista row to `Pesquisando` and mention the Radar row in its Notas. If it needs research, create or update a dossier page under Compras. |
| Mark something as bought | Lista row: Status `Comprado`, Preço pago, Comprado em, Loja; if it was in the Radar, remove its alerts and set it to `Descartado` as the `radar-ofertas` skill describes (Workflow C). |
| "Como estão as ofertas?", "vale comprar?" (any monitored item, lava e seca included) | Load and follow the `radar-ofertas` skill (Workflow A). It reads every monitored Radar row and the dossier buy plans (the lava e seca triggers and deadline stay at the top of its dossier). |
| A new to-do | Card in Tarefas do Apartamento (Tarefa, Status, Categoria, Prazo, Notas). Every later action the owner must take becomes a card, never only a chat line. |
| A new document or evidence | Row in Documentos (Situação, Categoria, Tipo, Data, iCloud, Link, Notas; attach if ≤ 5 MB, compress scans first) and file the original in iCloud `Documents/Apartamento 502/<numbered folder>` via `~/.local/bin/rclone` to the `icloud:` remote, after the owner confirms. |
| A status change (tax paid, task done) | Update the task card and the Painel "Situação" line with the new date and a Linha do tempo entry. |
| Floor plan edits | FreeCAD via the FreeCADMCP addon's XML-RPC server (`http://localhost:9875`, `execute_code`, target document `ape_502`, units mm). Work on a branch in `igorbeduin/planta-ape-502`; then update the Planta page in Notion. |
| 3D visualization, renders, layout/colour/furniture studies, either page | Load `references/visualization-workflow.md` and follow it: work copies and a master backup, renders on Colab through `colab-gpu-jobs` (never on the laptop), a background subagent for long rounds, then its update checklist (master, report, Notion Decoração, Decisões do Apê 502, Apê 502 em 3D, Drive, memory). |
| "What did I choose?" / continue the decisions | Query the Notion database "Decisões do Apê 502" (open rows with `Escolha` or `Nota do dono` filled) and act on every answer and note before asking anything. |
| A message to someone (condomínio, banco, vendedor) | Draft only; follow the owner's drafting rules (no colons, casual). Never send for the owner. |

After any write, re-read the changed spot and say what was saved, with the
Notion link.

## Owner rules (from past chats)

- **Notion first, plus its documents and Gmail.** Answer with what was read in
  this turn from Notion, from a document that Notion points to (attachment or
  iCloud original), or from the owner's Gmail (boletos, bills, alerts); always
  say which of the three it came from. Never fill a gap with estimates, web
  lookups or recalled values. Anything found only in Gmail is offered for
  recording in Notion.
- **Say what is missing.** If the information is not in Notion, write "Isso
  não está registrado no Notion.", list exactly what is missing, suggest where
  the owner can find it (labeled as a suggestion), and offer to record it.
  `Falta` / `Pendente de terceiros` rows and "ainda não registrado" cells count
  as missing.
- **Conflicts:** if two Notion spots disagree, show both with their locations
  and ask which is right before using either.
- **Measurements with a drawing:** when asking the owner to measure, show an
  ASCII sketch of the room with each span to measure marked a, b, c…, one room
  at a time (window wall at the top, wall codes from the planta README).
- **Small, targeted edits.** Fetch before editing; use `update_content` /
  `insert_content` on the exact spot. Never `replace_content` on the
  Apartamento or Planta pages (it wipes embedded databases and subpages).
- **External actions need confirmation:** buying anything, sending messages,
  iCloud writes, deleting Notion rows or files.
- **Decisions go through the question tool** with a "do nothing" option. This
  includes an ambiguous request (which "pia"? which room?) and a select or
  status option that does not exist in the database: ask whether to create
  the option, leave the field empty, or stop. Never drop a field silently, and
  never close with a plain-text "se for X, eu corrijo" or "se quiser, eu crio".

## Common Mistakes

1. Answering from this file, memory or an earlier turn without re-reading
   Notion.
2. Answering a question about a document's content from the Documentos row
   alone (title, Notas) instead of opening the PDF.
3. Mixing the two shopping places: plain items go to the Lista de compras;
   the Radar (under Compras, filtered by `Contexto` = Apartamento) is only for
   items with a price target and alerts. Its defaults ("Monitorando", "Acima
   da Meta") are wrong for an item with no target.
4. Treating a Decoração idea as approved, or `Cabe?` as checked, without
   reading its Status and the room's measurements.
5. Rendering on the laptop instead of Colab, or editing a page from a
   scratchpad copy that the next session will not find (sources live in
   `blender/artifacts/`).
6. Forgetting to mirror a new document in both Notion and iCloud.
7. Leaving the Painel date stale after a status change.
8. Ending a render round without the update checklist: a page, Notion or
   Drive left showing the previous state.

## Scope

- **In:** everything about Apto 502 (documents, money, tasks, floor plan,
  decoration, 3D, apartment purchases) and recording new facts there.
- **Out:** other properties, the owner's general finances, and purchases whose
  `Contexto` is not Apartamento, unless the owner links them to the apartment.
