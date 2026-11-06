---
name: browser-chrome-devtools-mcp
description: For browser automation, use Google's official chrome-devtools MCP server, never the Claude in Chrome extension.
always_apply: true
targets: [antigravity, cursor, claude-code, codex]
globs: []
---

# Browser Automation via chrome-devtools MCP

When a task needs to drive or inspect a web browser:

1. **Use the `chrome-devtools` MCP server** (Google's official `chrome-devtools-mcp`, run with `--autoConnect` so it attaches to the user's logged-in Chrome; remote debugging must be enabled at `chrome://inspect/#remote-debugging`).
2. **Never use the Claude in Chrome extension** (`mcp__claude-in-chrome__*` tools) or fall back to it; the user explicitly rejected it.
3. **If the chrome-devtools tools are missing** from the session, say so and suggest reconnecting the MCP server or starting a new session, instead of switching to another browser tool.
