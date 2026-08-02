# Plano de Migração: Ilmen v2 — Central de Rules & Skills

> **Documento de trabalho.** Este plano é escrito em português porque é o idioma do usuário.
> **TODO artefato criado dentro do repositório (README, SKILL.md, rules, comentários de código, mensagens de commit) DEVE ser escrito em inglês.**

---

## 1. Objetivo

Transformar o `ilmen-scaffold` de um **framework duplo** (SDD de desenvolvimento de projetos + centralizador de configs) em uma **ferramenta única e bem-feita**: uma central de **rules**, **skills** e **MCP servers** compartilhada entre todas as IDEs e agentes de IA locais.

**Duas metas concretas:**

1. Remover 100% do subsistema SDD (os agentes `01-architect` ... `09-project-maintainer`, os templates `docs/`, o `init-ilmen.sh`). Esse subsistema nunca funcionou bem e polui o repositório.
2. Manter e **expandir** o subsistema de compartilhamento (que funciona bem), adicionando suporte a **rules** — hoje ele só sincroniza skills e MCP. O caso de uso imediato é levar as rules e skills que hoje vivem no Antigravity para o Cursor recém-instalado.

---

## 2. Estado atual verificado (fatos, não suposições)

> Estes fatos foram verificados por inspeção direta do disco em 2026-08-02. O agente executor **pode confiar neles**, mas deve revalidar qualquer um antes de destruir dados.

### 2.1 Repositório

- Caminho: `/home/igorbeduin/Coding/ilmen-scaffold`
- Git: limpo, branch `main`, sincronizado com `origin/main` (`570f513`), remote `git@github.com:igorbeduin/ilmen-scaffold.git`
- `ai-agents-config/mcp_config.json` está **vazio**: `{"mcpServers": {}}`

### 2.2 Ilmen NÃO está instalado nesta máquina

- `~/.config/ai-agents` **não existe**.
- Nenhum diretório de ferramenta é symlink. Todos são diretórios reais.
- **Consequência prática:** não há symlink chain ativo para quebrar. A migração começa de um estado limpo, o que reduz muito o risco. O `setup.sh` só será executado ao final, na Fase 8.

### 2.3 Inventário das ferramentas instaladas

| Ferramenta | Diretório base | Existe? | Skills | Rules | MCP |
|---|---|---|---|---|---|
| Antigravity | `~/.gemini/config` | Sim | `~/.gemini/config/skills/` (real) | `~/.gemini/config/AGENTS.md` (real) | `~/.gemini/config/mcp_config.json` (real) |
| Cursor | `~/.cursor` | Sim | `~/.cursor/skills/` (**não existe**) | não é baseado em arquivo — ver §2.5 | `~/.cursor/mcp.json` (**não existe**) |
| Codex / padrão `.agents` | `~/.agents` | Sim | `~/.agents/skills/` (real) | `~/.agents/rules/` (real) | `~/.agents/mcp.json` (real) |
| Claude Code | `~/.claude` | Sim | `~/.claude/skills/` (**não existe**) | `~/.claude/CLAUDE.md` (real, 8 bytes) | — |
| Claude Desktop | `~/.config/Claude` | **Não** | — | — | — |

### 2.4 Conteúdo existente que precisa ser preservado e importado

| Arquivo/Pasta | Conteúdo | Destino no Ilmen v2 |
|---|---|---|
| `~/.gemini/config/AGENTS.md` | 3 rules em PT-BR: uso obrigatório de `ask_question`, validação de links web, uso de diagramas Mermaid | vira 3 rules canônicas |
| `~/.agents/rules/antigravity-rtk-rules.md` | Rule do RTK (Rust Token Killer) — prefixar comandos shell com `rtk` | vira 1 rule canônica |
| `~/.claude/RTK.md` | Variante do RTK para Claude Code (hook-based) | consolidar com a rule RTK |
| `~/.gemini/config/skills/antigravity-rules-manager/` | Skill que gerencia rules do Antigravity; tem paths hardcoded | generalizar → `ilmen-rules-manager` |
| `~/.gemini/config/skills/mermaid-diagram-creator/` | Duplicata do que já está no repo | descartar a cópia local, usar a do repo |
| `~/.agents/skills/mermaid-diagram-creator/` | Duplicata do que já está no repo | descartar a cópia local, usar a do repo |
| `~/.gemini/config/mcp_config.json` | 262 bytes — **contém servidores MCP reais** | mergear para `mcp_config.json` central |
| `~/.agents/mcp.json` | 18 bytes — provavelmente `{"mcpServers":{}}` | verificar; provavelmente nada a importar |

### 2.5 ⚠️ Descoberta crítica: rules globais do Cursor NÃO são baseadas em arquivo

Confirmado na documentação oficial do Cursor:

