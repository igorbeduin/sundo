---
name: ai-agent-linker
description: >-
  Centralizes and links Model Context Protocol (MCP) configuration files and
  custom agent skills across multiple AI tools such as Antigravity, Cursor,
  Claude Desktop, and Codex.
---

# AI Agent Linker

## Overview
This skill consolidates Model Context Protocol (MCP) server definitions and custom agent skills into a single centralized directory (`~/.config/ai-agents/ai-agents-config/`) and distributes them via symbolic links to all supported AI tools installed on the user's system.

This solves the problem of maintaining redundant configurations and copying skills manually across different tools (e.g., Antigravity, Cursor, Claude).

## Dependencies
None.

## Quick Start
To scan, migrate, and symlink all detected AI configurations, execute the helper script:

```bash
~/.config/ai-agents/ai-agents-config/skills/ai-agent-linker/scripts/linker.py
```

## Utility Scripts
The skill relies on a single python CLI utility:

### `linker.py`
This script scans, merges, and links configuration files and skills directories.

- **Central Directory**: `~/.config/ai-agents/ai-agents-config/`
- **Supported Tools**: Antigravity, Cursor, Claude Desktop (Linux/macOS), Claude Code, Codex.
- **Features**:
  - Automatically merges existing `"mcpServers"` definitions from local files into the centralized configuration.
  - Automatically migrates existing local skills to the centralized `~/.config/ai-agents/ai-agents-config/skills/` directory before symlinking.
  - Creates backup files in `~/.config/ai-agents/backups/<timestamp>/` prior to any destructive operation or migration.
  - Skips and warns about tools that are not installed on the current system.

## Common Mistakes
1. **Modifying Symlinked Files from Tool UIs**: Be aware that some AI tools may overwrite symlinks with a plain file when you add/remove servers from their settings UI. If a symlink gets broken, run the linker script again to restore it.
2. **Relative Paths**: Always specify absolute paths for server executables and arguments (e.g. `/home/user/my-script.py` instead of `./my-script.py`) inside `mcp_config.json`, as the execution context changes between tools.
