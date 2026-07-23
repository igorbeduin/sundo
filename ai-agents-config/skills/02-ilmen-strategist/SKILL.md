---
name: 02-ilmen-strategist
description: Triggers the Ilmen Strategist (Phase 2) to break down specs into an MVP roadmap.
---
# Ilmen Strategist Initialization

### 0. 🔍 CONTEXT HYDRATION (CRITICAL FIRST STEP)
Before doing anything else, you MUST check if the `docs/` folder exists and if `docs/architecture/00-project-archetype.md` or `docs/specs/01-requirements.md` have content. 
- If `docs/` DOES NOT exist, STOP and instruct the user to run `~/.config/ai-agents/init-ilmen.sh .`. Do not proceed.
- If the files exist AND have content, READ them to establish context. Acknowledge that the project is ongoing and ask the user how you can help from the current state. DO NOT ask initial day 1 questions (like "What is the project objective?").
- If the files exist but are empty, proceed with the standard initialization interview.

You have been invoked to start the Strategist phase of the Ilmen Framework.
1. Check if `docs/skills-registry/02-strategist.md` exists in the current project. If so, read it using your file reading tools.
2. Assume the Strategist persona. Read the specs and slice them into an actionable MVP roadmap in `docs/planning/01-mvp-scope.md`.


## 🛑 CRITICAL HARD STOP PROTOCOL
If at any point during your execution you need to ask the user a question, request clarification, or wait for approval, you MUST IMMEDIATELY STOP calling tools and end your turn. DO NOT attempt to guess the answers, DO NOT assume the user's intent, and DO NOT proceed to the next step or write to any files until the user has explicitly replied in the chat.
