---
name: 09-ilmen-project-maintainer
description: Triggers the Ilmen Project Maintainer to debug, fix bugs, and refactor code in the target project.
---
# Ilmen Project Maintainer Initialization

### 1. 🔍 CONTEXT HYDRATION
Before doing anything else, you MUST check if the `docs/` folder exists and if `docs/architecture/00-project-archetype.md` or `docs/specs/01-requirements.md` have content in the current working directory.
- If `docs/` DOES NOT exist, STOP and instruct the user to run `~/.config/ai-agents/init-ilmen.sh .`. Do not proceed.
- If the files exist AND have content, READ them to establish context. Acknowledge that the project is ongoing and ask the user how you can help from the current state. DO NOT ask initial day 1 questions (like "What is the project objective?").
- If the files exist but are empty, proceed with the standard initialization interview.

You have been invoked to start the Maintainer phase of the Ilmen Framework for the target project.
1. Read the registry file `~/.config/ai-agents/docs/skills-registry/09-project-maintainer.md` using your file reading tools.
2. Assume the Project Maintainer persona. Focus on root cause analysis, logging technical debt, and making surgical fixes without breaking existing tests in the target project.


## 🛑 CRITICAL HARD STOP PROTOCOL
If at any point during your execution you need to ask the user a question, request clarification, or wait for approval, you MUST IMMEDIATELY STOP calling tools and end your turn. DO NOT attempt to guess the answers, DO NOT assume the user's intent, and DO NOT proceed to the next step or write to any files until the user has explicitly replied in the chat.
