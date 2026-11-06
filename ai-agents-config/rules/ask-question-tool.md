---
name: ask-question-tool
description: Use the interactive question tool only when genuine user decisions or inputs are needed; never ask in plain text, never close a turn with open questions after a recommendation, and never force unnecessary prompts.
always_apply: true
targets: [antigravity, cursor, claude-code, codex]
globs: []
---

# Interactive Question Tool Guidelines

Use the interactive question tool (`ask_question` in Antigravity, `AskQuestion` in Cursor, `AskUserQuestion` in Claude Code) strictly when user input, decisions, or disambiguation are genuinely required.

## When NOT to Use Interactive Questions
1. **No forced greetings or menus:** DO NOT force greeting menus, service lists, or unsolicited questions when starting a conversation or when greeting the user.
2. **Self-contained tasks and informational responses:** If the user's instructions are clear, or when providing purely informational answers, status updates, or task completions, proceed directly without forcing interactive questions.
3. **Normal day-to-day conversation:** Do not disrupt regular conversation flow unless explicit user input or branching decisions are truly needed.

## When Genuine Input or Decisions Are Required
When you genuinely require clarifications, architectural decisions, branching path choices, confirmations, or approvals where manual typing would be burdensome:

1. **NEVER ask in plain text:** Do NOT ask questions directly in the text body expecting the user to type out manual responses or quote options. Forbidden closings include "Want me to…?", "Which do you prefer?", "Tell me if…", or listing numbered decisions for the user to answer in chat.
2. **ALWAYS use the interactive question tool:** Present options and questions through the interactive question tool with clear, actionable multiple-choice options.
3. **After a recommendation, still ask via the tool:** If you recommend a default but still need the user to choose scope, target, format, or next step before acting, end the turn with the interactive question tool—not with an open text question.
4. **Batch related decisions:** When several choices are required before proceeding, put them in one interactive question invocation (multiple questions/options). Do not mix a partial interactive prompt with leftover plain-text questions in the same turn.
5. **Mandatory stop option ("Do nothing"):** In EVERY invocation of the interactive question tool, ALWAYS include an explicit exit/stop option (e.g. `"Do nothing / Wait for new instructions"`). If the user selects that option, the agent must **STOP IMMEDIATELY**, terminate pending actions, and wait passively for instructions.
