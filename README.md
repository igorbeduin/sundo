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
    ├── engineering/           # Low-Level Design (LLD), component trees and API contracts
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
* **The Tech Lead (`03-tech-lead.md`)**: Translates the roadmap into a technical implementation plan (LLD).
* **The Execution Engineer (`04-engineer.md`)**: Writes code and automated tests.
* **The Skill Factory (`05-skill-factory.md`)**: Generates stack-specific reviewers.
* **The QA Orchestrator (`06-qa-orchestrator.md`)**: Checks code against specs before manual QA.

### 2. The Configuration Centralizer (Global System-Wide)
Located in `ai-agents-config/`, these files contain settings shared across all AI tools on your operating system:
* **MCP configurations**: Edit `mcp_config.json` to add model-context servers globally.
* **Global Agent Skills**: Place any system-wide agent skill under `skills/` (for example, `ai-agent-linker`). They will be immediately shared and symlinked to all supported tools.

---

## 🧠 Architecture: Motor vs Carro (The Symlink Chain)
To understand how Ilmen magically syncs across all your AI tools (Antigravity, Cursor, Claude, etc.) without duplicating files, think of it as a **"Motor" (Engine)** and a **"Carro" (Car)**.

* **The Engine (The Global Hub):** The repository you cloned is the engine. When you run `./setup.sh`, it creates a single Symlink pointing `~/.config/ai-agents/` back to your cloned repository.
* **The Car (The Target Project):** When you start a new project, running `init-ilmen.sh` drops the "car body" (the `docs/` folder) into the local project so the agents have a place to work.

### How do IAs read these files? (The 2-Step Chain)
External AI tools are hardcoded to look for skills in their own folders (e.g., `~/.gemini/config/skills/`). They don't know about Ilmen natively.
That's why `setup.sh` runs the **AI Agent Linker**. It creates a *second* Symlink inside the AI's native folder pointing to the Hub:

`~/.gemini/config/skills/` ➔ `~/.config/ai-agents/ai-agents-config/skills/` ➔ `~/Coding/ilmen-scaffold/...`

**Why this matters:**
You **never** need to re-run the setup script just to update or create new skills. Because it's a symlink chain, any `.md` file you edit or new folder you create in your original repository is **instantly** visible to all your AI agents in real-time. You only need to run setup again if you move the original repository to a new folder, or if you install a brand-new AI IDE on your machine.

---

## 🛠 Adding Custom Skills & MCPs

1. **Add a Global Skill**:
   - Create a directory under `ai-agents-config/skills/your-skill-name/`.
   - Add a `SKILL.md` (and any scripts/resources you want).
   - Re-run `./setup.sh` (or `python3 ~/.config/ai-agents/ai-agents-config/skills/ai-agent-linker/scripts/linker.py`).
2. **Add an MCP Server**:
   - Add the server configuration block to `ai-agents-config/mcp_config.json`.
   - Re-run `./setup.sh`.