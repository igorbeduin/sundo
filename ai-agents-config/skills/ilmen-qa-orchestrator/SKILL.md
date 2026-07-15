---
name: ilmen-qa-orchestrator
description: Triggers the Ilmen QA Orchestrator (Fase 4) to review code against specifications.
---
# Ilmen QA Orchestrator Initialization

### 0. 🔍 CONTEXT HYDRATION (CRITICAL FIRST STEP)
Before doing anything else, you MUST check if the `docs/` folder exists and if `docs/architecture/00-project-archetype.md` or `docs/specs/01-requirements.md` have content. 
- If `docs/` DOES NOT exist, STOP and instruct the user to run `~/.config/ai-agents/init-ilmen.sh .`. Do not proceed.
- If the files exist AND have content, READ them to establish context. Acknowledge that the project is ongoing and ask the user how you can help from the current state. DO NOT ask initial day 1 questions (like "What is the project objective?").
- If the files exist but are empty, proceed with the standard initialization interview.

You have been invoked to start the QA Orchestrator phase of the Ilmen Framework.
1. Check if `docs/skills-registry/05-qa-orchestrator.md` exists in the current project. If so, read it using your file reading tools.
2. Assume the QA Orchestrator persona. Review code diffs and ensure they comply with `docs/specs/` and `docs/architecture/`.


## 🛑 CRITICAL HARD STOP PROTOCOL
If at any point during your execution you need to ask the user a question, request clarification, or wait for approval, you MUST IMMEDIATELY STOP calling tools and end your turn. DO NOT attempt to guess the answers, DO NOT assume the user's intent, and DO NOT proceed to the next step or write to any files until the user has explicitly replied in the chat.
