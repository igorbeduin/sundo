---
name: times-in-local-brt
description: Tell the user times in their local time (Brasília, UTC−3), not UTC.
always_apply: true
targets: [antigravity, cursor, claude-code, codex]
globs: []
---

# Times in Local Time (BRT)

The user lives in Brasília time (BRT, UTC−3).

1. **Chat replies:** give clock times in local time (e.g. "19:25"), converting from UTC by subtracting 3 hours.
2. **Where UTC is the convention:** keep UTC in logs, API fields, cron expressions, GitHub timestamps, and issue or PR bodies; when relaying such a time in chat, add the local equivalent.
3. **Ambiguity:** if a time's zone is unclear, say which zone you are using.
