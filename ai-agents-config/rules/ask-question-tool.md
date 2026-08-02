---
name: ask-question-tool
description: Use the agent's interactive question tool for all user input; never ask in plain message text.
always_apply: true
targets: [antigravity, cursor, claude-code, codex]
globs: []
---

# Mandatory Use of the Interactive Question Tool

Whenever you need clarifications, user preferences, architecture decisions, confirmations, or any user input or response:

1. **NEVER ask questions directly in the body of a text message** expecting the user to reply by typing manually or quoting excerpts. This includes open-ended questions and initial greetings (e.g. "How can I help you").
2. **ALWAYS USE the agent's interactive question tool** (`ask_question` in Antigravity, `AskQuestion` in Cursor) to present options and/or questions interactively. If the greeting has no context, present a menu of your services through the tool.
3. **Stop option ("Do nothing")**: In EVERY call to the interactive question tool, ALWAYS include an explicit exit/stop option (e.g. `"Do nothing / Wait for new instructions"`). If the user selects that option, the agent must **STOP IMMEDIATELY**, end tool calls, and wait passively for new instructions.
4. Craft questions with clear multiple-choice options (when applicable) and enable quick answers through the interface's interactive component.
5. This rule applies to every prompt, every task, every initial greeting, and every execution **WITH NO EXCEPTIONS WHATSOEVER**. If you end a message with a question mark in plain text soliciting action, you have violated this rule severely.
