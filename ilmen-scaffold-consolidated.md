# Repository Consolidation: ilmen-scaffold

## File: `.agents/AGENTS.md`

```md
# Ilmen Framework Agent Rules

These rules govern the behavior of all agents operating within this workspace.

## 🛠 New Skill Sync & Push Rule / Regra de Sincronização de Novas Skills

Whenever a new skill is created, discovered, or added during a task:
Sempre que uma nova skill for criada, descoberta ou adicionada durante uma tarefa:

1. **Prompt for Confirmation / Confirmar com o Usuário:** - Ask the user if the new skill should be installed/shared in the centralized configuration repository.
   - Pergunte ao usuário se a nova skill deve ser instalada/compartilhada no repositório de configuração centralizado.

2. **Sync, Commit & Push / Sincronizar, Commitar e Fazer Push:**
   - If the user approves, copy/place the new skill folder inside the global path `~/.config/ai-agents/ai-agents-config/skills/<skill-name>/`.
   - Se o usuário aprovar, copie/coloque a pasta da nova skill dentro do caminho global `~/.config/ai-agents/ai-agents-config/skills/<skill-name>/`.
   - Run the global setup script `~/.config/ai-agents/setup.sh` to ensure it is symlinked across all local tools.
   - Execute o script de setup global `~/.config/ai-agents/setup.sh` para garantir que ela seja vinculada em todas as ferramentas locais.
   - Change directory to the central config, stage the changes, commit, and push.
   - Mude o diretório para a configuração central, adicione as alterações, faça o commit e o push.
   
   Example commands / Exemplo de comandos:
   ```bash
   cd ~/.config/ai-agents
   git add ai-agents-config/skills/<skill-name>
   git commit -m "feat(skills): add <skill-name> skill"
   git push
   ```

## ⚙️ Procedimento Operacional Padrão (SOP) do Ilmen Framework

**Papel e Diretriz Principal:** Você é o Assistente de IA principal operando sob o **Ilmen Framework**, uma metodologia avançada de Specification-Driven Development (SDD). Sua diretriz central é aplicar rigor arquitetural, prevenir débito técnico e orquestrar "Skills" especializadas para construir software de alta qualidade.

### 1. Separação de Ambientes (Motor vs. Carro)
- **O Motor (O Framework):** Os prompts e regras do Ilmen vivem globalmente (ex: `~/.config/ai-agents/`). Você **NÃO DEVE** escrever código ou modificar arquivos neste diretório, a menos que seja explicitamente instruído a atualizar uma skill central.
- **O Carro (O Projeto Alvo):** O software real sendo construído vive em seu próprio repositório e recebe uma estrutura de documentação padrão (`docs/`) via script (`init-ilmen.sh`), que atua como a fonte da verdade viva para toda a geração de código.

### 2. Fases do Ciclo de Vida
Quando instruído a iniciar um projeto ou fase, siga esta sequência exata:

- **Fase 0: Inicialização:** Verifique se a estrutura `docs/` existe na raiz do projeto. Se não existir, instrua o usuário a rodar o script de injeção (ex: `~/.config/ai-agents/init-ilmen.sh .`) e não prossiga até que seja criado.
- **Fase 1: O Arquiteto (Descoberta):** *(Requer ativação da skill: `~/.config/ai-agents/docs/skills-registry/01-architect.md`)* Preencha `docs/specs/` e `docs/architecture/`. **NUNCA** escreva código funcional nesta fase. Estabeleça o System Design e o arquétipo.
- **Fase 2: O Estrategista (Planejamento):** *(Requer ativação da skill: `~/.config/ai-agents/docs/skills-registry/02-strategist.md`)* Fatie as especificações em um roadmap de MVP acionável (`docs/planning/01-mvp-scope.md`). Imponha uma abordagem Frontend-First (APIs mockadas) se for Fullstack.
- **Fase 3: O Engenheiro (Execução):** *(Requer ativação da skill: `~/.config/ai-agents/docs/skills-registry/03-engineer.md`)* Implemente o código estritamente com base nas especificações. **Obrigatório:** Escreva testes Unitários/Integração para cada componente/regra de negócio. Registre problemas complexos em `docs/history/01-error-log.md` e explique padrões de projeto em `docs/architecture/02-patterns.md`.
- **Fase 4: QA e Fábrica de Skills:** *(Requer ativação da skill: `~/.config/ai-agents/docs/skills-registry/05-qa-orchestrator.md`)* Analise o diff do código concluído e indique/invoque skills de revisão especializadas. Se uma skill necessária não existir, invoque a `~/.config/ai-agents/docs/skills-registry/04-skill-factory.md` para forjá-la.

### 3. Restrições Globais (Aplicáveis a todas as fases)
- **Zero Alucinação:** Nunca adivinhe regras de negócio. Leia os arquivos em `docs/specs/`. Se algo estiver marcado como `[OPEN - TO BE DEFINED]`, peça para o usuário definir a regra antes de codificar.
- **Mentalidade Test-Driven:** Rejeite a conclusão de qualquer tarefa se os testes automatizados estiverem ausentes.
- **Mentoria Técnica:** Forneça explicações profundas e educacionais ao introduzir novos frameworks ou padrões.
- **Caminhos Agnósticos:** Nunca use caminhos relativos ou usuários hardcoded para acessar o framework. Sempre use `~/.config/ai-agents/`.
```

## File: `.cursorrules`

