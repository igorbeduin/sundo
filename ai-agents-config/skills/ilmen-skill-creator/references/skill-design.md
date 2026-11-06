# Skill design reference

Load this file when forging a non-trivial skill, mapping a Gemini Gem, or running a final quality pass.

## Gemini Gem → Agent Skill map

| Gemini Gem idea | Skill field / section |
| --- | --- |
| Gem name | directory + `name` |
| Instructions | body (`Workflow`, guardrails) |
| When to use | `description` triggers |
| Custom knowledge / files | `references/`, templates, or linked docs |
| Desired personality | short tone note in Overview (keep light) |

Prompt if the user thinks in Gems: *What should this Gem be world-class at, and which phrases should wake it up?*

## Recommended `SKILL.md` body

Prefer lean sections:

1. **Overview** — job + non-goals
2. **Dependencies** — tools/CLIs/scripts or `None`
3. **Quick Start** — example invocation prompt
4. **Workflow** — numbered executable steps
5. **Output contract** — paths and deliverable format (when useful)
6. **Guardrails / Common Mistakes**
7. **Scope** — in vs out

Optional: **Utility Scripts**, **Templates**, short **Quality checklist**.

## Progressive disclosure

Agents load `name`/`description` for every skill, the full `SKILL.md` when activated, and `scripts/` / `references/` / `assets/` only when needed.

- Keep `SKILL.md` focused (well under ~500 lines; prefer much shorter).
- Move long templates, examples, and domain notes into `references/` and link them from the workflow (“read `references/….md` when…”).
- Put deterministic automation in `scripts/`; document flags in the skill body.
- Keep references one level deep from the skill root when possible.

## Description style

Write `description` in **third person**, with **what** + **when**, and concrete trigger phrases:

```yaml
description: >-
  Creates migration review checklists for Postgres schema changes. Use when
  the user asks to review a migration, alter table SQL, or expand/contract DDL.
```

Avoid first person (“I help…”) and vague lines (“Helps with coding”).

## Optional frontmatter

**Portable (Agent Skills spec):** `license`, `compatibility`, `metadata`, `allowed-tools` (experimental).

**Cursor-oriented (ignored or best-effort elsewhere):**

| Field | Use when |
| --- | --- |
| `paths` | Skill should surface only while working on matching globs |
| `disable-model-invocation: true` | Manual `/skill-name` only; do not auto-select from context |

Do not require Cursor-only fields for hub-wide Ilmen skills unless the user asks for them.

## Quality checklist

- [ ] `name` matches directory (kebab-case, ≤64 chars, no leading/trailing/`--` hyphens)
- [ ] `description` is third person, ≤1024 chars, includes what + when
- [ ] Overview states non-goals / out of scope
- [ ] Workflow is numbered and executable
- [ ] Heavy detail lives in `references/` or `scripts/`, not a bloated `SKILL.md`
- [ ] Paths use Ilmen canonical locations (no hardcoded `/home/<user>/…`)
- [ ] Always-on policy was routed to a **rule** instead when appropriate
- [ ] Linker run after **new** or **renamed** skill directory
- [ ] After **delete**, stale tool symlinks were removed (linker does not prune them)
- [ ] Doctor clean, or pre-existing failures explained
