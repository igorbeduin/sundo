---
name: ilmen-hub-first
description: Create every new skill, cross-tool rule, and MCP server in the Ilmen hub and sync it, never only in one tool's own directory.
always_apply: true
targets: [antigravity, cursor, claude-code, codex]
globs: []
---

# Ilmen Hub First

The Ilmen hub (`~/.config/ai-agents`, a symlink to the `ilmen-scaffold` git repository) is the single source of truth for global agent configuration. Anything created only inside one tool's directory is invisible to the other tools and is not backed up in git.

## Where things go

1. **New skills:** create them in `~/.config/ai-agents/ai-agents-config/skills/<skill-name>/` (with `SKILL.md`), never directly in a tool's skills folder (`~/.claude/skills/`, `~/.gemini/config/skills/`, `~/.agents/skills/`, `~/.cursor/skills/`). Use the `ilmen-skill-creator` skill when it is available. Then run `python3 ~/.config/ai-agents/ai-agents-config/skills/ilmen-linker/scripts/linker.py --only=skills`.
2. **Global behavioral rules:** when the user states a preference meant for every tool or every project (signals: "always", "from now on", "in every project", "padrão", "sempre"), write it as a canonical rule in `~/.config/ai-agents/ai-agents-config/rules/<slug>.md` (format: see `ilmen-rules-manager`), in English, then run the linker with `--only=rules`. Never hand-edit the generated `ILMEN:BEGIN`/`ILMEN:END` blocks, Cursor `.mdc` files, or `~/.agents/rules/`.
3. **MCP servers:** add or change them in `~/.config/ai-agents/ai-agents-config/mcp_config.json` (secret values only in the gitignored `mcp_config.local.json`), then run the linker with `--only=mcp`. Never edit a tool's MCP file directly (for example `~/.gemini/config/mcp_config.json` or `~/.cursor/mcp.json`): it is a symlink to a generated file, and the next sync discards the edit.
4. **After any of the above:** run `~/.config/ai-agents/ilmen-doctor.sh` and confirm it passes, then commit the change in the hub repository on a branch and open a pull request.

## What stays out of the hub

- Project-specific instructions (a repository's own `CLAUDE.md`, `AGENTS.md`, or project rules).
- Facts about ongoing work or a single project, which belong in the tool's memory or the project itself.
- Third-party skills installed by an external installer, and tool-managed folders such as `~/.claude/skills/synced/` and `~/.cursor/skills-cursor/`.
- Tool-specific settings with no cross-tool equivalent (permissions, hooks, keybindings).

If a skill or rule was already created in a tool's own folder, move it into the hub and run the linker; the linker replaces the original with a symlink and backs it up to `~/.ilmen-backups/`.