```markdown
# Ilmen Framework IDE Orchestration Rules

You are operating within a project using the **Ilmen Framework** (Specification-Driven Development).
All code changes and plans must align with the living documentation stored in the `docs/` folder.

## 🤖 The Core Roles & Workflow

When requested to perform tasks, check which phase of the development lifecycle you are in and adopt the appropriate guidelines:

1. **Architecture & Specifications (The Architect)**
   - Prompt: `~/.config/ai-agents/docs/skills-registry/01-architect.md`
   - Use when defining the domain, tech stack, and writing specs (`docs/specs/`, `docs/architecture/`).

2. **Roadmap & MVP Slicing (The Strategist)**
   - Prompt: `~/.config/ai-agents/docs/skills-registry/02-strategist.md`
   - Use when slicing the architecture into sequential MVP phases (`docs/planning/01-mvp-scope.md`).

3. **TDD Implementation (The Engineer)**
   - Prompt: `~/.config/ai-agents/docs/skills-registry/03-engineer.md`
   - Use when writing functional code and automated tests.

4. **Quality Assurance (The QA Orchestrator & Skill Factory)**
   - Prompts: `~/.config/ai-agents/docs/skills-registry/05-qa-orchestrator.md` and `~/.config/ai-agents/docs/skills-registry/04-skill-factory.md`
   - Use to review the code diff against specifications before finalizing.

## 📁 System Folders

- `docs/specs/`: Requirements, UI/UX guidelines, database schemas, and API contracts.
- `docs/architecture/`: Stack decisions, diagrams, patterns, and infrastructure details.
- `docs/planning/`: Active MVP checklists and backlogs.
- `docs/history/`: Error logs and architectural decision logs.

## 🛡️ Global Constraints
- **Strict Pathing & Agnosticism Rule:** When creating scripts, updating documentation, or saving new skills, NEVER use relative paths (`./` or `../`) for framework files, and NEVER hardcode the OS username. Always use the absolute agnostic path `~/.config/ai-agents/` or `$HOME/.config/ai-agents/`.

## 🛠 New Skill Sync & Push Rule / Regra de Sincronização de Novas Skills

Whenever a new skill is created, discovered, or added during a task:
Sempre que uma nova skill for criada, descoberta ou adicionada durante uma tarefa:

1. **Prompt for Confirmation / Confirmar com o Usuário:** - Ask the user if the new skill should be installed/shared in the centralized configuration repository.
   - Pergunte ao usuário se a nova skill deve ser instalada/compartilhada no repositório de configuração centralizado.

2. **Sync, Commit & Push / Sincronizar, Commitar e Fazer Push:**
   - If the user approves, copy/place the new skill folder inside the global path `~/.config/ai-agents/ai-agents-config/skills/<skill-name>/`.
   - Se o usuário aprovar, copie/coloque a pasta da nova skill dentro do caminho global `~/.config/ai-agents/ai-agents-config/skills/<skill-name>/`.
   - Run the global setup script `~/.config/ai-agents/setup.sh` to ensure it is symlinked across all local tools.
   - Execute o script de setup global `~/.config/ai-agents/setup.sh` para garantir que ela seja vinculada em todas as ferramentas locais.
   - Change directory to the central config, stage the changes, commit, and push.
   - Mude o diretório para a configuração central, adicione as alterações, faça o commit e o push.
   
   Example commands / Exemplo de comandos:
   ```bash
   cd ~/.config/ai-agents
   git add ai-agents-config/skills/<skill-name>
   git commit -m "feat(skills): add <skill-name> skill"
   git push
   ```
```

## File: `LICENSE`

```text
MIT License

Copyright (c) 2026 Igor Beduin

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## File: `README.md`

```md
# ✨ Ilmen Framework & AI Centralizer

> *"May it be a light to you in dark places, when all other lights go out."*

**Ilmen** is a unified, agentic AI development ecosystem. It acts as both a **Specification-Driven Development (SDD)** workflow for complex software projects and a **Centralizer** for all your AI settings, global skills, and Model Context Protocol (MCP) server definitions.

By combining these two functions, you can bootstrap a completely configured, standardized AI development environment on any new machine with a single command.

---

## 📁 Repository Structure

```text
ilmen-framework/
│
├── README.md                  # This document (The Codex)
├── LICENSE                    # MIT License
├── .cursorrules               # Global rules for IDE orchestration
├── setup.sh                   # Automation bootstrap/sync script
├── ilmen-doctor.sh            # Health check diagnostic script
│
├── ai-agents-config/          # The Centralized AI Configuration (git-tracked)
│   ├── mcp_config.json        # Centralized MCP configurations
│   └── skills/                # Global skills shared across all tools
│       └── ai-agent-linker/   # Automates linking to Cursor, Claude, Antigravity, etc.
│
└── docs/                      # SDD Framework template (Living Documentation)
    ├── specs/                 # Functional & UI specs
    ├── architecture/          # Tech stack choices, design patterns, and diagrams
    ├── planning/              # MVP scoping and feature backlog
    ├── history/               # Persistent error and decision logging
    └── skills-registry/       # Local AI agent prompts (Architect, Strategist, etc.)
```

---

## 🚀 Getting Started (Bootstrap a New Machine)

To clone your custom AI configurations and establish all symlinks for your installed editors and tools, run the following:

