---
name: browser-chrome-devtools-mcp
description: Prefer each agent's built-in browser when available; fall back to Google's official chrome-devtools MCP server (or use it when logged-in Chrome sessions/DevTools profiling are needed), never the Claude in Chrome extension.
always_apply: true
targets: [antigravity, cursor, claude-code, codex]
globs: []
---

# Browser Automation: Built-in Browser First, chrome-devtools MCP Fallback

When a task needs to drive or inspect a web browser:

1. **Prefer the tool's own built-in browser** whenever the current agent/host provides one natively (for example, Antigravity App's built-in `browser` subagent, or another IDE/agent's embedded browser).
2. **Use the `chrome-devtools` MCP server** (Google's official `chrome-devtools-mcp`, run with `--autoConnect` so it attaches to the user's logged-in Chrome; remote debugging must be enabled at `chrome://inspect/#remote-debugging`) when:
   - the current agent or environment does **not** have a native built-in browser (e.g., CLI, IDE without an embedded browser, Claude Code, Codex, or Cursor when no native browser tool is available), **or**
   - the task explicitly needs the user's existing logged-in Chrome session/profile or Chrome DevTools profiling (performance traces, Lighthouse audits, heap snapshots).
3. **Never use the Claude in Chrome extension** (`mcp__claude-in-chrome__*` tools) or fall back to it; the user explicitly rejected it.
4. **If neither a built-in browser nor `chrome-devtools` MCP tools are available** in the session, say so and suggest reconnecting the `chrome-devtools` MCP server or starting a new session, instead of switching to an external browser extension.
