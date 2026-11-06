---
name: ilmen-skill-creator
description: >-
  Design and forge new Agent Skills (Gemini Gem-style reusable packages) for the
  Ilmen hub. Use when the user wants to create, draft, improve, or scaffold a
  new skill/gem — including interviewing for purpose, writing SKILL.md, optional
  scripts, and syncing via ilmen-linker.
---

# Ilmen Skill Creator

This skill describes how to design, write, refine, and remove **Agent Skills** (open `SKILL.md` packages) in the Ilmen hub. Treat a skill like a Gemini Gem: one clear job, trigger-rich discovery text, an executable workflow, and guardrails — not a vague prompt dump.

For design depth (Gem mapping, body template, progressive disclosure, optional frontmatter, quality checklist), read [`references/skill-design.md`](references/skill-design.md).

## Canonical skills source

All shared skills live under:

`~/.config/ai-agents/ai-agents-config/skills/<skill-name>/`

Each skill is a directory with a required `SKILL.md` and optional `scripts/`, `references/`, and assets.

If the repository is checked out locally instead of via the hub symlink, use that checkout’s `ai-agents-config/skills/`. Prefer the hub path when both exist.

After **creating or renaming** a skill directory, sync per-skill symlinks:

```bash
~/.config/ai-agents/ai-agents-config/skills/ilmen-linker/scripts/linker.py --only=skills
```

From a checkout: `python3 ai-agents-config/skills/ilmen-linker/scripts/linker.py --only=skills`.

Then verify with `~/.config/ai-agents/ilmen-doctor.sh` (or `./ilmen-doctor.sh` from the scaffold root).

Editing files inside an **existing** skill directory is live through symlinks; no linker pass is required unless the folder name changes.

## Skills vs rules

| Concept | Role | Ilmen location |
| --- | --- | --- |
| **Skill / Gem** | On-demand specialist; loaded when `description` matches | `skills/<name>/SKILL.md` |
| **Rule** | Always-on or targeted behavior | `rules/<slug>.md` — use **ilmen-rules-manager** |
| **MCP** | Server wiring | `mcp_config.json` — out of scope |

Do not put always-on policy in a skill when a rule fits. Never edit `~/.cursor/skills-cursor/`.

## Naming & frontmatter

- Directory name = YAML `name` = kebab-case (`a-z`, `0-9`, hyphens), max 64 chars; no leading/trailing hyphen; no `--`.
- `description` (required, max ~1024 chars): **third person**, **what** + **when**, with concrete trigger phrases.
- Optional portable fields: `license`, `compatibility`, `metadata`, `allowed-tools`.
- Optional Cursor fields (`paths`, `disable-model-invocation`): see `references/skill-design.md`; only when the user wants them.

Minimal skeleton:

```markdown
---
name: example-skill
description: >-
  Does X for Y. Use when the user asks to Z, or mentions W.
---

# Example Skill

## Overview
…

## Workflow
…

## Common Mistakes
…
```

## Design principles

1. **One job** — split unrelated specialties into separate skills.
2. **Trigger-rich description** — verbs and situations the user will say aloud.
3. **Procedural** — numbered steps an agent can execute.
4. **Progressive disclosure** — keep `SKILL.md` lean; put long templates and notes in `references/`; put automation in `scripts/` (`chmod +x` when needed).
5. **Confirm before clobber** — do not overwrite or delete an existing skill without explicit approval.
6. **Hub-aware paths** — write to the canonical skills directory; never hardcode a machine username.
7. **Language** — forge the skill body in the language the user is working in unless they ask otherwise.

## Operations

### 0. Gather requirements

Use the interactive question tool (`AskQuestion` / `ask_question`) for clarifications. Always include **"Do nothing / Wait for new instructions"**. If that tool is unavailable, ask only blocking questions and stop until answered.

Collect: purpose, triggers, slug, hub vs local-only, workflow depth, inputs/outputs, guardrails, overlap with existing skills/rules. Suggest a slug and third-person `description` before writing files. For non-trivial designs, load `references/skill-design.md`.

### 1. List skills

List the canonical skills directory. Summarize each by `name` + `description`. Refuse collisions unless the user wants an **update**.

### 2. Draft

Show the planned `SKILL.md` (full or preview) and get confirmation when the skill is non-trivial or replaces an existing one. Tiny, fully specified skills may be written after stating path and slug.

### 3. Create

1. Create `…/skills/<skill-name>/`.
2. Write lean `SKILL.md` (`name` matches folder).
3. Add `references/` and/or `scripts/` when detail or automation warrants it; link them from the workflow.
4. Run the linker with `--only=skills`.
5. Run `ilmen-doctor.sh` when available.
6. Note that tools already pointed at the hub pick up the new symlink; reload the IDE if the skill does not appear.

### 4. Improve

Edit only the canonical hub copy. Strengthen `description`, workflow, and mistakes; move bloat into `references/`. Renames require updating `name`, a linker pass, and removing the old directory only after confirmation.

### 5. Remove

1. Confirm the slug.
2. Delete the canonical skill directory (not ad-hoc IDE copies).
3. **Prune stale symlinks manually** in each tool `skills_dir` (for example under `~/.gemini/config/skills/`, `~/.claude/skills/`, `~/.agents/skills/`). `ilmen-linker` creates/refreshes links for skills that still exist; it does **not** remove orphans after a delete.
4. Do not delete real (non-symlink) skills that exist only inside a tool directory unless the user explicitly asks.

## Scope

- **In scope:** create, draft, refine, and remove Agent Skills under Ilmen `ai-agents-config/skills/`; optional local-only folders when the user opts out of the hub; sync via `ilmen-linker`.
- **Out of scope:** canonical rules (`ilmen-rules-manager`); MCP entries; Cursor built-ins under `~/.cursor/skills-cursor/`; the removed SDD multi-agent lifecycle.

## Common Mistakes

1. **Weak description** — vague lines are never selected; use concrete triggers in third person.
2. **Skill that should be a rule** — always-on etiquette belongs in `rules/`.
3. **Skipping linker after a new or renamed folder** — content edits to an existing skill are live; new names are not.
4. **Assuming linker deletes orphans** — after remove, prune tool symlinks yourself.
5. **Tool UI folder as source of truth** — the hub is canonical.
6. **Name ≠ folder** or overbuilding with scripts/registries/numeric `XX-` prefixes when unnecessary.