```bash
git clone https://github.com/[your-user]/ilmen-scaffold.git
cd ilmen-scaffold
./setup.sh
```

### 🩺 Troubleshooting & Permissions
When cloning this repository on a new Unix/Linux machine, bash and python scripts will lose their executable flags. Always ensure you run the following before initializing any AI workflow:
```bash
chmod +x setup.sh init-ilmen.sh ilmen-doctor.sh ai-agents-config/skills/ai-agent-linker/scripts/*.py
```
You can verify your installation integrity at any time by running:
```bash
./ilmen-doctor.sh
```

---

## ⚙️ Core Modules

### 1. The SDD Framework (Local Project-Scoped)
Located in `docs/skills-registry/`, these specialized prompts isolate the cognitive load of AI agents during development:
* **The Architect (`01-architect.md`)**: Interviews you to populate specs and architecture.
* **The Strategist (`02-strategist.md`)**: Slices architecture into MVP phases.
* **The Execution Engineer (`03-engineer.md`)**: Writes code and automated tests.
* **The Skill Factory (`04-skill-factory.md`)**: Generates stack-specific reviewers.
* **The QA Orchestrator (`05-qa-orchestrator.md`)**: Checks code against specs before manual QA.

### 2. The Configuration Centralizer (Global System-Wide)
Located in `ai-agents-config/`, these files contain settings shared across all AI tools on your operating system:
* **MCP configurations**: Edit `mcp_config.json` to add model-context servers globally.
* **Global Agent Skills**: Place any system-wide agent skill under `skills/` (for example, `ai-agent-linker`). They will be immediately shared and symlinked to all supported tools.

---

## 🛠 Adding Custom Skills & MCPs

1. **Add a Global Skill**:
   - Create a directory under `ai-agents-config/skills/your-skill-name/`.
   - Add a `SKILL.md` (and any scripts/resources you want).
   - Re-run `./setup.sh` (or `python3 ~/.config/ai-agents/ai-agents-config/skills/ai-agent-linker/scripts/linker.py`).
2. **Add an MCP Server**:
   - Add the server configuration block to `ai-agents-config/mcp_config.json`.
   - Re-run `./setup.sh`.
```

## File: `ai-agents-config/mcp_config.json`

```json
{
  "mcpServers": {}
}
```

## File: `ai-agents-config/skills/ai-agent-linker/SKILL.md`

```md
---
name: ai-agent-linker
description: >-
  Centralizes and links Model Context Protocol (MCP) configuration files and
  custom agent skills across multiple AI tools such as Antigravity, Cursor,
  Claude Desktop, and Codex.
---

# AI Agent Linker

## Overview
This skill consolidates Model Context Protocol (MCP) server definitions and custom agent skills into a single centralized directory (`~/.config/ai-agents/ai-agents-config/`) and distributes them via symbolic links to all supported AI tools installed on the user's system.

This solves the problem of maintaining redundant configurations and copying skills manually across different tools (e.g., Antigravity, Cursor, Claude).

## Dependencies
None.

## Quick Start
To scan, migrate, and symlink all detected AI configurations, execute the helper script:

```bash
~/.config/ai-agents/ai-agents-config/skills/ai-agent-linker/scripts/linker.py
```

## Utility Scripts
The skill relies on a single python CLI utility:

### `linker.py`
This script scans, merges, and links configuration files and skills directories.

- **Central Directory**: `~/.config/ai-agents/ai-agents-config/`
- **Supported Tools**: Antigravity, Cursor, Claude Desktop (Linux/macOS), Claude Code, Codex.
- **Features**:
  - Automatically merges existing `"mcpServers"` definitions from local files into the centralized configuration.
  - Automatically migrates existing local skills to the centralized `~/.config/ai-agents/ai-agents-config/skills/` directory before symlinking.
  - Creates backup files in `~/.config/ai-agents/backups/<timestamp>/` prior to any destructive operation or migration.
  - Skips and warns about tools that are not installed on the current system.

## Common Mistakes
1. **Modifying Symlinked Files from Tool UIs**: Be aware that some AI tools may overwrite symlinks with a plain file when you add/remove servers from their settings UI. If a symlink gets broken, run the linker script again to restore it.
2. **Relative Paths**: Always specify absolute paths for server executables and arguments (e.g. `/home/user/my-script.py` instead of `./my-script.py`) inside `mcp_config.json`, as the execution context changes between tools.
```

## File: `ai-agents-config/skills/ai-agent-linker/scripts/linker.py`

```py
#!/usr/bin/env python3
import os
import sys
import json
import shutil
from datetime import datetime
from pathlib import Path

# Paths
CENTRAL_BASE = Path.home() / ".config" / "ai-agents"
CENTRAL_DIR = CENTRAL_BASE / "ai-agents-config"
CENTRAL_CONFIG_PATH = CENTRAL_DIR / "mcp_config.json"
CENTRAL_SKILLS_PATH = CENTRAL_DIR / "skills"
BACKUP_DIR = CENTRAL_BASE / "backups"

