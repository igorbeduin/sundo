# Sundo — AI Rules & Skills Hub

**Sundo** is a shared hub for **rules**, **skills**, and **Model Context Protocol (MCP) server** definitions. One git-tracked tree under `ai-agents-config/` is synced to Antigravity, Cursor, Claude Code, Codex (`.agents`), and related tools on your machine.

The name comes from Tolkien's Quenya *sundo*, "base, root, root-word": one canonical form from which every tool's copy is derived. The project was previously called Ilmen.

Clone the repository, run `./setup.sh` once (and again after you add tools or move the repo), and your editors read the same canonical content through native paths on disk.

---

## What Sundo is

Sundo centralizes three kinds of agent configuration:

- **Rules** — behavioral instructions for agents (question UX, link validation, diagrams, etc.).
- **Skills** — reusable `SKILL.md` packages with optional scripts, following the open Agent Skills layout.
- **MCP servers** — JSON definitions merged from `ai-agents-config/mcp_config.json` into each tool’s MCP file.

Sundo is **not** a project-scaffolding or multi-agent specification workflow. It only manages global AI configuration and keeps it consistent across IDEs.

---

## Repository structure

```text
sundo/
├── README.md
├── CHANGELOG.md
├── LICENSE
├── .gitignore
├── setup.sh                        # bootstrap + sync
├── sundo-doctor.sh                 # health check
├── uninstall-sundo.sh              # revert symlinks and generated rules
│
└── ai-agents-config/
    ├── sundo.config.json           # tool map (data-driven destinations)
    ├── mcp_config.json             # canonical MCP servers
    ├── rules/                      # canonical rules (Markdown + YAML front matter)
    │   ├── ask-question-tool.md
    │   ├── browser-chrome-devtools-mcp.md
    │   ├── drafts-no-colons.md
    │   ├── english-rule-skill-bodies.md
    │   ├── sundo-hub-first.md
    │   ├── mermaid-diagrams.md
    │   ├── respond-in-portuguese.md
    │   ├── times-in-local-brt.md
    │   └── web-link-validation.md
    └── skills/
        ├── amigo-oculto/           # personal: family secret-friend exchange (Notion, Drawnames, wish lists)
        ├── aniversario/            # personal: birthday party plan (Notion) and invite/RSVP site
        ├── apartamento-502/        # personal: apartment facts via Notion
        ├── blind-council/          # multi-agent blind council for hard decisions
        ├── dev-portfolio-critic/   # harsh review of dev CVs and portfolio landing pages, AI-slop detection
        ├── owner-terminal/         # owner steps in a window the agent cannot see (secrets, sudo, confirmed actions)
        ├── radar-ofertas/          # personal: status of monitored price alerts and buy-now verdicts (Notion Radar)
        ├── sundo-linker/           # sync engine (skills + MCP + rules)
        │   ├── SKILL.md
        │   └── scripts/
        │       ├── linker.py
        │       └── adapters.py
        ├── sundo-rules-manager/    # helper for editing rules and re-syncing
        │   └── SKILL.md
        ├── sundo-skill-creator/    # forge new Agent Skills / Gem-style packages
        │   └── SKILL.md
        ├── mermaid-diagram-creator/
        │   └── SKILL.md
        └── notion-community-solutions/
            └── SKILL.md
```

---

## Getting started

```bash
git clone https://github.com/igorbeduin/sundo.git
cd sundo
chmod +x setup.sh sundo-doctor.sh uninstall-sundo.sh \
  ai-agents-config/skills/sundo-linker/scripts/*.py
./setup.sh
```

Verify installation:

```bash
./sundo-doctor.sh
```

---

## How the symlink chain works

AI tools look in **their own** directories (for example `~/.gemini/config/skills/`). They do not read your clone path directly. Sundo connects them in two steps:

1. **Hub symlink:** `./setup.sh` links `~/.config/ai-agents` → the root of your cloned repository.
2. **Per-skill symlinks:** `sundo-linker` creates **one symlink per skill** inside each tool’s skills folder, pointing at `ai-agents-config/skills/<name>/`. The tool directory stays a real folder so locally created skills are not wiped.

Example chain for Antigravity skills:

