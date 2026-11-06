---
name: english-rule-skill-bodies
description: Write all canonical rule and skill bodies in English; chat reply language is separate.
always_apply: true
targets: [antigravity, cursor, claude-code, codex]
globs: []
---

# English for Rule and Skill Bodies

When creating or editing **canonical rules** (`ai-agents-config/rules/`) or **agent skills** (`SKILL.md` and related skill docs under `ai-agents-config/skills/`):

1. **Always write the body in English** — headings, instructions, rationale, examples prose, and procedural steps.
2. **Frontmatter in English:** `name`, `description`, and other metadata fields must also be in English.
3. **Chat language is out of scope:** User-facing chat replies follow the separate reply-language rule (e.g. Portuguese unless the user explicitly requests another language). Do not use that chat preference as the language for rule or skill bodies.
4. **Keep technical tokens unchanged:** Do not translate code identifiers, CLI flags, paths, API names, tool names, or quoted strings that must remain exact for correctness.
5. **When editing non-English content:** If you change a rule or skill whose body is not in English, rewrite or translate that body to English as part of the same change.
