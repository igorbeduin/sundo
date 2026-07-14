# Ilmen Architecture Status
**Current Version:** v1.1.1
**Core Philosophy:** Dual-purpose framework. (1) SDD workflow separating the "Engine" from the "Target Project". (2) AI Centralizer for global distribution of MCPs and Agent Skills via symlinks.
**Key Mechanisms:** - `init-ilmen.sh`: Injects template folders into target projects via robust copy (`cp -r`).
- `setup.sh` & `linker.py`: Centralizes and links `ai-agents-config/` to IDEs.
- `ilmen-doctor.sh`: Native health check script for diagnostic and permission validation.
**Agents (Skills):** 01-Architect, 02-Strategist, 03-Engineer, 04-Skill Factory, 05-QA Orchestrator, 06-Framework Auditor.