- **User Rules** (globais) ficam armazenadas nas configurações do Cursor (`Customize → Rules`), **não no sistema de arquivos**. A doc é explícita: *"User rules are stored locally in your Cursor settings, not in any project directory"* e *"User rules are also not migrated since they are not stored on the file system"*.
- `~/.cursor/rules/` **não é um caminho suportado**. Não existe na documentação.
- Um `AGENTS.md` global (em `~`, `~/.cursor/`, etc.) **não é suportado**. O Cursor só lê `AGENTS.md` na raiz do projeto e em subdiretórios.
- **O único mecanismo documentado e baseado em arquivo para rules globais no Cursor é um _local plugin_**: `~/.cursor/plugins/local/<nome>/` contendo um manifesto `.cursor-plugin/plugin.json` e uma pasta `rules/` com arquivos `.mdc`. A doc de plugins inclusive endossa symlinks para esse caminho.
- `.cursorrules` (raiz do projeto) é **legado e será descontinuado**.

**Decisão arquitetural que decorre disso:** rules **não podem ser distribuídas por symlink de um formato único**. Cada ferramenta consome um formato diferente. O Ilmen v2 precisa de um **motor de renderização (adapters)** que gera o formato nativo de cada ferramenta a partir de uma fonte canônica única. Isso é diferente de skills, que seguem um padrão aberto comum e podem ser symlinkadas.

### 2.6 ⚠️ Descoberta crítica: risco de skills duplicadas no Cursor

O Cursor carrega skills de **todos** estes caminhos de usuário simultaneamente:
`~/.cursor/skills/`, `~/.agents/skills/`, `~/.claude/skills/`, `~/.codex/skills/`.

Se o linker apontar mais de um desses para o mesmo diretório central, **a mesma skill será carregada várias vezes no Cursor**. Isso desperdiça contexto e pode confundir o modelo. A Fase 4.5 contém um teste empírico obrigatório para resolver isso.

### 2.7 O que é gerenciado pelo Cursor e NÃO deve ser tocado

`~/.cursor/skills-cursor/` contém as ~20 skills built-in do Cursor e um `.sync-manifest.json`. É gerenciado e sobrescrito pelo próprio Cursor. **Nunca escrever nada aqui.**

---

## 3. Arquitetura alvo

```text
ilmen-scaffold/
├── README.md                       # reescrito: só centralizador
├── CHANGELOG.md                    # migrado de docs/evolution/02-changelog-decisions.md
├── LICENSE
├── .gitignore
├── setup.sh                        # bootstrap + sync
├── ilmen-doctor.sh                 # health check
├── uninstall-ilmen.sh              # reverte tudo
│
└── ai-agents-config/
    ├── ilmen.config.json           # NOVO: mapa de ferramentas/destinos (data-driven)
    ├── mcp_config.json             # servidores MCP canônicos
    ├── rules/                      # NOVO: rules canônicas
    │   ├── ask-question-tool.md
    │   ├── web-link-validation.md
    │   ├── mermaid-diagrams.md
    │   └── rtk-token-killer.md
    └── skills/
        ├── ilmen-linker/           # renomeado de ai-agent-linker
        │   ├── SKILL.md
        │   └── scripts/
        │       ├── linker.py       # motor de sync (skills + MCP + rules)
        │       └── adapters.py     # NOVO: renderizadores de rules por ferramenta
        ├── ilmen-rules-manager/    # NOVO: generalizado de antigravity-rules-manager
        │   └── SKILL.md
        └── mermaid-diagram-creator/
            └── SKILL.md
```

### 3.1 Matriz de distribuição (contrato do linker)

| Ferramenta | Skills → | Rules → | MCP → |
|---|---|---|---|
| Antigravity | `~/.gemini/config/skills/` | bloco gerenciado em `~/.gemini/config/AGENTS.md` | `~/.gemini/config/mcp_config.json` |
| Cursor | ver Fase 4.5 (teste de duplicata) | plugin em `~/.cursor/plugins/local/ilmen-rules/rules/*.mdc` | `~/.cursor/mcp.json` |
| Claude Code | `~/.claude/skills/` | bloco gerenciado em `~/.claude/CLAUDE.md` | — |
| Codex / `.agents` | `~/.agents/skills/` | `~/.agents/rules/*.md` (best-effort, não documentado) | `~/.agents/mcp.json` |

### 3.2 Estratégia de symlink: por-skill, não por-diretório

O linker v1 substituía o **diretório inteiro** de skills da ferramenta por um symlink. Trocar para **um symlink por skill** dentro do diretório real da ferramenta:

- O diretório da ferramenta continua real e gravável (a ferramenta pode criar suas próprias skills sem conflito).
- Desinstalar é trivial e seguro: remover apenas os symlinks que apontam para o repositório Ilmen.
- Não há risco de apagar skills que o usuário criou pela UI da ferramenta.
- **Custo aceitável:** é preciso rodar o sync ao adicionar uma skill nova (antes era instantâneo). A skill `ilmen-rules-manager` automatiza isso.

