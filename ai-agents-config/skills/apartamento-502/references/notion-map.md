# Notion map — Apartamento 502

Where each kind of information lives. This file holds **locations only**, never apartment facts. Always read the live values from Notion.

## Pages

| What | Notion ID / URL |
| --- | --- |
| Apartamento (root page: Ficha + Painel + embedded views) | `2df2916085e180c98420d4561ca715ed` · https://app.notion.com/p/2df2916085e180c98420d4561ca715ed |
| Plano de amortização — quitar em 10 anos (subpage) | `40d2916085e181b58f78d5ac00a43c24` |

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
| Compras (apartment-filtered view on the page) | `collection://6c05aad0-79b4-42a1-9871-54954183f2c5` | Purchases and price alerts for the apartment (maintained by another chat; read-only here unless asked) |

Useful queries:

- Missing items: `Situação` IN ('Falta', 'Pendente de terceiros') in Documentos.
- Open tasks: `Status` != 'Concluído' in Tarefas, ordered by `date:Prazo:start`.
- Document by topic: filter `Categoria` (Compra e Venda, Financiamento Caixa, Cartório e Matrícula, ITBI, IPTU/TLP, Protocolo Receita DF, Seguros, Condomínio e Serviços, Conversas).

## Files outside Notion

- Originals: iCloud Drive `Documents/Apartamento 502/` (01 Compra e Venda · 02 Financiamento Caixa · 03 Cartorio e Matricula · 04 ITBI · 05 IPTU-TLP · 06 Seguros · 07 Conversas · _revisar). Each Documentos row stores its exact iCloud path in the `iCloud` column.
- Read-only local mount: `~/iCloudDrive/Documents/Apartamento 502/`. Writes go through `~/.local/bin/rclone` to the `icloud:` remote, after the user confirms.

If any ID above stops resolving, search Notion for "Apartamento" / "Documentos do Apartamento" and update this map.
