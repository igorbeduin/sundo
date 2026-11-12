---
name: web-ui-house
description: >-
  House rules for building and changing web frontends in the owner's projects:
  picks an expressive mode (portfolio, gallery, landing pages) or a restrained
  mode (dashboards, admin panels, tables, forms, internal tools), keeps a
  per-project DESIGN.md, forbids invented content, applies a short set of
  source-verified rules for typography, color, layout, motion, tables, forms,
  images and accessibility, and closes every change with screenshots and an
  accessibility check. Use together with frontend-design whenever an agent
  builds, restyles or edits UI, pages, components, CSS, layouts, dashboards,
  tables, forms or galleries, or when the user says "melhora o visual", "deixa
  mais bonito", "ajusta o layout", "tela do painel", "página do portfólio",
  "responsivo", "CSS", "componente", "design da página".
---

# Web UI House Rules

## Overview

`frontend-design` (vendored from Anthropic) sets visual direction and fights generic
AI aesthetics. This skill adds the owner's project context: which mode a screen is
in, where its real content and decisions live, a short list of rules checked
against their sources, and the verification loop. Apply both.

### Precedence

When instructions conflict, the first item in this list wins:

1. **Never overridden:** real content only (step 3), the accessibility rules marked
   **[WCAG]** in `references/rules.md`, and "ask before adding a dependency, font
   host or icon set" (step 1).
2. The user's brief for the task.
3. The project's `DESIGN.md`, its design system or Figma file.
4. This skill's other rules.
5. `frontend-design`. In expressive mode it decides aesthetic direction (palette,
   type, layout, the memorable element) within the limits above; its advice to
   "come up with copy" applies only to interface wording, never to facts.

## Workflow

### 1. Read the project before designing

1. Read `DESIGN.md` at the repository root (in a monorepo, at the root of the app
   being changed). If it does not exist and the change is more than a one-line
   fix, create it from
   [`references/design-md-template.md`](references/design-md-template.md) and fill
   in what the repository already shows.
2. Learn the stack from the repository (package manifest, existing styles,
   component folders). Match the existing framework, CSS approach and naming. Ask
   before introducing a new CSS framework, component library, font host or icon
   set.
3. If a design system, component library or Figma file exists, it is the source of
   truth for that project (use the Figma tools or skills when available).

### 2. Pick the mode

| Mode | Use for | What changes |
| --- | --- | --- |
| **Expressive** | Portfolio, gallery, landing and editorial pages | Follow `frontend-design`'s process: plan, review against the brief, take aesthetic risk, one memorable element. |
| **Restrained** | Dashboards, admin panels, tables, forms, settings, internal tools | Consistency and density over novelty. Reuse existing tokens and components. Spend boldness in at most one place (for example an empty state). Skip `frontend-design`'s hero and aesthetic-risk guidance; keep its quality floor and writing guidance. |

Record the mode in `DESIGN.md`. A project can have both (a public site and its
admin); pick per screen.

### 3. Use real content only (both modes)

- Never invent facts: names, clients, metrics, prices, dates, testimonials, awards,
  quotes, addresses, image captions or alt text describing things not in the image.
- Take content from the brief, the repository, the CMS or the data source.
  Interface wording (button labels, empty states, error messages) may be written
  fresh.
- When content is missing, use an obvious placeholder (`[TODO: client name]`) and
  list the missing items in the final message.

### 4. Build with the verified rules

Apply [`references/rules.md`](references/rules.md). Each rule is a short
"do / avoid" line with its source. `DESIGN.md` may override a rule for its project,
except rules marked **[WCAG]**.

### 5. Verify before calling it done

1. Run the app with the project's run instructions (or the `run` skill when
   available).
2. Take screenshots at 320 px, about 375 px and about 1440 px wide with any
   browser tool available, and look at them. Check for horizontal scrolling at
   320 px (only data tables, maps and similar two-dimensional content may scroll
   sideways), clipped or overlapping text and broken images.
3. Watch the page load, or run Lighthouse or a performance trace, for layout shift
   and slow images; compare with the Core Web Vitals targets in `rules.md`.
4. Tab through the changed screen: every interactive element is reachable in a
   sensible order and shows a visible focus indicator.
5. Turn on reduced motion (or emulate `prefers-reduced-motion: reduce`): nothing
   essential depends on animation.
6. When available, run the accessibility review and design critique skills on the
   result and fix what they find. If the review tool targets WCAG 2.1, also check
   the WCAG 2.2 rules in `rules.md` yourself (target size 2.5.8, focus not
   obscured 2.4.11).
7. Update `DESIGN.md`: new tokens, components or decisions, with one line of why.

## Common Mistakes

1. Restyling a dashboard with portfolio-style aesthetic risk, or vice versa.
2. Inventing copy, numbers, client names or alt text to fill a layout.
3. Adding a second token system next to the existing one.
4. Skipping the screenshots and declaring the change done from the code alone.
5. Letting `DESIGN.md` or a brand choice lower a **[WCAG]** minimum.
6. Installing another design skill on top of these two; the agents get conflicting
   instructions. Propose it to the owner instead.