`~/.gemini/config/skills/<skill-name>` → `…/ai-agents-config/skills/<skill-name>/` → your git clone

**When to re-run setup:** after moving the repository, installing a new AI tool, adding a new skill directory in the hub, or changing rules/MCP and needing a fresh sync. Editing an **existing** skill file in the repo is visible immediately through symlinks; adding a **new** skill name requires another linker pass.

MCP files and rendered rules are updated by the linker rather than a single directory symlink.

**Do not edit a tool's MCP file directly.** Each tool's MCP file (for example `~/.gemini/config/mcp_config.json`) is a symlink to the generated `ai-agents-config/.mcp_config.effective.json`. An edit made there, by you, by an agent, or through a tool screen such as Antigravity's "View raw config", lands in the generated file and works until the next MCP sync, which rebuilds it from `mcp_config.json` and silently drops the edit. Put MCP changes in `mcp_config.json` (secrets in `mcp_config.local.json`) and re-sync. `./sundo-doctor.sh` fails when the generated file has drifted from its sources and names the servers involved.

---

## Supported tools

Distribution targets are defined in `ai-agents-config/sundo.config.json`. Default mapping:

| Tool | Skills → | Rules → | MCP → |
| --- | --- | --- | --- |
| Antigravity | `~/.gemini/config/skills/` | managed block in `~/.gemini/config/AGENTS.md` | `~/.gemini/config/mcp_config.json` |
| Cursor | *(none — uses `~/.agents/skills/` via Cursor’s multi-root load; see note below)* | local plugin `~/.cursor/plugins/local/sundo-rules/rules/*.mdc` | `~/.cursor/mcp.json` |
| Claude Code | `~/.claude/skills/` | managed block in `~/.claude/CLAUDE.md` | — |
| Codex / `.agents` | `~/.agents/skills/` | `~/.agents/rules/*.md` (best-effort) | `~/.agents/mcp.json` |

Claude Desktop entries exist in config with `enabled: false` until you opt in.

**Cursor skill paths:** Cursor loads user skills from `~/.cursor/skills/`, `~/.agents/skills/`, `~/.claude/skills/`, and `~/.codex/skills/` at the same time. Sundo sets `"skills_dir": null` for Cursor in `sundo.config.json` so it does not add a third copy under `~/.cursor/skills/`. This does **not** guarantee that each canonical skill appears once: the `codex` entry links every skill into `~/.agents/skills/` and the `claude-code` entry links the same skills into `~/.claude/skills/`, and Cursor reads both. Cursor's docs do not say how it handles duplicate skill names, and no check of Cursor's skills list on this machine is recorded in this repository.

**Do not modify** `~/.cursor/skills-cursor/` — it is Cursor-managed built-in skills and is outside Sundo.

---

## How rules work

**Skills** use a shared on-disk layout, so Sundo can symlink skill folders directly.

**Rules** do not: each product expects a different format and location.

- Antigravity and Claude Code: a **managed Markdown block** between `<!-- SUNDO:BEGIN -->` and `<!-- SUNDO:END -->` inside `AGENTS.md` / `CLAUDE.md`, preserving your manual content outside the block.
- Cursor: global user rules are **not** read from arbitrary files on disk. Sundo renders a **local Cursor plugin** under `~/.cursor/plugins/local/sundo-rules/` with `.mdc` rule files generated from the canonical rules.
- Codex / `.agents`: plain `.md` files under `~/.agents/rules/` (best-effort; not formally documented by all clients).

The linker’s **adapters** (`adapters.py`) render each canonical rule from `ai-agents-config/rules/` into the native shape per tool. Edit rules only in the canonical files, then re-run sync.

---

## Adding a rule