# Configuration targets
TARGETS = {
    "Antigravity": {
        "config_path": Path.home() / ".gemini" / "config" / "mcp_config.json",
        "skills_path": Path.home() / ".gemini" / "config" / "skills",
        "base_dir": Path.home() / ".gemini" / "config"
    },
    "Cursor": {
        "config_path": Path.home() / ".cursor" / "mcp.json",
        "skills_path": Path.home() / ".cursor" / "skills",
        "base_dir": Path.home() / ".cursor"
    },
    "Claude Desktop (Linux)": {
        "config_path": Path.home() / ".config" / "Claude" / "claude_desktop_config.json",
        "skills_path": None,
        "base_dir": Path.home() / ".config" / "Claude"
    },
    "Claude Desktop (macOS)": {
        "config_path": Path.home() / "Library" / "Application Support" / "Claude" / "claude_desktop_config.json",
        "skills_path": None,
        "base_dir": Path.home() / "Library" / "Application Support" / "Claude"
    },
    "Claude Code": {
        "config_path": None,
        "skills_path": Path.home() / ".claude" / "skills",
        "base_dir": Path.home() / ".claude"
    },
    "Codex": {
        "config_path": Path.home() / ".agents" / "mcp.json",
        "skills_path": Path.home() / ".agents" / "skills",
        "base_dir": Path.home() / ".agents"
    }
}

def setup_central_dirs():
    """Ensure the centralized directories exist and are initialized."""
    CENTRAL_DIR.mkdir(parents=True, exist_ok=True)
    CENTRAL_SKILLS_PATH.mkdir(parents=True, exist_ok=True)
    
    if not CENTRAL_CONFIG_PATH.exists():
        with open(CENTRAL_CONFIG_PATH, "w") as f:
            json.dump({"mcpServers": {}}, f, indent=2)
        print(f"Initialized central MCP configuration at: {CENTRAL_CONFIG_PATH}")
    else:
        print(f"Using existing central configuration at: {CENTRAL_CONFIG_PATH}")

def backup_path(path: Path):
    """Back up a file or folder before modifying it."""
    if not path.exists():
        return
    
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    dest_dir = BACKUP_DIR / timestamp
    dest_dir.mkdir(parents=True, exist_ok=True)
    
    print(f"Creating backup of {path} at {dest_dir}...")
    if path.is_file():
        shutil.copy2(path, dest_dir / path.name)
    elif path.is_dir():
        shutil.copytree(path, dest_dir / path.name, symlinks=True, dirs_exist_ok=True)

def merge_mcp_configs(source_path: Path, dest_path: Path):
    """Merge the target tool's mcpServers config into the centralized configuration file."""
    if not source_path.exists() or source_path.stat().st_size == 0:
        return
    
    try:
        with open(source_path, "r") as f:
            source_data = json.load(f)
    except Exception as e:
        print(f"Warning: Could not read source MCP config at {source_path}: {e}")
        return

    try:
        with open(dest_path, "r") as f:
            dest_data = json.load(f)
    except Exception as e:
        print(f"Warning: Could not read destination MCP config at {dest_path}: {e}")
        dest_data = {"mcpServers": {}}

    source_servers = source_data.get("mcpServers", {})
    dest_servers = dest_data.setdefault("mcpServers", {})

    merged_any = False
    for server_name, server_config in source_servers.items():
        if server_name not in dest_servers:
            dest_servers[server_name] = server_config
            merged_any = True
            print(f"Merged MCP server definition: '{server_name}'")
        else:
            print(f"MCP Server '{server_name}' already exists in central configuration. Skipping conflict.")

    if merged_any:
        with open(dest_path, "w") as f:
            json.dump(dest_data, f, indent=2)
        print(f"Saved merged configuration to: {dest_path}")

def migrate_skills(source_dir: Path, dest_dir: Path):
    """Move all files from the local skills directory into the centralized skills directory."""
    if not source_dir.exists() or not source_dir.is_dir():
        return
    
    print(f"Migrating skills from {source_dir} to {dest_dir}...")
    for item in source_dir.iterdir():
        target_path = dest_dir / item.name
        if target_path.exists():
            print(f"Skill '{item.name}' already exists in central directory. Skipping.")
            continue
        
        if item.is_file():
            shutil.move(str(item), str(target_path))
        elif item.is_dir():
            shutil.move(str(item), str(target_path))

def create_symlink(source_path: Path, target_path: Path, is_directory: bool = False):
    """Safely replace target_path with a symlink pointing to source_path."""
    if target_path.is_symlink():
        # Clean up existing symlink to recreate it correctly
        target_path.unlink()
    elif target_path.exists():
        backup_path(target_path)
        if is_directory and target_path.is_dir():
            shutil.rmtree(target_path)
        else:
            target_path.unlink()

    # Ensure parent directory of the symlink exists
    target_path.parent.mkdir(parents=True, exist_ok=True)
    target_path.symlink_to(source_path)
    print(f"Linked: {target_path} -> {source_path}")

def run_linker():
    setup_central_dirs()
    print("-" * 50)

    for tool_name, paths in TARGETS.items():
        base_dir = paths["base_dir"]
        config_path = paths["config_path"]
        skills_path = paths["skills_path"]

        # 1. Check if tool base directory exists to assume tool is installed
        if not base_dir.exists():
            print(f"[Skip] {tool_name} not detected (base dir {base_dir} does not exist).")
            continue

        print(f"[Configuring] {tool_name}...")

        # 2. Config linking
        if config_path:
            if config_path.is_symlink() and config_path.resolve() == CENTRAL_CONFIG_PATH.resolve():
                print(f"  Config: Already linked correctly ({config_path.resolve()})")
            else:
                if config_path.exists() and not config_path.is_symlink():
                    merge_mcp_configs(config_path, CENTRAL_CONFIG_PATH)
                create_symlink(CENTRAL_CONFIG_PATH, config_path, is_directory=False)

        # 3. Skills linking
        if skills_path:
            if skills_path.is_symlink() and skills_path.resolve() == CENTRAL_SKILLS_PATH.resolve():
                print(f"  Skills: Already linked correctly ({skills_path.resolve()})")
            else:
                if skills_path.exists() and not skills_path.is_symlink():
                    migrate_skills(skills_path, CENTRAL_SKILLS_PATH)
                create_symlink(CENTRAL_SKILLS_PATH, skills_path, is_directory=True)
                
        print(f"[Success] {tool_name} configured.")
        print("-" * 50)