### 3.3 Blocos gerenciados (managed blocks)

Para arquivos que misturam conteúdo do usuário com conteúdo gerado (`AGENTS.md`, `CLAUDE.md`), **nunca sobrescrever o arquivo inteiro**. Usar marcadores e substituir apenas o conteúdo entre eles:

```markdown
<!-- ILMEN:BEGIN — generated by ilmen-linker, do not edit by hand -->
... conteúdo gerado ...
<!-- ILMEN:END -->
```

Regras do algoritmo:
- Se ambos os marcadores existem → substituir apenas o miolo, preservando tudo fora deles.
- Se não existem → anexar o bloco ao final do arquivo (criar o arquivo se necessário).
- Se apenas um marcador existe → **abortar com erro** e não escrever nada (arquivo corrompido, exige intervenção humana).

### 3.4 Formato canônico de rule

Arquivo: `ai-agents-config/rules/<slug>.md`

```markdown
---
name: rtk-token-killer
description: Prefix shell commands with `rtk` to reduce token consumption.
always_apply: true
targets: [antigravity, cursor, claude-code, codex]
globs: []
---

Corpo da rule em Markdown.
```

| Campo | Obrigatório | Significado |
|---|---|---|
| `name` | sim | slug em minúsculas, hífens; deve bater com o nome do arquivo |
| `description` | sim | quando a rule se aplica; usado no `.mdc` do Cursor |
| `always_apply` | sim | `true`/`false`; mapeia para `alwaysApply` no Cursor e decide inclusão nos blocos `AGENTS.md`/`CLAUDE.md` |
| `targets` | não | lista de ferramentas; ausente = todas |
| `globs` | não | lista de globs; só é usado pelo adapter do Cursor |

---

## 4. Regras de execução para o agente

> **Leia esta seção inteira antes de tocar em qualquer arquivo.**

1. **Não invente caminhos.** Todo caminho absoluto necessário está neste documento. Se precisar de um que não está aqui, verifique a existência com `ls -la` antes de usar.
2. **Não invente schemas.** Especificamente: o schema de `.cursor-plugin/plugin.json` **não está descrito neste plano**. Antes de escrevê-lo, leia `/home/igorbeduin/.cursor/skills-cursor/create-rule/SKILL.md` e consulte a doc oficial em `https://cursor.com/docs/plugins.md`. Se não conseguir confirmar o schema, **pare e pergunte ao usuário** — não gere um manifesto adivinhado.
3. **Faça backup antes de destruir.** A Fase 0 é obrigatória e bloqueante.
4. **Commit por fase.** Ao final de cada fase, um commit atômico. Isso permite reverter uma fase sem perder as outras.
5. **Nunca escreva em `~/.cursor/skills-cursor/`.**
6. **Todo conteúdo do repositório em inglês, incluindo as rules.** As rules originais do Antigravity estão em português e **devem ser traduzidas para inglês** (decisão do usuário, ver §5). Traduza preservando a força imperativa do texto original: onde o original diz "SEM EXCEÇÕES ABSOLUTAS", o inglês deve dizer "WITH NO EXCEPTIONS WHATSOEVER". Não suavize instruções na tradução.
7. **Não rode `setup.sh` antes da Fase 8.** O sistema está desinstalado; mantenha assim durante a refatoração.
8. **Checkpoints com `[GATE]` são bloqueantes.** Pare e reporte ao usuário antes de prosseguir.
9. Se um passo falhar ou a realidade divergir deste plano, **pare e reporte**. Não improvise uma solução alternativa silenciosamente.

---

## Fase 0 — Preparação e backup `[BLOQUEANTE]`

- [ ] 0.1 Confirmar que `git status --porcelain` em `/home/igorbeduin/Coding/ilmen-scaffold` retorna vazio. Se não, parar e reportar.
- [ ] 0.2 Criar branch de trabalho: `git checkout -b refactor/v2-rules-and-skills-hub`
- [ ] 0.3 Criar tag de segurança do estado atual: `git tag pre-v2-migration`
- [ ] 0.4 Fazer backup das configs vivas fora do repositório:
      `mkdir -p ~/ilmen-migration-backup-$(date +%Y%m%d_%H%M%S)` e copiar para lá, preservando estrutura:
      `~/.gemini/config/AGENTS.md`, `~/.gemini/config/mcp_config.json`, `~/.gemini/config/skills/`,
      `~/.agents/rules/`, `~/.agents/skills/`, `~/.agents/mcp.json`,
      `~/.claude/CLAUDE.md`, `~/.claude/RTK.md`, `~/.claude/settings.json`
