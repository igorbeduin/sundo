# Notion map — Apartamento 502

Where each kind of information lives. This file holds **locations only**, never apartment facts. Always read the live values from Notion.

## Pages

| What | Notion ID / URL |
| --- | --- |
| Apartamento (root page: Ficha + Painel + embedded views) | `2df2916085e180c98420d4561ca715ed` · https://app.notion.com/p/2df2916085e180c98420d4561ca715ed |
| Plano de amortização — quitar em 10 anos (subpage) | `40d2916085e181b58f78d5ac00a43c24` |
| Planta do apartamento (subpage: areas, measurements per room, doors/windows, "Pendências da planta", Decoração database) | `4142916085e1815fa584dac524212cbd` · https://app.notion.com/p/4142916085e1815fa584dac524212cbd |
| Compras (top-level page shared with non-apartment purchases; holds the Radar database and the purchase dossiers) | `40e2916085e181ac9730f1c4cc1e061f` · https://app.notion.com/p/40e2916085e181ac9730f1c4cc1e061f |
| Radar Black Friday — Máquinas de Lavar (LG, Samsung & Hisense) (dossier under Compras; lava e seca buy plan and triggers at the top) | `40e2916085e181788069ded39f080a88` |

New dossier pages may appear under Compras; fetch the Compras page to list them.

## Sections on the Planta do apartamento page

| Section | Answers questions about |
| --- | --- |
| `## Onde está a planta` | FreeCAD file path, repo and open PR, A3 sheet (PDF) |
| `## Quadro de áreas` | Floor area and internal dimensions of each room, area with walls |
| `## Medidas por ambiente` (toggles per room) | What matters to furnish each room: wall spans, windows, doors, ceiling height |
| `## Portas e janelas` | Codes J1–J5, D1–D10 and widths |
| `## Pendências da planta` | Measurements still to take or reconcile |
| `## Decoração` | Embedded Decoração database |

## Sections on the Apartamento page (fetch the page and read the section)

| Section | Answers questions about |
| --- | --- |
| `## 🏠 Ficha do apartamento` → callout | One-line address with CEP |
| `### Endereço para entregas e cadastros` | Delivery/website form fields (CEP, logradouro, número, complemento, bairro, cidade, UF), one-line copy version, note about the lote |
| `### Imóvel` | Address, bairro, CEP, empreendimento, área, fração ideal, garagem, tipo |
| `### Registro e impostos` | Proprietário, matrícula and cartório, escritura, registro dates, inscrição IPTU/TLP, ITBI status, purchase and guarantee values, key dates |
| `### Financiamento` | Bank/agência, contract number, system/rate/term/program, financed amount, parcela and due day, where to manage, link to the amortization plan |
| `### Contas, serviços e seguros` | Energia, água, condomínio (administradora, e-mails, boletos), seguros |
| `### Contatos da compra` | Real-estate agent, Caixa correspondent, former owners |
| `## Painel do apartamento 502` | Current overall situation (dated), "Onde está cada coisa", Linha do tempo |

## Databases (query with notion-query-data-sources)

| Database | Data source | Use for |
| --- | --- | --- |
| Documentos do Apartamento | `collection://12212da1-92e7-43ca-936f-0004fe842f21` | Every document/receipt/evidence. Columns: Documento (title), Situação (Tenho · Falta · Pendente de terceiros · Não necessário), Categoria, Tipo, Data, Arquivo, iCloud, Link, Notas, Tarefas (relation) |
| Tarefas do Apartamento | `collection://9e78d95c-9727-4f69-8a43-81adbffdbdec` | To-dos and their status. Columns: Tarefa, Status (A fazer · Em andamento · Aguardando · Concluído), Responsável, Categoria, Prazo, Notas, Documentos (relation) |
| ITBI (parcelas) | `collection://2df29160-85e1-807b-b41d-000b79c4cd78` | ITBI installments: Parcela, Selecionar (Pago/Não pago), Data de pagamento, Boleto, Comprovante |
| Decoração | `collection://790bff0c-35a1-48b5-9970-875fc318ccea` | One row per decoration idea. Columns: Ideia (title), Status (Ideia · Testando · Aprovado · Descartado), Ambiente (multi-select of the rooms), Tipo (Móvel, Layout, Pintura e cor, Iluminação, Tapete e têxtil, Plantas, Objeto e quadro, Marcenaria, Cortina e persiana), Medidas, `Cabe?` (checkbox, checked against the Planta), Preço, Link, Imagens, Notas |
| Decisões do Apê 502 | `collection://42129160-85e1-81f3-a53a-000b1aa144f7` · https://app.notion.com/p/4212916085e181efbcc5e4b966bf4fb6 (child of Planta do apartamento) | **The owner's design decisions**, one row per question (open and decided). Columns: Pergunta (title), Cômodo (Sala · Escritório · Quarto), Situação (Aberta · Decidida · Substituída), Escolha (one shared select; values are prefixed with the question, e.g. "Mesa da sala · …"), Recomendada, Nota do dono, Decidido em, Linha da Decoração (relation to Decoração). The page body holds the why, each option with its render and plan, pros and cons with all numbers, and the list of extra angles |
| Apê 502 em 3D (page) | https://app.notion.com/p/4212916085e18174b8f5de60ce229d47 (child of Planta do apartamento) | The 3D notebook: calibration against photos, finishes, per-room versions and proposals, decision log table, "O que falta" to-do list |
| Lista de compras do apartamento | `collection://b1d86a2f-64ff-4c8a-87c1-5bfa00723fa5` (database `3d39cb444d67457d9bab366a32a8a61b`, child of Apartamento) | **The apartment's shopping list**: every item to buy, one row each. Columns: Item (title), Status (Quero comprar · Pesquisando · Comprado · Desisti), Cômodo (multi-select of the rooms + Geral), Prioridade (Alta · Média · Baixa), Preço estimado, Preço pago, Loja, Link, Medidas (item size and available space, checked against the Planta), Comprado em, Notas, Criado em |
| Radar de Compras & Alertas de Preço | `collection://6c05aad0-79b4-42a1-9871-54954183f2c5` | **Price tracking only** (built for the lava e seca: Categoria and Marca only have washer options), shared with other contexts: always filter `Contexto` = 'Apartamento'. An item goes here only when it gets a price target and active alerts; plain to-buy items stay in the Lista de compras. Columns: Modelo (title), Codigo, Marca, Categoria, Capacidade, Voltagem, Loja, Link da Oferta, Meta Black Friday, Menor Preco Hoje, Preco Medio, Piso Historico, Evidencia do Piso, Status do Alerta (Acima da Meta · Perto da Meta · Bateu a Meta), Grau da Oferta na Meta, Confianca do Preco, Situacao (Monitorando · Descartado), Alertas Ativos, Ultima Checagem, Diferenciais, Link Buscape, Link Zoom. The Apartamento page embeds a filtered view of it |

