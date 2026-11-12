# DESIGN.md template

Copy this to `DESIGN.md` at the repository root (in a monorepo, at the root of each
app) and fill it in from what the repository
already shows. Keep it short; it is read at the start of every UI task.

The idea of a per-project design file is adapted from Impeccable
(https://github.com/pbakaus/impeccable, Apache-2.0); no text was copied.

```markdown
# Design

## Product and audience
- What it is:
- Who uses it, on which devices:
- Primary job of the interface:

## Mode
- Expressive / Restrained (per area if both):

## Content sources
- Where real content comes from (CMS, data files, API, brief):
- Content still missing:

## Tokens
- Color (4–6 named values including neutrals, plus status and chart colors if any;
  note the contrast pairs that were checked):
- Type (families and roles, scale, body line-height):
- Spacing scale:
- Radius and shadow:
- Motion (durations, easing, what never animates):

## Components and patterns
- Existing components to reuse:
- Patterns decided (tables, forms, navigation, galleries):

## Rejected
- Looks or patterns tried and rejected for this project, and why:

## Decision log
| Date | Decision | Why |
| --- | --- | --- |
```