- [ ] 0.5 Registrar o caminho exato do backup na saída e **reportar ao usuário**.
- [ ] 0.6 Ler e registrar o conteúdo de `~/.gemini/config/mcp_config.json` e `~/.agents/mcp.json` — são necessários na Fase 6.

**[GATE 0]** Não prosseguir sem backup confirmado.

---

## Fase 1 — Remoção do subsistema SDD

Deletar exatamente os itens abaixo. Nada além disso.

### 1.1 Skills dos agentes SDD

- [ ] Deletar `ai-agents-config/skills/00-ilmen-trigger/`
- [ ] Deletar `ai-agents-config/skills/01-ilmen-architect/`
- [ ] Deletar `ai-agents-config/skills/02-ilmen-strategist/`
- [ ] Deletar `ai-agents-config/skills/03-ilmen-tech-lead/`
- [ ] Deletar `ai-agents-config/skills/04-ilmen-engineer/`
- [ ] Deletar `ai-agents-config/skills/05-ilmen-skill-factory/`
- [ ] Deletar `ai-agents-config/skills/06-ilmen-qa-orchestrator/`
- [ ] Deletar `ai-agents-config/skills/07-ilmen-framework-auditor/`
- [ ] Deletar `ai-agents-config/skills/08-ilmen-maintainer/`
- [ ] Deletar `ai-agents-config/skills/09-ilmen-project-maintainer/`

### 1.2 Templates e prompts SDD

- [ ] Preservar primeiro: copiar `docs/evolution/02-changelog-decisions.md` para `CHANGELOG.md` na raiz.
- [ ] Deletar a árvore `docs/` inteira (inclui `specs/`, `architecture/`, `planning/`, `engineering/`, `history/`, `skills-registry/`, `evolution/`).

### 1.3 Scripts e rules do SDD

- [ ] Deletar `init-ilmen.sh` (injetor de templates em projetos-alvo — não faz mais sentido).
- [ ] Deletar `.cursorrules` (regras de orquestração SDD; além disso o formato é legado no Cursor).
- [ ] Deletar `.agents/AGENTS.md` e o diretório `.agents/` (SOP do SDD).

### 1.4 Verificação

- [ ] `grep -ri "SDD\|architect\|strategist\|tech-lead\|qa-orchestrator\|skill-factory\|framework-auditor\|init-ilmen\|skills-registry\|Motor vs Carro" . --exclude-dir=.git --exclude=ILMEN-V2-MIGRATION-PLAN.md` deve retornar **apenas** ocorrências em `README.md` e `CHANGELOG.md` (que serão tratados nas Fases 7 e 1.2 respectivamente).
- [ ] `git add -A && git commit -m "refactor: remove SDD project-scaffolding subsystem"`

---

## Fase 2 — Reestruturação de skills

- [ ] 2.1 Renomear a skill do linker: `git mv ai-agents-config/skills/ai-agent-linker ai-agents-config/skills/ilmen-linker`
- [ ] 2.2 Atualizar o frontmatter `name:` em `ai-agents-config/skills/ilmen-linker/SKILL.md` para `ilmen-linker` (o `name` deve bater com o nome da pasta — requisito do Cursor).
- [ ] 2.3 Manter `ai-agents-config/skills/mermaid-diagram-creator/` sem alterações.
- [ ] 2.4 Criar `ai-agents-config/skills/ilmen-rules-manager/SKILL.md`, generalizando `~/.gemini/config/skills/antigravity-rules-manager/SKILL.md`:
      - Remover **todos** os paths hardcoded do Antigravity (`/home/igorbeduin/.gemini/...`).
      - A fonte da verdade passa a ser `~/.config/ai-agents/ai-agents-config/rules/`.
      - Operações: listar, adicionar, editar, remover rules canônicas; e rodar o sync depois de qualquer alteração.
      - Frontmatter: `name: ilmen-rules-manager` + `description` explicando que gerencia rules/skills compartilhadas entre IDEs.
- [ ] 2.5 `git add -A && git commit -m "refactor(skills): rename linker and add ilmen-rules-manager"`

---

## Fase 3 — Criar o sistema de rules canônicas

Criar `ai-agents-config/rules/` e os quatro arquivos abaixo, seguindo o formato de §3.4.
**Todas as rules devem ser escritas em inglês** (as fontes estão em português — traduzir, ver Regra de Execução nº 6).

- [ ] 3.1 `ask-question-tool.md` — traduzir a seção *"Uso Obrigatório da Ferramenta de Perguntas"* de `~/.gemini/config/AGENTS.md`.
      `always_apply: true`. **Atenção:** o texto original cita a ferramenta `ask_question` (nome do Antigravity). Generalizar para "the agent's interactive question tool (`ask_question` in Antigravity, `AskQuestion` in Cursor)".
      Preservar os 5 pontos numerados, incluindo a exigência de sempre oferecer uma opção de parada explícita e a proibição de terminar mensagens com pergunta em texto corrido.