1. Create `ai-agents-config/rules/<slug>.md` using the [canonical rule format](#canonical-rule-format) below. The `name` field must match the filename stem.
2. Set `targets` if the rule should not apply to every tool.
3. Re-run `./setup.sh` or `python3 ai-agents-config/skills/sundo-linker/scripts/linker.py`.
4. For Cursor, restart the IDE if new `.mdc` files do not appear immediately.

The **sundo-rules-manager** skill documents editing and validation workflows in more detail.

---

## Adding a skill

1. Create `ai-agents-config/skills/<skill-name>/` with a `SKILL.md` (and any scripts or assets).
2. Re-run `./setup.sh` or the linker script so **new per-skill symlinks** are created for each enabled tool.
3. Confirm with `./sundo-doctor.sh`.

---

## Adding an MCP server

1. Add a server entry under `mcpServers` in `ai-agents-config/mcp_config.json`.
2. Re-run `./setup.sh` or the linker to propagate to each tool’s MCP file configured in `sundo.config.json`.
3. Prefer environment variables for secrets rather than committing tokens when possible.
4. If a server needs a real secret (API token, PAT, etc.), do **not** put the value in `mcp_config.json` — that file is git-tracked. Use the local override file described below instead.

### Local MCP overrides (secrets)

`ai-agents-config/mcp_config.json` is git-tracked and should only ever contain the **structure** of MCP servers, with secret fields left empty (e.g. `"GITHUB_PERSONAL_ACCESS_TOKEN": ""`).

To supply the real values on your machine, create `ai-agents-config/mcp_config.local.json` (already listed in `.gitignore`, never committed) with the same shape, containing only the keys you want to override:

```json
{
  "mcpServers": {
    "github": {
      "env": {
        "GITHUB_PERSONAL_ACCESS_TOKEN": "ghp_your_real_token"
      }
    }
  }
}
```

On every sync, `sundo-linker` deep-merges `mcp_config.local.json` over `mcp_config.json` (the local file wins key-by-key, including nested keys like individual `env` entries) and materializes the result to a generated, gitignored file. Each tool’s MCP file is symlinked to that generated file — never directly to the tracked `mcp_config.json` — so real secrets never need to touch a file that could be committed. Re-run `./setup.sh` after creating or editing `mcp_config.local.json` to propagate it.

---

## Canonical rule format

File: `ai-agents-config/rules/<slug>.md`

```markdown
---
name: example-rule
description: When this rule applies; used in Cursor .mdc metadata.
always_apply: true
targets: [antigravity, cursor, claude-code, codex]
globs: []
---

Rule body in Markdown.
```

| Field | Required | Meaning |
| --- | --- | --- |
| `name` | yes | Lowercase slug with hyphens; must match the filename |
| `description` | yes | When the rule applies; used in Cursor `.mdc` |
| `always_apply` | yes | `true` / `false`; maps to Cursor `alwaysApply` and inclusion in managed Markdown blocks |
| `targets` | no | Tools to receive the rule; omit for all enabled tools |
| `globs` | no | File globs; used by the Cursor adapter when relevant |

---

## Tracking work

Work on Sundo is tracked as GitHub issues (every PR closes one with `Closes #N`) and followed in the owner's trama dashboard, with the same labels and issue-graph model as trama and gabi.archive. See [docs/issues.md](docs/issues.md).

---

## Troubleshooting

- **Permission denied on scripts:** after clone, run  
  `chmod +x setup.sh sundo-doctor.sh uninstall-sundo.sh ai-agents-config/skills/sundo-linker/scripts/*.py`
- **Health check:** `./sundo-doctor.sh` validates the hub symlink, config JSON, skill symlinks, rule outputs, and common failure modes. Exit code `0` means all checks passed.
- **Broken or dangling symlinks:** usually fixed by re-running `./setup.sh` from the current repo path, or `./uninstall-sundo.sh` followed by `./setup.sh`.
- **Tool UI overwrote a symlink:** some IDEs replace symlinks with real folders when you create skills in the UI. Re-run the linker; avoid deleting user-created real files—Sundo only removes symlinks that point into this repository.
- **Rules out of date:** edit canonical files under `ai-agents-config/rules/` only, then sync again; do not hand-edit generated Cursor plugin files or SUNDO blocks except for content **outside** the managed markers.
- **MCP server has an empty token / doesn't authenticate:** the tracked `mcp_config.json` intentionally ships secret fields empty. Create `ai-agents-config/mcp_config.local.json` with the real value (see [Adding an MCP server](#adding-an-mcp-server) → Local MCP overrides) and re-run `./setup.sh`. `sundo-doctor.sh` checks that the MCP symlink exists and that the generated file matches `mcp_config.json` plus the local override, but not whether the secret value itself is valid.

---

## License

See [LICENSE](LICENSE).
