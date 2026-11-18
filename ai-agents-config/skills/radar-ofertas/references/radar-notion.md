# Radar in Notion

Locations and value semantics only. Never store products, prices or targets
here: read them live.

## Pages and databases

| What | ID / URL |
| --- | --- |
| Compras (parent page: Radar database + one dossier page per big purchase) | `40e2916085e181ac9730f1c4cc1e061f` |
| Radar de Compras & Alertas de Preço (database) | `83558d4f38814d6f922bf3d53d57af7b` |
| Radar data source (use for queries and schema) | `collection://6c05aad0-79b4-42a1-9871-54954183f2c5` |

Dossier pages under Compras hold the buy plan for a purchase at the top
(priority table, "compre se ≤" triggers, deadline, checks before paying) and
an "Alertas ativos" table. List the Compras page children on every run; new
dossiers appear over time. Home-specific shopping lists belong to the home
skill (for example `apartamento-502` › Lista de compras do apartamento).

If an ID stops resolving, search Notion for "Radar de Compras" or "Compras"
and update this file.

## Radar columns

| Column | Type | Meaning |
| --- | --- | --- |
| Modelo | title | Product name; a kit uses "A + B". |
| Codigo | text | Exact model code(s); the matching key for alerts and offers. |
| Marca, Categoria, Contexto, Voltagem | select | Read the options from the schema; ask before creating a missing option. Do not filter by Contexto unless the owner asks: the skill covers every context. |
| Meta Black Friday | number | Target price (total, Pix when available). A dossier trigger overrides it. |
| Menor Preco Hoje | number | Lowest trustworthy price verified in the last check. |
| Preco Medio | number | Optional average from Buscapé history. |
| Piso Historico + Evidencia do Piso | number + url | Lowest real price seen (Pelando/Promobit posts) and the source. |
| Status do Alerta | status | `Acima da Meta` · `Perto da Meta (Ficar de Olho)` (≤ target × 1.10) · `Bateu a Meta (COMPRAR!)`. |
| Grau da Oferta na Meta | select | Optional label of how good the target is. |
| Confianca do Preco | select | `Confirmado (com link)` only when opened live; else `Estimativa` or `Nao encontrado`. |
| Situacao | select | `Monitorando` (has active alerts) · `Descartado` (alerts removed, kept for history). |
| Alertas Ativos | text | Every alert that exists: platform, term, ceiling. Keep it exact. |
| Loja, Link da Oferta, Link Buscape, Link Zoom | text/url | Where the best price was and catalog pages. |
| Ultima Checagem | text | `dd/mm/aaaa (sources checked)`; on discard, the reason. |
| Diferenciais | text | Specs, history notes, cautions (look-alike codes, sellers to avoid). |

## Queries

- Monitored rows: SQL `SELECT * FROM "collection://6c05aad0-79b4-42a1-9871-54954183f2c5" WHERE "Situacao" = 'Monitorando'`.
- If the SQL quota is hit, use `rows` mode with a select filter on Situacao.