- [ ] 3.2 `web-link-validation.md` — traduzir a seção *"Validação Obrigatória de Links da Web"*. `always_apply: true`.
- [ ] 3.3 `mermaid-diagrams.md` — traduzir a seção *"Uso Obrigatório de Diagramas Mermaid"*. `always_apply: true`.
      Nota: esta rule é complementar à skill `mermaid-diagram-creator`, não duplicata — a rule diz *quando* usar diagramas, a skill diz *como* construí-los. Adicionar uma referência cruzada no corpo.
- [ ] 3.4 `rtk-token-killer.md` — consolidar `~/.agents/rules/antigravity-rtk-rules.md` com `~/.claude/RTK.md` em **uma** rule ativa (`always_apply: true`).
      Os dois descrevem o mesmo utilitário com mecânicas diferentes: no Antigravity o prefixo `rtk` é manual; no Claude Code um hook reescreve os comandos automaticamente. A rule consolidada deve cobrir os dois casos explicitamente e incluir os meta-comandos (`rtk gain`, `rtk discover`, `rtk proxy`) e o aviso de colisão de nome com o Rust Type Kit.
      Rodar `which rtk` e registrar o resultado no relatório, mas **manter `always_apply: true` independentemente** (decisão do usuário).
- [ ] 3.5 Verificar que todo arquivo tem frontmatter YAML válido e que `name` bate com o nome do arquivo.
- [ ] 3.6 `git add -A && git commit -m "feat(rules): add canonical rules directory"`

---

## Fase 4 — Motor de sincronização (linker v2)

### 4.1 Arquivo de configuração data-driven

- [ ] Criar `ai-agents-config/ilmen.config.json` descrevendo cada ferramenta. Sugestão de schema:

```json
{
  "tools": {
    "antigravity": {
      "enabled": true,
      "base_dir": "~/.gemini/config",
      "skills_dir": "~/.gemini/config/skills",
      "mcp_file": "~/.gemini/config/mcp_config.json",
      "rules_adapter": "managed_markdown",
      "rules_target": "~/.gemini/config/AGENTS.md"
    },
    "cursor": {
      "enabled": true,
      "base_dir": "~/.cursor",
      "skills_dir": "~/.cursor/skills",
      "mcp_file": "~/.cursor/mcp.json",
      "rules_adapter": "cursor_plugin",
      "rules_target": "~/.cursor/plugins/local/ilmen-rules"
    },
    "claude-code": {
      "enabled": true,
      "base_dir": "~/.claude",
      "skills_dir": "~/.claude/skills",
      "mcp_file": null,
      "rules_adapter": "managed_markdown",
      "rules_target": "~/.claude/CLAUDE.md"
    },
    "codex": {
      "enabled": true,
      "base_dir": "~/.agents",
      "skills_dir": "~/.agents/skills",
      "mcp_file": "~/.agents/mcp.json",
      "rules_adapter": "plain_files",
      "rules_target": "~/.agents/rules"
    },
    "claude-desktop": {
      "enabled": false,
      "base_dir": "~/.config/Claude",
      "skills_dir": null,
      "mcp_file": "~/.config/Claude/claude_desktop_config.json",
      "rules_adapter": null,
      "rules_target": null
    }
  }
}
```

- [ ] Manter **Claude Desktop** no config com `"enabled": false` (decisão do usuário): não está instalado nesta máquina, mas fica fácil de reativar. O linker deve pular entradas com `enabled: false` **antes** de checar se o `base_dir` existe.
- [ ] Não incluir a variante macOS de Claude Desktop (`~/Library/Application Support/Claude`) que existia no linker v1 — esta máquina é Linux e o ramo não é testável. Se um dia for necessário, é uma entrada nova no JSON, não código novo.

### 4.2 Reescrever `linker.py`

Localização: `ai-agents-config/skills/ilmen-linker/scripts/linker.py`

- [ ] Ler `ilmen.config.json` em vez do dicionário `TARGETS` hardcoded.
- [ ] Expandir `~` com `Path.expanduser()`.
- [ ] Pular ferramenta cujo `base_dir` não existe (comportamento atual, manter) ou cujo `enabled` seja `false`.
- [ ] **Sync de skills — trocar para symlink por-skill:**
      - Garantir que `skills_dir` existe como diretório real (`mkdir -p`).
      - Para cada skill em `ai-agents-config/skills/`: criar `<skills_dir>/<nome>` como symlink apontando para a pasta da skill no repositório.
      - Se o destino já existe e **é** um symlink para o Ilmen → recriar (idempotente).
      - Se o destino já existe e é um diretório **real** → fazer backup e então substituir (a skill local vira parte da central; isso resolve as duplicatas do `mermaid-diagram-creator` em `~/.gemini/config/skills/` e `~/.agents/skills/`).
      - **Remover a função `migrate_skills`** — ela usa `shutil.move` e destrói o original. Substituir por copy-then-backup.
