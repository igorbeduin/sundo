# Changelog & Decision Log

## [Unreleased] — Post-migration audit remediation

- **Removal (rule):** RTK (Rust Token Killer, the `rtk` shell proxy) was uninstalled on 2026-11-13 and the canonical rule `rtk-token-killer` was deleted, together with its mentions in `README.md` and the `gabi-archive` and `trama` skills (PR #33; sibling PRs gabi.archive#454, trama#300, alfred#59). The tool hooks (`rtk hook claude`, `rtk hook cursor`) were removed with `rtk init -g --uninstall`. Run commands directly and judge checks by their exit code. The v2.0.0 entry below keeps its original wording.
- **Breaking (rename):** skill `secrets-via-terminal` → **`owner-terminal`**. It now covers every step the owner runs in a terminal window the agent cannot see, not only secrets: password prompts (`sudo`, logins) with the result reported back through an exit file (`scripts/run-owner-step.sh`), diagnose-repair-retry of a broken machine step, and owner-confirmed actions (typed `sim`) for commands denied to the agent, with an explicit guardrail against using it to bypass a permission decision. `open-terminal.sh` forwards script arguments. Learned on 2026-11-11 (gabi.archive local CI: `playwright install --with-deps` needing sudo, an interrupted `dpkg`, remote branch deletion blocked by auto mode).
- **Fix (linker):** `sync_skills` removes broken skill symlinks that point into the hub (`prune_stale_skill_symlinks`), so a renamed or deleted skill no longer leaves a dead link in every tool. Links elsewhere and real folders are untouched.
- **Process:** Sundo work is now tracked as GitHub issues and followed in trama (the owner's issue-graph dashboard), with the triage, type and priority labels copied from trama. Conventions in `docs/issues.md`.
- **Breaking (rename):** Ilmen is now **Sundo** (Quenya *sundo*, "base, root, root-word"); "Ilmen" sounded like "hímen" in Brazilian Portuguese. Renamed: GitHub repo `ilmen-scaffold` → `sundo`, `ilmen-doctor.sh` → `sundo-doctor.sh`, `uninstall-ilmen.sh` → `uninstall-sundo.sh`, `ilmen.config.json` → `sundo.config.json`, skills `ilmen-linker`/`ilmen-rules-manager`/`ilmen-skill-creator` → `sundo-*`, rule `ilmen-hub-first` → `sundo-hub-first`, managed-block markers `ILMEN:BEGIN/END` → `SUNDO:BEGIN/END`, Cursor plugin `ilmen-rules` → `sundo-rules`, `.ilmen-manifest.json` → `.sundo-manifest.json`, backups `~/.ilmen-backups` → `~/.sundo-backups`. Entries below keep their original names. One-time migration of an existing install (no legacy support in the linker): remove the old `ilmen-*` skill symlinks from each tool's skills folder; rename the markers in `~/.claude/CLAUDE.md` and `~/.gemini/config/AGENTS.md`; rename `~/.agents/rules/.ilmen-manifest.json` to `.sundo-manifest.json`; delete the generated `~/.cursor/plugins/local/ilmen-rules/`; move the clone; run `./setup.sh` and `./sundo-doctor.sh`.
- **Rules:** Promoted three cross-tool preferences from Claude Code's project memory to canonical rules so every tool follows them: `times-in-local-brt`, `drafts-no-colons`, `browser-chrome-devtools-mcp`.
- **Rule:** Added `ilmen-hub-first`: new skills, cross-tool rules and MCP servers are created in the hub and synced with the linker, never only in one tool's directory; lists what stays out of the hub (project-specific instructions, third-party and tool-managed skills).
- **Fix (MCP drift):** On 2026-10-21 an Antigravity agent edited `~/.gemini/config/mcp_config.json`, which is a symlink to the generated `.mcp_config.effective.json`, adding `chrome-devtools`. `cloudflare` and `cloudflare-builds` were also removed from the generated file by an unidentified writer. The next full sync would have reverted both. `mcp_config.json` now matches the live set (adds `chrome-devtools`, drops the two Cloudflare servers; `cloudflare-docs` stays), and the regenerated file is identical in content.
- **Feature (doctor):** `ilmen-doctor.sh` now fails when the generated MCP file differs from `mcp_config.json` deep-merged with `mcp_config.local.json`, naming only the servers involved (never values). Claude Code's reserved `~/.claude/skills/synced/` is no longer flagged, and the warning for unmanaged real skill directories no longer recommends removing them (third-party installs are expected).
- **Docs:** README repository tree lists all current rules and skills; the Cursor skill note now says that Ilmen skills reach Cursor through both `~/.agents/skills/` and `~/.claude/skills/`, so the earlier "appears once" claim was unsupported; a new note explains why tool MCP files must not be edited directly.
- **Rules/skills:** `ask-question-tool` names Claude Code's `AskUserQuestion`; the `apartamento-502` description quotes its Portuguese trigger phrases.
- **Feature:** Added `ilmen-skill-creator` skill — a Gem-style forge for designing, writing, and syncing new Agent Skills under `ai-agents-config/skills/` (interview → `SKILL.md` → `ilmen-linker --only=skills`).
- **Governance:** The v2 migration (`refactor/v2-rules-and-skills-hub`) was completed on the working branch as planned, but its landing on `main` was a direct `git merge --ff-only` + push, without opening a Pull Request. `main` and the working branch were identical (fast-forward, no divergence), so there was no technical risk of losing work, but the decision itself was never recorded anywhere on disk. Recording it here retroactively: the repository has a single maintainer and CI, and the working branch had already been reviewed commit-by-commit during development, so a direct fast-forward merge was judged low-risk and faster than a self-approved PR. Going forward, prefer opening a PR (even for solo review) so the decision trail lives in the PR itself instead of requiring a retroactive changelog note like this one.
- **Fix:** An adversarial audit of the v2 migration found and fixed two blockers (GitHub MCP token zeroed with no override mechanism; the same token surviving in plaintext inside the repository's working tree via `backups/`) and several lower-severity issues (leftover pre-migration duplicate rules/skills in Antigravity, Claude Code, and Codex; `linker.py` aborting all tools on one tool's failure; unverified Cursor plugin manifest schema). See the "Skill dedup mitigation (GATE 4.5)" note below for the Cursor-specific decision, and README Troubleshooting for the new MCP local-override mechanism.
- **Decision (retroactive, GATE 4.5):** For Cursor, `ilmen.config.json` sets `"skills_dir": null` and skills are synced only to `~/.agents/skills/` (not to a Cursor-specific directory), based on Cursor's own documented multi-root skill loading (`~/.cursor/skills/`, `~/.agents/skills/`, `~/.claude/skills/`, `~/.codex/skills/` are all read). This avoids each canonical skill appearing twice in Cursor's skill list. The decision was made preemptively from the documentation; a full empirical check (reload Cursor, visually confirm no duplicates across the actual populated combination of `~/.agents/skills/` + `~/.claude/skills/`) was not run and is not recorded on disk — see README for the corrected, unhedged wording.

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