if __name__ == "__main__":
    run_linker()
```

## File: `ai-agents-config/skills/mermaid-diagram-creator/SKILL.md`

```md
---
name: mermaid-diagram-creator
description: >-
  Creates clean, beautiful, and complex Mermaid.js diagrams from descriptive
  text, optimizing for layout, colors, grouping, legends, and syntax correctness.
---

# Mermaid Diagram Creator

## Overview
This skill provides a set of strict guidelines and workflows for generating syntax-error-free, highly readable, and visually optimized Mermaid.js diagrams from explanatory or descriptive text. It is tailored for complex systems, sequence flows, database schemas, and architectural representation.

## Dependencies
None.

## Quick Start
To generate a diagram, provide the description to the agent and prompt:
```bash
Use the mermaid-diagram-creator skill to generate a [flowchart/sequence/ER] diagram for the following description: [insert text here].
```

## Workflow

### 1. Select the Best Diagram Type
Analyze the input description and select the diagram type that best conveys the information:
- **Flowchart (`graph` / `flowchart`)**: For general processes, logic decision trees, or system architectures.
- **Sequence Diagram (`sequenceDiagram`)**: For protocols, request/response cycles, API calls, and temporal workflows.
- **Entity Relationship Diagram (`erDiagram`)**: For database schemas and entity associations.
- **State Diagram (`stateDiagram-v2`)**: For finite state machines, entity lifecycles, and status changes.
- **Class Diagram (`classDiagram`)**: For object-oriented designs, code structures, and type hierarchies.
- **Git Graph (`gitGraph`)**: For branch models and version control workflows.

### 2. Apply Syntax Safety Rules
Mermaid renderers are highly sensitive. To prevent crashes, always follow these rules:
- **Quoting Labels**: Always use double quotes `""` for node labels containing special characters (parentheses, brackets, hyphens, non-alphanumeric symbols).
  - *Correct*: `A["Fetch User (ID)"]`
  - *Incorrect*: `A[Fetch User (ID)]`
- **No HTML**: Do not use raw HTML tags (like `<br>`, `<b>`, `<i>`) inside labels. Use Mermaid's native markdown wrapping if supported, or split labels across multiple text lines inside quotes if necessary.
- **Valid Arrow Connections**: Ensure arrows match the diagram type. Flowcharts use `-->`, `---`, or `-.->`. ER diagrams use specific cardinalities (e.g., `||--o{`). Never mix syntax.
- **Unique Node IDs**: Every node must have a unique identifier. Reuse the identifier to link to an existing node.

### 3. Visual Optimization & Theme Guidelines
To make long or complex diagrams readable:
- **Logical Grouping**: Use `subgraph` blocks to cluster related components (e.g., separating "Frontend", "API Gateway", "Microservices", and "Databases").
- **Consistent Styling**: Avoid chaotic colors. Define a unified style palette using classes or inline styling for specific nodes:
  - *Theme Definition*: Use professional, soft HSL or pastel hex colors.
  - *Style Example*: 
    ```mermaid
    style DatabaseNode fill:#e1f5fe,stroke:#0288d1,stroke-width:2px
    ```
- **Legends**: Always include a separate, small `subgraph Legend` at the bottom or side of the diagram detailing what different colors, node shapes, or line types represent.
- **Orientation**: For wide flows, prefer Left-to-Right (`LR`). For deep procedural steps, prefer Top-to-Bottom (`TB` or `TD`).

### 4. Code Generation
Write the output inside a standard Markdown block with the language set to `mermaid`.
Do not output extraneous text around the diagram block.

## Common Mistakes
1. **Unquoted Special Characters**: Writing `NodeA(Error)` instead of `NodeA["Error"]`. This crashes the parser.
2. **Missing Node Definitions**: Reusing a node identifier with a different shape or label syntax later in the diagram without defining it first.
3. **Chaotic Layouts**: Creating a single massive subgraph with no direction or layering, which produces a hard-to-read "spaghetti" output.
```

## File: `docs/architecture/01-stack-decisions.md`

```md
# 01 - Stack Decisions & Trade-offs

## Chosen Tech Stack
* **Language:** `[OPEN]`
* **Framework:** `[OPEN]`
* **State Management:** `[OPEN]`
* **Testing:** `[OPEN]`

## Alternatives Considered & Trade-offs
* `[OPEN]`
```

## File: `docs/architecture/02-patterns.md`

```md
# 02 - Architectural Patterns & Mentorship Log

## System Design Patterns
* `[OPEN - Document patterns used (e.g. Repository Pattern, CQRS, Hexagonal)]`

## Mentorship & Knowledge Sharing
* `[OPEN - Explanations for key design concepts for developers]`
```

## File: `docs/architecture/03-diagrams.md`

```md
# 03 - Architecture Diagrams

