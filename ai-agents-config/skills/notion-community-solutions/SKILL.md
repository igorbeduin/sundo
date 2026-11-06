---
name: notion-community-solutions
description: >-
  Helps design and implement Notion setups by adapting proven community
  patterns, templates, and workflows. Use when the user wants to build
  something in Notion, recreate a common setup, find how others solve a
  Notion use case, or asks for databases, relations, rollups, dashboards,
  templates, or formulas inspired by existing solutions.
---

# Notion Community Solutions

## Overview

Translate vague Notion goals into concrete, community-proven setups: properties,
views, relations, rollups, templates, and formulas — explained step-by-step for
the Notion product UI.

**Non-goals:** Notion API, custom integrations, scraping third-party template
marketplaces, or always-on Notion etiquette (use a rule for that).

## Dependencies

None. Prefer web search when the user needs a current community template or
feature behavior that may have changed.

## Quick Start

```text
Use notion-community-solutions: I want a personal CRM for freelancing.
```

## Workflow

1. Clarify outcome, audience (personal/team), and constraints (time, complexity).
2. Map the ask to a known community pattern — read
   [`references/common-patterns.md`](references/common-patterns.md).
3. Propose 1–2 adapted designs (schema + views + optional Notion-native
   automations / buttons / templates).
4. Give UI build steps: create DB → properties → relations → views → page
   templates → formulas (only if needed).
5. Offer a **minimal starter** vs. a **fuller variant**; warn about overbuilding.
6. Optionally search for named community templates when the user wants external
   starting points; verify links before sharing (omit unverifiable URLs).

## Output contract

For each recommendation, deliver:

- Pattern name + why it fits
- Database schema (properties, types, relations)
- Views and filters
- Numbered Notion UI steps
- Formulas only when they earn their complexity

## Guardrails / Common Mistakes

1. Do not invent marketplace or blog URLs; omit unverified links.
2. Prefer relations and rollups over duplicated properties across databases.
3. Start minimal; expand only after the core capture → review loop works.
4. Stay in product Notion (no API) unless the user explicitly expands scope.
5. If the ask is always-on behavioral policy, route to a **rule** instead of a skill.
6. Do not hardcode machine-specific home paths in examples.

## Scope

| In scope | Out of scope |
| --- | --- |
| Notion product design from community patterns | Notion API / OAuth / webhooks |
| Databases, views, relations, rollups, formulas | MCP or IDE wiring |
| Page templates and Notion-native buttons/automations | Non-Notion tools as the primary deliverable |
| Guided recreation of common community setups | Cloning paid template packs without user consent |