Useful queries:

- Missing items: `Situação` IN ('Falta', 'Pendente de terceiros') in Documentos.
- Open tasks: `Status` != 'Concluído' in Tarefas, ordered by `date:Prazo:start`.
- Active decoration: `Status` != 'Descartado' in Decoração; by room with `"Ambiente" LIKE '%Sala%'`.
- Apartment shopping list: `Contexto` = 'Apartamento' AND `Situacao` = 'Monitorando' in Radar.
- Document by topic: filter `Categoria` (Compra e Venda, Financiamento Caixa, Cartório e Matrícula, ITBI, IPTU/TLP, Protocolo Receita DF, Seguros, Condomínio e Serviços, Conversas).

## Design proposal → Decoração

`home-interior-design` emits neutral "Design proposal" blocks. Map them here
before writing (after the owner approves the write):

| Proposal field | Decoração column |
| --- | --- |
| item | Ideia (title) |
| room | Ambiente (multi-select; ask before creating a new room option) |
| type | Tipo: furniture → Móvel; layout → Layout; paint and colour → Pintura e cor; lighting → Iluminação; rug and textile → Tapete e têxtil; plants → Plantas; object and art → Objeto e quadro; joinery → Marcenaria; curtain and blind → Cortina e persiana |
| dimensions | Medidas |
| price | Preço |
| link | Link |
| notes | Notas (reason, rule and source, alternatives) |
| fit | `Cabe?` checked only when fit is "yes" against the Planta measurements; "tight" goes in Notas with the clearance level reached |

| Proposal status | Decoração Status |
| --- | --- |
| proposal | Ideia (Testando while a sample, tape outline or trial is under way) |
| approved | Aprovado |
| bought by person | Aprovado; the purchase goes to Lista de compras as `Comprado` |
| installed | Aprovado, with "instalado em <data>" in Notas (no Instalado option exists; ask before creating one) |
| discarded | Descartado |

The design profile and style DNA card are not stored yet; when the owner
first completes them, ask where to keep them (suggestion: a "Perfil de design"
section on the Planta do apartamento page) before writing.

## Files outside Notion

- Originals: iCloud Drive `Documents/Apartamento 502/` (01 Compra e Venda · 02 Financiamento Caixa · 03 Cartorio e Matricula · 04 ITBI · 05 IPTU-TLP · 06 Seguros · 07 Conversas · 08 Condominio · 09 Energia Neoenergia · _revisar; list the folder, new ones may appear). Each Documentos row stores its exact iCloud path in the `iCloud` column.
- Read-only local mount: `~/iCloudDrive/Documents/Apartamento 502/`. Writes go through `~/.local/bin/rclone` to the `icloud:` remote, after the user confirms.

- Floor plan and 3D (local only): `~/Courses/planta-apartamento/` (FreeCAD `ape_502.FCStd`, `README.md`, `blender/ape_502.blend`, `blender/previews/`, `fotos/`).

If any ID above stops resolving, search Notion for "Apartamento" / "Planta do apartamento" / "Decoração" / "Compras" / "Documentos do Apartamento" and update this map.