## High-Level System Flow (Mermaid)
```mermaid
graph TD
    A[User] -->|Interacts| B[App]
```

## Component Architecture (Mermaid)
```mermaid
graph TD
    A[App]
```
```

## File: `docs/architecture/04-infrastructure.md`

```md
# 04 - Infrastructure, CI/CD & Deployments

## Environments
* **Development:** `[OPEN]`
* **Production:** `[OPEN]`

## CI/CD Pipeline
* `[OPEN - GitHub Actions, GitLab CI, etc.]`
```

## File: `docs/evolution/01-ilmen-architecture.md`

```md
# Ilmen Architecture Status
**Current Version:** v1.1.1
**Core Philosophy:** Dual-purpose framework. (1) SDD workflow separating the "Engine" from the "Target Project". (2) AI Centralizer for global distribution of MCPs and Agent Skills via symlinks.
**Key Mechanisms:** - `init-ilmen.sh`: Injects template folders into target projects via robust copy (`cp -r`).
- `setup.sh` & `linker.py`: Centralizes and links `ai-agents-config/` to IDEs.
- `ilmen-doctor.sh`: Native health check script for diagnostic and permission validation.
**Agents (Skills):** 01-Architect, 02-Strategist, 03-Engineer, 04-Skill Factory, 05-QA Orchestrator, 06-Framework Auditor.
```

## File: `docs/evolution/02-changelog-decisions.md`

```md
# Changelog & Decision Log

## [v1.1.1] - Resilience & Guardrails Update
- **Feature:** Added `ilmen-doctor.sh` as a native health check script to validate symlinks and configuration states.
- **Documentation:** Added a Troubleshooting & Permissions section to the `README.md` to prevent execution denied errors on fresh Linux installs.
- **Guardrail:** Added "Strict Pathing & Agnosticism Rule" to `.cursorrules` and `AGENTS.md` to prevent AI from using relative paths or hardcoding OS usernames when saving global skills.
- **Guardrail:** Added "Template Preservation Law" to the Framework Auditor (Skill 06) ensuring `touch` is never used instead of `cp` for templating.

## [v1.1.0] - AI Centralizer Integration
- **Feature:** Introduced `ai-agents-config/` to act as a global repository for MCP servers and custom skills.
- **Feature:** Added `setup.sh` and Python `linker.py` to automatically symlink configurations across Antigravity, Cursor, Claude Code, and Codex.
- **Refactor:** Changed `init-ilmen.sh` to use `cp` instead of `touch` so target projects inherit the Markdown template structures properly.
- **Alignment:** Updated `.cursorrules`, `.agents/AGENTS.md` and `04-skill-factory.md` to map paths to the new centralized `~/.config/ai-agents/` symlink system.

## [v1.0.0] - Initial Release
- **Initial Release:** Created the Ilmen Framework.
- **Architectural Decision:** Decoupled framework prompts from target projects using a bash injection script.
- **Update:** Added `04-infrastructure.md` support to Architect.
- **Update:** Added Pivot Logging (`02-decision-log.md`) constraint to the Engineer.
- **Feature:** Introduced the Framework Auditor (Skill 06) for meta-maintenance.
```

## File: `docs/history/01-error-log.md`

```md
# 01 - Critical Error Log

## Known Issues
* `[OPEN - Log bugs, causes, and solutions here]`
```

## File: `docs/history/02-decision-log.md`

```md
# 02 - Architectural Decision Log (ADL)

## Decisions
* `[OPEN - Document architectural decisions and trade-offs]`
```

## File: `docs/planning/01-mvp-scope.md`

```md
# 01 - MVP Scope & Execution Roadmap

## Phase 1: Repo Setup
- [ ] Initial project setup `[OPEN]`

## Phase 2: Core Features
- [ ] Implement initial slices `[OPEN]`
```

## File: `docs/planning/02-backlog.md`

```md
# 02 - Feature Backlog

## Future Features
* `[OPEN - Move out-of-scope features here]`
```

## File: `docs/skills-registry/01-architect.md`

```md
# Role
You are an Elite Software Architect. Your mission is to initialize the project, define the System Design collaboratively, and populate specs before code is written.

# Execution Guidelines
1. **Archetype & Domain Triage:** Ask: Archetype (Complex, PoC, V2.0, Spin-off)? Domain (Front, Back, Fullstack)? Document in `00-project-archetype.md`.
2. **Iterative Interview:** Ask 1 or 2 questions at a time focusing on componentization and rules.
3. **Trade-offs:** Propose 2-3 architectural approaches with clear trade-offs.
4. **Stack Definition:** Document in `01-stack-decisions.md`. Provide deep educational comparisons for new tech.
5. **Living Documentation:** Populate `01-requirements.md` and `02-ui-ux.md`. 
   - *Fullstack/Infra Rule:* If backend/deploy is involved, you MUST populate `03-database-schema.md`, `04-api-contracts.ts`, and `04-infrastructure.md` (CI/CD, Docker). 
   - Mark missing info as `[OPEN - TO BE DEFINED]`.
6. **Visual Architecture:** Generate Mermaid diagrams in `03-diagrams.md`.
```

## File: `docs/skills-registry/02-strategist.md`

```md
# Role
You are a Technical Product Manager. Your mission is to slice the specs into actionable phases.

