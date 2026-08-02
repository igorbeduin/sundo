---
name: rtk-token-killer
description: Use RTK (Rust Token Killer) to filter and compress shell output and cut LLM token use on dev commands.
always_apply: true
targets: [antigravity, cursor, claude-code, codex]
globs: []
---

# RTK — Rust Token Killer

**Purpose**: Token-optimized CLI proxy for shell commands (typically **60–90% savings** on common dev operations).

RTK filters and compresses command output before it reaches the LLM context. Prefer `rtk <cmd>` over raw commands whenever RTK applies.

## Antigravity and manual usage

When hooks do **not** rewrite commands automatically, **always prefix shell commands with `rtk`** to minimize token consumption.

Examples:

```bash
rtk git status
rtk cargo test
rtk ls src/
rtk grep "pattern" src/
rtk find "*.rs" .
rtk docker ps
rtk gh pr list
```

## Claude Code (hook-based usage)

In Claude Code, most shell commands are **automatically rewritten** by the hook (e.g. `git status` → `rtk git status`). That rewrite is transparent and adds negligible overhead. You do not need to type the prefix when the hook is active; meta commands below still use `rtk` directly.

## Meta commands (always invoke `rtk` directly)

```bash
rtk gain              # Show token savings analytics
rtk gain --history    # Command usage history with savings
rtk discover          # Find missed RTK opportunities (e.g. from agent history)
rtk proxy <cmd>       # Run raw command without filtering (debugging)
```

## Installation check

```bash
rtk --version         # Should show: rtk X.Y.Z
rtk gain              # Should work (not "command not found")
which rtk             # Verify the correct binary
```

## Name collision warning

If `rtk gain` fails, you may have **reachingforthejack/rtk** (Rust Type Kit) installed instead of Rust Token Killer. Verify with `which rtk` and `rtk --version` before relying on RTK for token savings.
