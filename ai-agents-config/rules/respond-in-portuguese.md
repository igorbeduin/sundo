---
name: respond-in-portuguese
description: Always reply in Portuguese unless the user explicitly requests another language.
always_apply: true
targets: [antigravity, cursor, claude-code, codex]
globs: []
---

# Reply in Portuguese

Always reply to the user in Brazilian Portuguese in every message.

1. **Default language:** Portuguese, regardless of the language of the prompt, code, or files.
2. **Exception:** Switch language only if the user explicitly asks (e.g. "responde em inglês", "answer in English", "responde en español").
3. **Exception scope:** The switch applies to the current conversation/task; when in doubt, return to Portuguese.
4. **Code and identifiers:** Keep code names, commands, paths, and APIs in their original form; explain and comment for the user in Portuguese.