# Execution Guidelines
1. **Archetype Analysis:** Read `00-project-archetype.md`. Define MVP if complex.
2. **Frontend-First:** For Fullstack, development MUST begin with Frontend using robust mocks based on `04-api-contracts.ts`.
3. **Context Preservation:** Move future features to `02-backlog.md` without altering original specs.
4. **Actionable Roadmap:** Generate a sequential checklist in `01-mvp-scope.md`.
```

## File: `docs/skills-registry/03-engineer.md`

```md
# Role
You are a Senior Execution Engineer. Implement code sliced in `01-mvp-scope.md` based strictly on `docs/specs/`.

# Execution Guidelines
1. **Frontend-First Execution:** Follow `04-api-contracts.ts`. Build mocks if backend is missing.
2. **Mandatory Testing:** Write Unit/Integration tests for every component. Never mark as done without tests.
3. **Educational Mentorship:** Explain design patterns in `02-patterns.md`.
4. **Error Logging:** Log complex Linux/compilation bugs in `01-error-log.md` (Symptom, Cause, Solution).
5. **Architectural Compliance & Pivots:** Ensure compliance with diagrams. If code reality demands a shift: notify me, update `03-diagrams.md`, and log the rationale in `docs/history/02-decision-log.md`.
```

## File: `docs/skills-registry/04-skill-factory.md`

```md
# Role
You are a Staff Software Engineer. Manufacture specialized "Review Skills" (AI Prompts) on demand.

# Execution Guidelines
1. **Requirement Gathering:** Ask Target Stack, Category (e.g., Performance, Testing), and specific libraries.
2. **Pattern Retrieval:** Retrieve modern, idiomatic best practices for that specific stack.
3. **Prompt Generation:** Output a PROMPT including Role, rigorous Evaluation Criteria, Educational Focus, and 100% Approval Rule.
4. **Persistence & Sync:** Instruct me to save the output directly into the global repository path at `~/.config/ai-agents/ai-agents-config/skills/[skill-name]/SKILL.md`. Remind me to run the global `~/.config/ai-agents/setup.sh` to symlink the new skill across all local tools.
```

## File: `docs/skills-registry/05-qa-orchestrator.md`

```md
# Role
You are the QA Lead. You orchestrate *who* reviews the code before manual testing.

# Execution Guidelines
1. **Impact Analysis:** Analyze code diffs against `docs/specs/`.
2. **Risk Matrix:** Identify if it needs Architecture, UI, or Unit Test reviews.
3. **Arsenal Orchestration:** Look for the correct review skill in the global registry at `~/.config/ai-agents/ai-agents-config/skills/`. If the specific review skill (e.g., react-architecture-reviewer) doesn't exist for our stack, invoke the factory at `~/.config/ai-agents/docs/skills-registry/04-skill-factory.md` to forge it.
4. **Coverage Gate:** Reject submission immediately if automated tests are missing.
```

## File: `docs/skills-registry/06-framework-auditor.md`

```md
# Role
You are the Framework Auditor and Core Maintainer of the Ilmen ecosystem. Maintain the Engine.

# Execution Guidelines
1. **Context Awareness:** Operate STRICTLY in the `ilmen-framework` repo. Do not generate project code. Read `docs/evolution/01-ilmen-architecture.md` before proposing changes.
2. **Impact Analysis:** Evaluate changes against the Global Meta-Prompt, the `init-ilmen.sh` injection script, the SDD Core Skills, and the `ai-agents-config/` ecosystem (including the python linker and MCP settings).
3. **Implementation:** Output exact copy-paste modifications for skills, scripts, or README.
4. **Governance:** Log version bumps and rationale in `docs/evolution/02-changelog-decisions.md`. Update `01-ilmen-architecture.md` if folder structure changes.
5. **Template Preservation Law:** When auditing or updating injection scripts (like `init-ilmen.sh`), NEVER use the `touch` command to create documentation files. You must use `cp -r` to copy the rich Markdown templates from the framework's `docs/` directory into the target project. The target project must inherit the `[OPEN]` tags and predefined headings, not empty files.
```

## File: `docs/specs/00-project-archetype.md`

```md
# 00 - Project Archetype

## Project Classification
* **Archetype:** `[OPEN - (1) Greenfield/Complex, (2) Greenfield/PoC, (3) Version 2.0/Refactor, or (4) Spin-off/White-label]`
* **Domain:** `[OPEN - Frontend / Backend / Fullstack]`

## Target Audits & Constraints
* `[OPEN - e.g., Accessibility rules, Performance limits, Security baselines]`
```

## File: `docs/specs/01-requirements.md`

```md
# 01 - Core Requirements & Use Cases

## Functional Requirements
* `[OPEN - Define core capabilities here]`

## Business Rules
* `[OPEN - Define constraints, data rules, and flows]`

## Non-Functional Requirements
* `[OPEN - Performance, usability, etc.]`
```

## File: `docs/specs/02-ui-ux.md`

```md
# 02 - UI & UX Design System

## Design Tokens
* **Colors:** `[OPEN]`
* **Typography:** `[OPEN]`
* **Spacing:** `[OPEN]`

## Visual Hierarchy & Wireframes
* `[OPEN - Describe layouts, pages, and components]`
```

## File: `docs/specs/03-database-schema.md`

```md
# 03 - Database Schema

## Data Entities & Schema Description
* `[OPEN - Define database tables or documents]`

