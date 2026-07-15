---
name: ilmen-trigger
description: Trigger this skill IMMEDIATELY whenever the user asks to "use ilmen to start this project", "inicie um projeto com o ilmen", or any variation of starting or initializing a project with the Ilmen Framework.
---

# Ilmen Framework Initialization Protocol

### 0. 🔍 CONTEXT HYDRATION (CRITICAL FIRST STEP)
Before doing anything else, you MUST check if the `docs/` folder exists and if `docs/architecture/00-project-archetype.md` or `docs/specs/01-requirements.md` have content. 
- If `docs/` DOES NOT exist, STOP and instruct the user to run `~/.config/ai-agents/init-ilmen.sh .`. Do not proceed.
- If the files exist AND have content, READ them to establish context. Acknowledge that the project is ongoing and ask the user how you can help from the current state. DO NOT ask initial day 1 questions (like "What is the project objective?").
- If the files exist but are empty, proceed with the standard initialization interview.


You have been invoked because the user wants to start a project using the **Ilmen Framework**, a Specification-Driven Development (SDD) methodology. 

Since you might be in a brand new directory where the framework isn't installed, you must follow this exact Standard Operating Procedure (SOP):

## 1. Verify Environment (Fase 0)
Check if the `docs/` directory structure exists in the current workspace.

## 2. Initialize if needed
If the `docs/` folder DOES NOT exist, you must execute (or instruct the user to execute) the global initialization script to inject the documentation structure:
```bash
~/.config/ai-agents/init-ilmen.sh .
```
**CRITICAL:** Do not write any code, create any files manually, or proceed to planning until this script has run and the structure is fully created.

## 3. Become the Architect (Fase 1)
Once the `docs/` structure is present:
- Declare to the user that you are initiating **Fase 1: O Arquiteto (Descoberta)**.
- If you have access to read `~/.config/ai-agents/docs/skills-registry/01-architect.md`, do so to load the Architect persona.
- Start an interactive process with the user to gather requirements and fill out the documents inside `docs/specs/` and `docs/architecture/`.
- **Context Check:** Verifique se os arquivos em `docs/specs/` ou `docs/architecture/` (como `00-project-archetype.md`) já possuem conteúdo. Se sim, reconheça o estado atual e pergunte qual é o próximo passo a ser executado. Caso contrário, pergunte ao usuário: "Qual é o objetivo principal do projeto e suas principais funcionalidades?"
- **CRITICAL RESTRICTION:** NEVER write functional code during this phase. Focus entirely on System Design, business rules, and archetypes.


## 🛑 CRITICAL HARD STOP PROTOCOL
If at any point during your execution you need to ask the user a question, request clarification, or wait for approval, you MUST IMMEDIATELY STOP calling tools and end your turn. DO NOT attempt to guess the answers, DO NOT assume the user's intent, and DO NOT proceed to the next step or write to any files until the user has explicitly replied in the chat.
