# Notion index of project meetings

The owner's rule (2026-11-09): every project recording stays in Google Drive;
Notion is the index used to search the projects' meetings (explanation, time
index, summary, decisions, what was done). No video, audio or frames are copied
to Notion.

## Where

- Database "Reuniões de projeto": https://app.notion.com/p/a64539eb74e94af98a51d7e56d9ee813
- Data source: `collection://7a5200b3-6a08-4703-b42c-f61ebc1dcf8c`
- Placed inside the "Projetos" toggle of the owner's page "Dashboard"
  (`39c2916085e1801e9f31db71c719f054`), next to "Ideias".
- Views: default table, plus one filtered view per registered project (named
  after the profile `name`), sorted by Data descending. Add a view when a project is added
  (`notion-create-view`, `FILTER "Projeto" = "<name>"; SORT BY "Data" DESC`).

If the database is missing (fetch fails), search Notion for "Reuniões de
projeto"; if still missing, stop the Notion part, set `notion.pending` and tell
the owner. Never create a second database on your own.

## Row = one Drive meeting folder

Unique key: **Pasta ID** (the Drive folder id of `<code> - <date>`), which exists
even when Meet made no transcript. Find the row in rows mode:

```json
{"data":{"mode":"rows","data_source_url":"collection://7a5200b3-6a08-4703-b42c-f61ebc1dcf8c",
 "filter":{"type":"group","operator":"and","filters":[{"type":"property","property":"Pasta ID",
 "propertyType":"text","operator":"string_is","value":{"type":"exact","value":"<folderId>"}}]},"limit":5}}
```

Use rows mode, not SQL (SQL has a shared workspace quota on non-Business plans).
Store `notion.page_id` in state; one folder never gets two rows.

| Property | Value |
| --- | --- |
| Nome | `dd/mm/aaaa HH:MM · <projeto(s)> · <tema curto>` |
| Projeto | multi-select, profile `name` values |
| Data | meeting start, BRT, `is_datetime: 1` |
| Tipo | Walkthrough / Discussão / Outro |
| Status | Concluída / Pendências / Imagens pendentes / Sem transcrição / Só índice |
| Participantes | speaker names from the transcript |
| Issues | `<repo> #N, #M; comentário na #K` |
| Nº de issues | issues created |
| Código Meet, Pasta ID, Doc IDs, Duração | from Drive and the transcript |
| Pasta no Drive, Vídeo, Transcrição/Notas | Drive URLs (`https://drive.google.com/drive/folders/<id>`, `https://drive.google.com/file/d/<id>/view`, `https://docs.google.com/document/d/<id>/edit`) |
| Última sincronização | date of the sync |

## Page body (Portuguese)

Owner's choice (2026-11-09): include names and everything that helps later
reading, search, context, decisions and definitions; short verbatim quotes are
allowed where they carry the meaning.

```
<callout icon="🤖" color="gray_bg">
As seções até "Notas" são geradas pela skill meet-to-issues e reescritas a cada sincronização. Escreva suas anotações na seção Notas, no fim da página.
</callout>

## Explicação          who, which app/environment was on screen, why the meeting happened
## Resumo              4–8 bullets
## Decisões e definições   decisions, accepted options, terms defined, mishearings fixed
## Índice de tempo     table: Tempo | Tela e assunto | Issue
## O que foi feito     issues created / commented / matched to existing, with links
## Pendências e perguntas abertas
## Arquivos no Drive   folder, video(s), notes/transcript doc(s)
---
## Notas               owner's section: the skill never edits it
```

Discussion meetings (no issues) use the same layout; "O que foi feito" lists
decisions taken instead. A meeting without transcript gets a row with Drive
links, "Explicação" from the owner's answer and Status "Sem transcrição".

## When to write

1. After the project is confirmed and the item list is frozen, before the first
   GitHub write: create or update the row (Status "Pendências" while running).
2. After create/attach/link: update "O que foi feito", Issues, Nº de issues,
   Status.
3. At the end of every re-run (resume, pending images attached, owner deleted
   an item): regenerate the managed sections from `state.json` + the GitHub
   marker scan.

Edit existing pages with `notion-update-page` `update_content` (search and
replace per section, from its heading to the next heading). Never
`replace_content`, never touch "Notas". Notion is derived data: GitHub markers
+ `state.json` stay the idempotency source. A Notion failure never blocks
GitHub work: set `notion.pending: true`, report it, and sync first on the next
run.

## Index-only mode

`/meet-to-issues --index-only <code|URL>`: resolve the meeting, read the
transcript (or none), confirm the project, write/update the Notion row. No video
download, no GitHub writes. Used for discussion meetings, transcript-less
meetings and backfills (`--index-only` over every
`~/.cache/meet-to-issues/runs/*/state.json`).

Backfilled on 2026-11-09: `npj-gcyn-vgo` (page 41329160-85e1-817b-958b-c46ad8bd858c)
and `mei-onpq-nsw` (page 41329160-85e1-811b-8bb6-ddc05b381f6b).
