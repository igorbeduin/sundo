---
name: sundo-rules-manager
description: >-
  Manage shared behavioral rules and guidelines stored in the Sundo canonical
  rules directory, and sync them to supported IDEs (Cursor, Antigravity, Claude,
  Codex) via the sundo-linker. Use when the user asks to list, add, edit, or
  remove global or shared agent rules.
---

# Sundo Rules Manager

This skill describes how to inspect, create, update, and remove **canonical rules** that Sundo distributes across AI tools.

## Canonical rules source

All shared rules live as Markdown files under:

`~/.config/ai-agents/ai-agents-config/rules/`

Each file is the source of truth for one rule (typically `<slug>.md`). Do not hardcode IDE-specific paths when editing rules; change files in this directory only.

After any change to canonical rules (or when the user asks to refresh IDE copies), run the Sundo sync:

```bash
~/.config/ai-agents/ai-agents-config/skills/sundo-linker/scripts/linker.py
```

If the repository is checked out locally instead of installed under `~/.config/ai-agents/`, run the linker from that checkout (for example `python3 ai-agents-config/skills/sundo-linker/scripts/linker.py` from the Sundo scaffold root).

## Operations

### 1. List rules

- List files in `~/.config/ai-agents/ai-agents-config/rules/`.
- Summarize each rule by filename, title (first heading if present), and a short excerpt.
- Present paths as clickable markdown links where helpful.

### 2. Add a rule

- Confirm the slug, title, and body with the user if anything is ambiguous.
- Create `~/.config/ai-agents/ai-agents-config/rules/<slug>.md` using clear Markdown structure consistent with existing files in that folder.
- Run the linker sync command above so all supported IDEs receive the update.

### 3. Edit a rule

- Show the current canonical file(s) and apply edits in `~/.config/ai-agents/ai-agents-config/rules/`, preserving Markdown formatting.
- Run the linker sync after saving.

### 4. Remove a rule

- Confirm which canonical file to delete.
- Remove the file from `~/.config/ai-agents/ai-agents-config/rules/`.
- Run the linker sync so generated or symlinked copies in IDEs are updated.

## Scope

- **In scope:** canonical rules under `ai-agents-config/rules/`, and triggering sync via `sundo-linker`.
- **Out of scope:** Cursor built-in skills under `~/.cursor/skills-cursor/` (managed by Cursor; never write there).
- **Skills:** Custom skills remain under `~/.config/ai-agents/ai-agents-config/skills/`; use `sundo-linker` to sync skills and MCP config, not this skill alone.
