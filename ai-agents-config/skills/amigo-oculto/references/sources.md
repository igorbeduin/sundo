# Sources — Amigo oculto

Where each kind of information lives. This file holds **locations only**,
never facts about the exchange (not even who was drawn). Always read the live
values from Notion.

## 2026 edition

| What | ID / URL |
| --- | --- |
| Private page "Amigo oculto Raposada 2026 (privado)" (summary, who was drawn, sizes, checklist, other members' tips, timeline, Drawnames links) | `4252916085e18122b3fbccdb716e65cd` · https://app.notion.com/p/4252916085e18122b3fbccdb716e65cd |
| Drawn person's wish-list database (inside the private page) | database `4252916085e1817ca6f7fa4e281bb839` · data source `collection://42529160-85e1-81fb-8869-000b3329762e` |
| Owner's public wish list "Lista de desejos do Igor — Amigo oculto 2026" | `4252916085e181379f2dd30c56bb8834` · https://app.notion.com/p/4252916085e181379f2dd30c56bb8834 |
| Public link of the wish list (published to the web, no search indexing, no template duplication) | https://sudden-ptarmigan-525.notion.site/Lista-de-desejos-do-Igor-Amigo-oculto-2026-4252916085e181379f2dd30c56bb8834 |
| WhatsApp group | "Amigo oculto Raposada 2026" on https://web.whatsapp.com/ |
| Drawnames event | "Amigo Secreto de Natal 2026"; the owner's group page and drawn-name page links are in the private page (they carry personal tokens, so they stay out of this repo) |
| Daily check task | local scheduled task whose title starts with "Amigo oculto" (find it with `list_scheduled_tasks`), 09:04 every day, stops being useful after 25/12/2026 |

## Wish-list database properties (drawn person)

`Item` (title), `Link` (url), `Preço atual` and `Preço cheio` (number, BRL),
`Loja`, `Tamanho ou cor`, `Prioridade` (Preferida / Sugestão / Ideia geral),
`Disponibilidade` (Disponível / Esgotado / Sem link), `Fonte` (WhatsApp /
Drawnames), `Sugerido em` (date), `Última verificação` (date), `Notas` (one
dated line per price change).

## Owner's public wish list

A plain Notion table (not a database) under the heading "Ideias de presente", columns `Presente` (description), `Categoria`, `Preço` (written as `R\$ 0,00`), `Link` (markdown link "Ver na <store>").

## Reading the WhatsApp group

Rows: `#main [role="row"]`; each message has `[data-pre-plain-text]` with
`[HH:MM, DD/MM/YYYY] Sender:`. Emojis are `<img alt>`; replace them with
their `alt` when copying text. Older messages load by scrolling the message
pane up in steps; collect rows by `data-id` as they render (the list is
virtualized).
