# Changelog & Decision Log

## [v2.0.0] — Rules & Skills Hub

- **Breaking:** Removed the Specification-Driven Development (SDD) subsystem (`docs/` agent templates, `init-ilmen.sh`, and related framework prompts). Ilmen is now solely a shared hub for rules, skills, and MCP configuration.
- **Feature:** Canonical rules in `ai-agents-config/rules/` with linker **adapters** that render native formats per tool (managed Markdown blocks, Cursor local plugin `.mdc`, Codex plain files).
- **Feature:** **Per-skill symlinks** instead of replacing entire skills directories, so tool-local skills and UI-created folders are preserved.
- **Feature:** **Data-driven** tool destinations via `ai-agents-config/ilmen.config.json`; linker renamed to `ilmen-linker` with MCP and rules sync alongside skills.
- **Feature:** Imported existing MCP server definitions and migrated Antigravity / RTK rules into the canonical rule set (English).
- **Docs:** README rewritten for the v2 hub model; troubleshooting and symlink chain documentation updated.

## [v1.2.0] - The Tech Lead Update
- **Feature:** Introduced "Phase 3: The Tech Lead" (Skill 03) to bridge the gap between Strategist and Engineer.
- **Refactor:** Shifted existing skill indexes (Engineer to 04, Skill Factory to 05, QA to 06, Auditor to 07, Maintainer to 08).
- **Refactor:** Added `docs/engineering/` template generation to `init-ilmen.sh` for Low-Level Design (LLD) storage.

## [v1.1.1] - Resilience & Guardrails Update
- **Feature:** Added `ilmen-doctor.sh` as a native health check script to validate symlinks and configuration states.
- **Documentation:** Added a Troubleshooting & Permissions section to the `README.md` to prevent execution denied errors on fresh Linux installs.
- **Guardrail:** Added "Strict Pathing & Agnosticism Rule" to `.cursorrules` and `AGENTS.md` to prevent AI from using relative paths or hardcoding OS usernames when saving global skills.
- **Guardrail:** Added "Template Preservation Law" to the Framework Auditor (Skill 06) ensuring `touch` is never used instead of `cp` for templating.

## [v1.1.0] - AI Centralizer Integration
- **Feature:** Introduced `ai-agents-config/` to act as a global repository for MCP servers and custom skills.
- **Feature:** Added `setup.sh` and Python `linker.py` to automatically symlink configurations across Antigravity, Cursor, Claude Code, and Codex.
- **Refactor:** Changed `init-ilmen.sh` to use `cp` instead of `touch` so target projects inherit the Markdown template structures properly.
- **Alignment:** Updated `.cursorrules`, `.agents/AGENTS.md` and `04-skill-factory.md` to map paths to the new centralized `~/.config/ai-agents/` symlink system.

## [v1.0.0] - Initial Release
- **Initial Release:** Created the Ilmen Framework.
- **Architectural Decision:** Decoupled framework prompts from target projects using a bash injection script.
- **Update:** Added `04-infrastructure.md` support to Architect.
- **Update:** Added Pivot Logging (`02-decision-log.md`) constraint to the Engineer.
- **Feature:** Introduced the Framework Auditor (Skill 06) for meta-maintenance.