- [ ] **Sync de MCP — manter a lógica de merge atual** (ela funciona): ler o config da ferramenta, mergear `mcpServers` para o central sem sobrescrever chaves existentes, depois symlinkar. Manter os backups timestampados.
- [ ] **Sync de rules — novo**, delegando para `adapters.py` conforme o campo `rules_adapter`.
- [ ] Adicionar flags de CLI: `--dry-run` (imprime o que faria sem escrever nada) e `--only=skills|rules|mcp`.
- [ ] Adicionar sumário final: quantas skills, rules e servidores MCP foram sincronizados por ferramenta.

### 4.3 Criar `adapters.py`

Localização: `ai-agents-config/skills/ilmen-linker/scripts/adapters.py`

- [ ] `parse_rule(path) -> dict` — lê o Markdown, separa frontmatter YAML do corpo. Não usar dependência externa se possível; um parser mínimo de frontmatter basta (o formato é controlado por nós). Se usar PyYAML, documentar a dependência no README e degradar com mensagem clara se não estiver instalado.
- [ ] `adapter_managed_markdown(rules, target_file)` — concatena as rules com `always_apply: true` como seções `## {name}` + corpo, e escreve dentro do bloco `<!-- ILMEN:BEGIN -->` / `<!-- ILMEN:END -->` conforme §3.3.
- [ ] `adapter_plain_files(rules, target_dir)` — escreve um `.md` por rule em `target_dir`. Remover apenas arquivos previamente gerados pelo Ilmen (rastrear via um manifesto `.ilmen-manifest.json` no diretório), nunca arquivos do usuário.
- [ ] `adapter_cursor_plugin(rules, target_dir)` — gera a estrutura de plugin local do Cursor:
      - `<target_dir>/.cursor-plugin/plugin.json` — **schema a confirmar na doc antes de escrever (ver Regra de Execução nº 2)**
      - `<target_dir>/rules/<name>.mdc` para cada rule, com frontmatter `description`, `globs`, `alwaysApply` (mapeado de `always_apply`).
      - Extensão **precisa** ser `.mdc`; um `.md` naquele diretório é ignorado pelo Cursor.
- [ ] Cada adapter deve ser idempotente: rodar duas vezes seguidas produz o mesmo resultado e não duplica conteúdo.

### 4.4 Atualizar `SKILL.md` do `ilmen-linker`

- [ ] Documentar o novo comportamento: rules além de skills e MCP, symlinks por-skill, flags de CLI, o `ilmen.config.json`.
- [ ] Atualizar o caminho do script citado no Quick Start para `~/.config/ai-agents/ai-agents-config/skills/ilmen-linker/scripts/linker.py`.

### 4.5 `[GATE]` Teste empírico de skills duplicadas no Cursor

A documentação do Cursor **não** diz o que acontece quando a mesma skill é visível por múltiplos roots. Precisa ser medido.

- [ ] Rodar o linker apenas para skills, com Cursor e Codex ambos habilitados (o que popula `~/.cursor/skills/` e `~/.agents/skills/`).
- [ ] Reiniciar o Cursor (Developer: Reload Window).
- [ ] Verificar na lista de skills disponíveis do Cursor se `mermaid-diagram-creator` aparece **uma** ou **múltiplas** vezes.
- [ ] **Se aparecer duplicada:** definir `"skills_dir": null` para `cursor` no `ilmen.config.json` e confiar em `~/.agents/skills/` (que o Cursor também lê). Documentar essa decisão no README.
- [ ] **Se não duplicar:** manter ambos e documentar que foi testado.
- [ ] Reportar o resultado ao usuário antes de prosseguir.

- [ ] 4.6 `git add -A && git commit -m "feat(linker): data-driven sync engine with rules adapters"`

---

## Fase 5 — Atualizar os scripts de ciclo de vida

### 5.1 `setup.sh`

- [ ] Atualizar o caminho do linker de `.../ai-agent-linker/...` para `.../ilmen-linker/...`.
- [ ] Remover o texto "Framework" do banner; passa a ser "Ilmen — AI Rules & Skills Hub".
- [ ] Manter a lógica de symlink `~/.config/ai-agents -> repo` (funciona bem, inclusive o `readlink -f` que evita symlink recursivo).
- [ ] Adicionar passe de `chmod +x` nos scripts Python antes de executar.

### 5.2 `ilmen-doctor.sh`

Reescrever. As checagens atuais são superficiais demais. Deve verificar:

- [ ] `~/.config/ai-agents` é symlink e resolve para o repositório correto.
- [ ] `ai-agents-config/{rules,skills}` e `mcp_config.json` existem.
- [ ] `ilmen.config.json` é JSON válido.
- [ ] Para cada ferramenta habilitada e instalada: contar quantas skills estão symlinkadas corretamente e reportar symlinks quebrados (dangling).
- [ ] Para cada rules target: verificar se o bloco gerenciado / plugin / arquivos existem.
- [ ] Detectar symlinks órfãos apontando para skills que não existem mais no repositório.
- [ ] Sair com código 0 se tudo ok, 1 se houver qualquer falha (para permitir uso em automação).

### 5.3 `uninstall-ilmen.sh`

Reescrever para o modelo por-skill.

- [ ] Para cada `skills_dir`: remover **apenas** os symlinks que resolvem para dentro do repositório Ilmen. **Nunca** apagar o diretório inteiro nem arquivos reais.
- [ ] Para cada rules target `managed_markdown`: remover apenas o bloco entre `ILMEN:BEGIN`/`ILMEN:END`, preservando o resto do arquivo.
- [ ] Para `plain_files`: remover apenas os arquivos listados no `.ilmen-manifest.json`.
- [ ] Para o plugin do Cursor: remover `~/.cursor/plugins/local/ilmen-rules/` inteiro (é 100% gerado pelo Ilmen).
- [ ] Para os arquivos MCP symlinkados: substituir pelo conteúdo resolvido (materializar o arquivo) em vez de escrever `{"mcpServers":{}}`, para não perder as configurações do usuário. **Este é um bug do script atual** — ele hoje descarta os servidores MCP.
- [ ] Remover o symlink `~/.config/ai-agents`.
- [ ] **Não** apagar `~/.config/ai-agents.backup.*` automaticamente; apenas listar e informar (hoje ele apaga com `rm -rf`, o que é destrutivo demais para um uninstall).
- [ ] 5.4 `git add -A && git commit -m "refactor(scripts): update setup, doctor and uninstall for v2"`

---

## Fase 6 — Importar configurações existentes

- [ ] 6.1 Mergear `~/.gemini/config/mcp_config.json` (262 bytes, tem servidores reais) para `ai-agents-config/mcp_config.json`. Fazer manualmente e conferir o JSON resultante; não confiar cegamente no merge automático nesta primeira vez.
- [ ] 6.2 Verificar `~/.agents/mcp.json` (18 bytes). Se for `{"mcpServers":{}}`, nada a importar.
- [ ] 6.3 Confirmar que as 4 rules da Fase 3 cobrem integralmente o conteúdo de `~/.gemini/config/AGENTS.md`, `~/.agents/rules/antigravity-rtk-rules.md` e `~/.claude/RTK.md`. Fazer um diff conceitual seção por seção e reportar qualquer conteúdo que não foi migrado.
- [ ] 6.4 `git add -A && git commit -m "feat(config): import existing MCP servers and rules"`

**[GATE 6]** Reportar ao usuário o resumo do que foi importado antes de instalar.

---

## Fase 7 — Documentação

### 7.1 Reescrever `README.md`

- [ ] Remover: seções do SDD Framework, "Core Modules → 1. The SDD Framework", a metáfora "Motor vs Carro", `init-ilmen.sh`, a listagem de agentes Architect/Strategist/etc.
- [ ] Manter e expandir: a explicação da symlink chain (é boa e é o valor central do projeto).
- [ ] Adicionar as seguintes seções novas:
      - **What Ilmen is**: uma central de rules, skills e MCP servers compartilhada entre IDEs e agentes de IA.
      - **Supported tools**: a tabela de §3.1.
      - **How rules work**: por que rules precisam de adapters e skills não (a descoberta de §2.5). Documentar explicitamente que rules globais do Cursor são entregues via local plugin.
      - **Adding a rule / Adding a skill / Adding an MCP server**: passo a passo.
      - **Canonical rule format**: a tabela de §3.4.
      - **Troubleshooting**: `ilmen-doctor.sh`, `chmod +x`, e o comportamento conhecido de ferramentas que sobrescrevem symlinks pela UI.
- [ ] Atualizar o diagrama de estrutura do repositório para a árvore de §3.

### 7.2 `CHANGELOG.md`

- [ ] Adicionar entrada `[v2.0.0] — Rules & Skills Hub` no topo, descrevendo: remoção do subsistema SDD, adição do sistema de rules com adapters, symlinks por-skill, config data-driven.

- [ ] 7.3 `git add -A && git commit -m "docs: rewrite README for v2 and update changelog"`

---

## Fase 8 — Instalação e verificação end-to-end

- [ ] 8.1 `chmod +x setup.sh ilmen-doctor.sh uninstall-ilmen.sh ai-agents-config/skills/ilmen-linker/scripts/*.py`
- [ ] 8.2 Rodar `python3 ai-agents-config/skills/ilmen-linker/scripts/linker.py --dry-run` e **revisar a saída inteira** antes de qualquer escrita. Reportar ao usuário.
- [ ] 8.3 **[GATE 8]** Só prosseguir após o dry-run parecer correto.
- [ ] 8.4 Rodar `./setup.sh`.
- [ ] 8.5 Rodar `./ilmen-doctor.sh` e confirmar exit code 0.

