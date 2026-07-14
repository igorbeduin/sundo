---
name: mermaid-diagram-creator
description: >-
  Creates clean, beautiful, and complex Mermaid.js diagrams from descriptive
  text, optimizing for layout, colors, grouping, legends, and syntax correctness.
---

# Mermaid Diagram Creator

## Overview
This skill provides a set of strict guidelines and workflows for generating syntax-error-free, highly readable, and visually optimized Mermaid.js diagrams from explanatory or descriptive text. It is tailored for complex systems, sequence flows, database schemas, and architectural representation.

## Dependencies
None.

## Quick Start
To generate a diagram, provide the description to the agent and prompt:
```bash
Use the mermaid-diagram-creator skill to generate a [flowchart/sequence/ER] diagram for the following description: [insert text here].
```

## Workflow

### 1. Select the Best Diagram Type
Analyze the input description and select the diagram type that best conveys the information:
- **Flowchart (`graph` / `flowchart`)**: For general processes, logic decision trees, or system architectures.
- **Sequence Diagram (`sequenceDiagram`)**: For protocols, request/response cycles, API calls, and temporal workflows.
- **Entity Relationship Diagram (`erDiagram`)**: For database schemas and entity associations.
- **State Diagram (`stateDiagram-v2`)**: For finite state machines, entity lifecycles, and status changes.
- **Class Diagram (`classDiagram`)**: For object-oriented designs, code structures, and type hierarchies.
- **Git Graph (`gitGraph`)**: For branch models and version control workflows.

### 2. Apply Syntax Safety Rules
Mermaid renderers are highly sensitive. To prevent crashes, always follow these rules:
- **Quoting Labels**: Always use double quotes `""` for node labels containing special characters (parentheses, brackets, hyphens, non-alphanumeric symbols).
  - *Correct*: `A["Fetch User (ID)"]`
  - *Incorrect*: `A[Fetch User (ID)]`
- **No HTML**: Do not use raw HTML tags (like `<br>`, `<b>`, `<i>`) inside labels. Use Mermaid's native markdown wrapping if supported, or split labels across multiple text lines inside quotes if necessary.
- **Valid Arrow Connections**: Ensure arrows match the diagram type. Flowcharts use `-->`, `---`, or `-.->`. ER diagrams use specific cardinalities (e.g., `||--o{`). Never mix syntax.
- **Unique Node IDs**: Every node must have a unique identifier. Reuse the identifier to link to an existing node.

### 3. Visual Optimization & Theme Guidelines
To make long or complex diagrams readable:
- **Logical Grouping**: Use `subgraph` blocks to cluster related components (e.g., separating "Frontend", "API Gateway", "Microservices", and "Databases").
- **Consistent Styling**: Avoid chaotic colors. Define a unified style palette using classes or inline styling for specific nodes:
  - *Theme Definition*: Use professional, soft HSL or pastel hex colors.
  - *Style Example*: 
    ```mermaid
    style DatabaseNode fill:#e1f5fe,stroke:#0288d1,stroke-width:2px
    ```
- **Legends**: Always include a separate, small `subgraph Legend` at the bottom or side of the diagram detailing what different colors, node shapes, or line types represent.
- **Orientation**: For wide flows, prefer Left-to-Right (`LR`). For deep procedural steps, prefer Top-to-Bottom (`TB` or `TD`).

### 4. Code Generation
Write the output inside a standard Markdown block with the language set to `mermaid`.
Do not output extraneous text around the diagram block.

## Common Mistakes
1. **Unquoted Special Characters**: Writing `NodeA(Error)` instead of `NodeA["Error"]`. This crashes the parser.
2. **Missing Node Definitions**: Reusing a node identifier with a different shape or label syntax later in the diagram without defining it first.
3. **Chaotic Layouts**: Creating a single massive subgraph with no direction or layering, which produces a hard-to-read "spaghetti" output.