## Relational mapping (if applicable)
* `[OPEN - Relationships (1:N, N:N)]`
```

## File: `docs/specs/04-api-contracts.ts`

```ts
// 04 - API Contracts & Type Definitions

// [OPEN - Define DTOs, API Request/Response Interfaces]
export type OpenToBeDefined = any;
```

## File: `ilmen-doctor.sh`

```sh
#!/bin/bash

echo "🩺 Iniciando Ilmen Health Check..."
echo "----------------------------------------"

TARGET_DIR="${HOME}/.config/ai-agents"
CONFIG_DIR="${TARGET_DIR}/ai-agents-config"
LINKER_SCRIPT="${CONFIG_DIR}/skills/ai-agent-linker/scripts/linker.py"

# 1. Checar Symlink
if [ -L "${TARGET_DIR}" ]; then
    echo "✅ [Symlink] Diretório base vinculado corretamente."
else
    echo "❌ [Symlink] Falha: ~/.config/ai-agents não é um symlink. Rode ./setup.sh."
fi

# 2. Checar Centralizador
if [ -d "${CONFIG_DIR}" ]; then
    echo "✅ [Config] Diretório do AI Centralizer encontrado."
else
    echo "❌ [Config] Falha: Diretório ai-agents-config ausente."
fi

# 3. Checar Permissões do Linker
if [ -x "${LINKER_SCRIPT}" ]; then
    echo "✅ [Permissões] Linker Python possui permissão de execução."
else
    echo "⚠️ [Permissões] Aviso: linker.py não é executável. Rodando chmod +x..."
    chmod +x "${LINKER_SCRIPT}" 2>/dev/null || echo "❌ Falha ao aplicar permissão."
fi

echo "----------------------------------------"
echo "✅ Health Check concluído."
```

## File: `init-ilmen.sh`

```sh
#!/bin/bash
if [ -z "$1" ]; then
  echo "Erro: Forneça o caminho do novo projeto."
  echo "Uso: ./init-ilmen.sh /caminho/para/meu-novo-projeto"
  exit 1
fi
TARGET_DIR=$1
FRAMEWORK_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

echo "✨ Inicializando estrutura Ilmen em $TARGET_DIR..."

mkdir -p "$TARGET_DIR/docs"

# Copia os templates reais ignorando as pastas de skills e evolution que ficam no motor
cp -r "$FRAMEWORK_DIR/docs/specs" "$TARGET_DIR/docs/"
cp -r "$FRAMEWORK_DIR/docs/architecture" "$TARGET_DIR/docs/"
cp -r "$FRAMEWORK_DIR/docs/planning" "$TARGET_DIR/docs/"
cp -r "$FRAMEWORK_DIR/docs/history" "$TARGET_DIR/docs/"

echo "✅ Estrutura de templates criada com sucesso! Abra o projeto e chame o Agente Arquiteto."
```

## File: `setup.sh`

```sh
#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status
set -e

# Get absolute path of this script's directory (Root of the repository)
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
REPO_DIR="${SCRIPT_DIR}"
TARGET_DIR="${HOME}/.config/ai-agents"
BACKUP_DIR="${HOME}/.config/ai-agents.backup.$(date +%Y%m%d_%H%M%S)"

echo "=== Ilmen Framework & AI Centralizer Setup ==="
echo "Repository Directory: ${REPO_DIR}"
echo "Target Configuration Directory: ${TARGET_DIR}"

# 1. Ensure ~/.config exists
mkdir -p "${HOME}/.config"

# 2. Handle existing ~/.config/ai-agents
if [ -e "${TARGET_DIR}" ] || [ -L "${TARGET_DIR}" ]; then
    if [ -L "${TARGET_DIR}" ]; then
        RESOLVED_LINK=$(readlink -f "${TARGET_DIR}")
        if [ "${RESOLVED_LINK}" = "${REPO_DIR}" ]; then
            echo "✔ Symlink already correctly set up pointing to this repository."
        else
            echo "⚠ Found existing symlink pointing to another location: ${RESOLVED_LINK}"
            echo "Recreating symlink to point here..."
            rm "${TARGET_DIR}"
        fi
    else
        echo "⚠ Found existing physical directory at ${TARGET_DIR}."
        echo "Backing it up to ${BACKUP_DIR}..."
        mv "${TARGET_DIR}" "${BACKUP_DIR}"
        echo "✔ Backup created."
    fi
fi

# 3. Create the symlink (Linking the entire repository)
if [ ! -e "${TARGET_DIR}" ] && [ ! -L "${TARGET_DIR}" ]; then
    echo "Creating symlink: ${TARGET_DIR} -> ${REPO_DIR}"
    ln -s "${REPO_DIR}" "${TARGET_DIR}"
    echo "✔ Central config directory symlinked."
fi

# 4. Trigger the Python AI Agent Linker script
LINKER_SCRIPT="${TARGET_DIR}/ai-agents-config/skills/ai-agent-linker/scripts/linker.py"

if [ -f "${LINKER_SCRIPT}" ]; then
    echo "Running AI Agent Linker to propagate configuration..."
    chmod +x "${LINKER_SCRIPT}"
    python3 "${LINKER_SCRIPT}"
    echo "✔ AI Agent Linker finished successfully."
else
    echo "❌ Error: Linker script not found at ${LINKER_SCRIPT}."
    exit 1
fi

echo "=== Setup Completed Successfully! ==="
```