### 8.6 Verificação por ferramenta

- [ ] **Antigravity**: `~/.gemini/config/skills/` contém symlinks para as 3 skills; `~/.gemini/config/AGENTS.md` contém o bloco `ILMEN:BEGIN`/`ILMEN:END` com as 4 rules e **preserva** qualquer conteúdo manual que existia antes.
- [ ] **Cursor**: `~/.cursor/plugins/local/ilmen-rules/rules/` contém 4 arquivos `.mdc`; `~/.cursor/mcp.json` existe. Reiniciar o Cursor e confirmar na UI que as rules aparecem e que as skills aparecem **uma única vez**.
- [ ] **Codex**: `~/.agents/skills/` tem symlinks; `~/.agents/rules/` tem os `.md` gerados.
- [ ] **Claude Code**: `~/.claude/skills/` foi criado com symlinks; `~/.claude/CLAUDE.md` tem o bloco gerenciado.
- [ ] Confirmar que `~/.cursor/skills-cursor/` está **intocado** (comparar contra o `.sync-manifest.json` original).

### 8.7 Teste de idempotência e reversão

- [ ] Rodar `./setup.sh` uma segunda vez. Nada deve duplicar, nenhum erro. Rodar `./ilmen-doctor.sh` de novo → exit 0.
- [ ] Rodar `./uninstall-ilmen.sh`. Verificar que: os symlinks sumiram, `~/.gemini/config/AGENTS.md` voltou ao conteúdo original sem o bloco, nenhuma skill ou config real do usuário foi perdida, e o repositório está intacto.
- [ ] Rodar `./setup.sh` de novo para deixar instalado.
- [ ] **[GATE 8.7]** Reportar o resultado dos testes ao usuário.

---

## Fase 9 — Finalização

- [ ] 9.1 Deletar `ILMEN-V2-MIGRATION-PLAN.md` (este arquivo) do repositório — o conteúdo relevante já vive no README e no CHANGELOG.
- [ ] 9.2 Verificação final: `grep -ri "SDD\|init-ilmen\|ai-agent-linker\|skills-registry" . --exclude-dir=.git` deve retornar apenas ocorrências históricas no `CHANGELOG.md`.
- [ ] 9.3 Commit final e `git push -u origin refactor/v2-rules-and-skills-hub`.
- [ ] 9.4 Perguntar ao usuário se deve abrir um PR ou mergear direto em `main`.
- [ ] 9.5 Sugerir renomear o repositório de `ilmen-scaffold` para `ilmen` no GitHub ("scaffold" não descreve mais o projeto) — **não fazer sem aprovação**.

---

## Anexo A — Decisões já tomadas pelo usuário

Estas questões foram levantadas e **respondidas** antes do início da execução. O agente executor deve tratá-las como definidas e **não perguntar novamente**.

| # | Questão | Decisão |
|---|---|---|
| 1 | Como entregar rules globais ao Cursor, já que não são baseadas em arquivo? | **Gerar o local plugin** em `~/.cursor/plugins/local/ilmen-rules/`. É o único caminho documentado e automatizável. |
| 2 | Idioma das rules importadas do Antigravity (originalmente em português) | **Traduzir para inglês**, para consistência com o resto do repositório. Ver Regra de Execução nº 6 sobre preservar a força imperativa do texto. |
| 3 | A rule do RTK ainda é relevante? | **Sim.** Consolidar as variantes do Antigravity e do Claude Code em uma rule única e ativa (`always_apply: true`). |
| 4 | Suporte a Claude Desktop, que não está instalado | **Manter no `ilmen.config.json` com `enabled: false`**, para reativação fácil. Não incluir a variante macOS. |

## Anexo B — Riscos conhecidos

| Risco | Mitigação |
|---|---|
| Schema do `plugin.json` do Cursor incorreto → plugin não carrega | Regra de Execução nº 2: confirmar na doc, parar se não confirmar |
| Skill duplicada no Cursor (múltiplos roots) | Fase 4.5, teste empírico bloqueante |
| Ferramenta sobrescreve symlink ao salvar pela UI | Documentar no README; `ilmen-doctor.sh` detecta; rodar setup de novo corrige |
| `uninstall` destruir configs MCP do usuário | Fase 5.3: materializar o arquivo em vez de zerar |
| Perder conteúdo manual em `AGENTS.md`/`CLAUDE.md` | Blocos gerenciados (§3.3) + backup da Fase 0 |
| Symlink por-skill exige re-sync ao criar skill nova | Documentar; `ilmen-rules-manager` roda o sync automaticamente |
