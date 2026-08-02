---
name: mermaid-diagrams
description: Use Mermaid.js for concept, flow, architecture, and process diagrams when diagrams are requested.
always_apply: true
targets: [antigravity, cursor, claude-code, codex]
globs: []
---

# Mandatory Mermaid Diagrams for Explanations

Whenever you are asked to explain a concept, flow, architecture, or process and diagrams are requested:

1. **Mermaid syntax**: Always use Mermaid.js in fenced code blocks tagged `mermaid` to build diagrams visually.
2. **Autonomous type selection**: Choose the most appropriate Mermaid diagram type for the explanation (e.g. `flowchart` for processes/flows, `sequenceDiagram` for system/API interactions, `classDiagram` / `erDiagram` for data structures, `stateDiagram` for states/lifecycles, `mindmap` for conceptual mapping, etc.).
3. **Clarity and best practices**: Structure diagrams to be readable, organized, and with clear labels for nodes and connections.

For complex or polished diagrams, use the **`mermaid-diagram-creator`** skill when it is available in the agent environment.
