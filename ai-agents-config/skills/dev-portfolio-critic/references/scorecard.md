# Scorecard 0–100 for landing pages and portfolios

Scale version: **v2** (2026-11-28). Every saved score records its scale version,
so a later change to this file never silently breaks the history. v1 came from
the owner's project file `PLACAR.md` (igorbeduin.com); the changes from v1 are
listed at the end. Weights did not change, so v1 and v2 totals are comparable.

The scorecard is the fixed numeric output for landing pages and portfolio
sites. CVs keep the dimension scores in `rubric.md`.

## How to score

1. Give each dimension a score from 0 to 10 using the anchors in `rubric.md`
   (5 = the pile average: competent and forgettable). A score of 7 or more
   cites its evidence on the page (section, y position in px, quoted text).
2. Points per dimension = `weight × score / 10`. Raw total = sum (0–100).
3. Apply the gates: the final total is the raw total capped by the lowest
   triggered gate.
4. Compute it with `scripts/scorecard.py`, never by hand, and save the JSON
   next to the report so the next round can compute a delta.

## Dimensions

| # | Key | Dimension | Weight | What raises the score |
|---|---|---|---|---|
| 1 | `first_screen` | First screen (5 s) | 15 | Name, a specific role and location visible without waiting for animation. One offer sentence (what, for whom). The main proof visible and legible, not a thumbnail. A contact action visible. The 390×844 mobile first screen shows the same four things. |
| 2 | `flagship_proof` | Flagship and proof | 15 | The main project has a large, sharp image and a link to the live site. The person's role is explicit and collaborators are credited. A measured result exists (Lighthouse, weight, load time, live since date). Real layers show (performance, security, deploy, admin), not only visuals. A short showcase on the home page and the full case one click away. |
| 3 | `case_narrative` | Case narrative | 10 | Context → problem → decisions → result → learning. Visual before text (video or GIF of real interaction). Passes the layperson test: someone outside tech understands what was done. |
| 4 | `positioning_offer` | Positioning and offer | 10 | States what the person is moving into and what they are looking for. Serves at most two audiences (for example job and client) with at most two primary paths, without sounding generalist. Services in client language. Claimed seniority or "full stack" has evidence on the page. Shows only the kind of work the person wants to receive. |
| 5 | `cta` | Call to action | 10 | One main action with a verb, at the top and at the end. Email written out. Short fear-reducing microcopy (response time, no-commitment first conversation). At most two primary paths (hire, see CV). |
| 6 | `copy` | Copy | 8 | Concrete, no empty adjectives. Every number has a base. Section headings assert something: a reader of only the h2s leaves with the offer. Correct language, no repetition. Consistent with the CV. |
| 7 | `visual_craft` | Visual craft | 10 | Consistent type, spacing and hierarchy. A visual signature of its own, no template or "menu" look. One memorable idea that is structural, not ornament. Interaction has meaning and does not compete with reading. |
| 8 | `site_behavior` | Behaves like a site | 7 | No `href="#"`. Every clickable item has hover and visible focus. Navigation is useful (sticky with the current section marked, or none). The essentials never depend on hover. External links behave predictably. |
| 9 | `mobile` | Mobile | 5 | Designed, not the desktop stacked. No empty band taller than 48 px. No horizontal scroll at 320 px. Screenshots and images legible. |
| 10 | `perf_a11y_seo` | Performance, accessibility, SEO | 5 | One h1 and an h2 per section, skip link, 4.5:1 text contrast, real alt text, self-hosted fonts, metadata. Live: Lighthouse 100 in all four categories on mobile and desktop. |
| 11 | `authenticity` | Authenticity | 5 | Nothing invented. No template or AI tells (`ai-slop.md`). Something only this person has (real credits, own photos, own story). |

Weights sum to 100.

### Stage rules (v2)

- **Prototype or mockup (not deployed):** score `perf_a11y_seo` from the
  source only (semantics, contrast, alt, fonts, metadata); it cannot exceed 8
  until measured live. Never write n/a for a scorecard dimension: n/a breaks
  the total.
- **Home page without a case page:** score `case_narrative` from the home
  showcase; without a full case one click away it cannot exceed 5.
- **Draft copy given separately:** score the page as rendered; review the
  draft in the copy section of the report, not in the total.

## Gates (caps applied to the total)

| Key | Gate | Cap |
|---|---|---|
| `invented_fact` | An invented fact (number, client, quote, result) | 40 |
| `broken_primary_link` | A broken link or `href="#"` on the main path (case, contact, CV) | 60 |
| `visible_placeholder` | Visible placeholder or draft marker (lorem, `[confirmar]`, TODO, sample text) | 60 |
| `no_contact` | No contact action visible on desktop and on mobile | 55 |
| `flagship_below_second_screen` | The flagship starts below the second screen on desktop (top edge below 2 × 900 px at 1440×900) | 65 |

## Reading the total

| Total | Band | Verdict (`rubric.md`) |
|---|---|---|
| below 50 | Refazer | Refazer |
| 50–64 | Corrigir antes de mostrar | Corrigir antes |
| 65–79 | Pode mostrar, com melhorias | Corrigir antes |
| 80–89 | Forte | Pronto, if no dimension is below 6 |
| 90+ | Referência | Pronto, if no dimension is below 6 |

A total of 80+ with any dimension below 6 stays **Corrigir antes**. The
overall score out of 10 shown in the report is the total divided by 10.

## Calibrations (from the sources in `sources.md`)

- **One flagship is a choice, not a gap.** Few projects are not penalized if
  the one shown is deep (role, layers, measured result, case one click away).
  Compare with single-flagship portfolios, not by project count.
- **Two audiences.** A page may serve job and client, with at most two primary
  paths and one promise; more paths or a list of everything reads generalist.
- **Stack and SEO talk.** Advice that the site's stack and SEO do not matter
  holds for job seekers in general. When the person sells speed, security or
  SEO, they count as proof only if measured and shown (scores, weights), never
  as claims about frameworks.
- **Creative interaction.** It counts only if the essentials (who, what,
  proof, contact) stay readable without interacting.
- **Landing-page lift numbers** in the sources are self-reported: use them as
  direction, never as hard rules.

## Changes from v1

1. External links: v1 required them to open in a new tab (source 01). v2
   accepts either behavior if it is predictable, because forcing new windows
   without warning is a known accessibility problem; the item moved into
   "behaves predictably".
2. Stage rules added (prototype cap for `perf_a11y_seo`, case cap without a
   case page, no n/a), so prototypes and live pages share one scale.
3. Gate `visible_placeholder` added (cap 60), and the flagship gate is defined
   in pixels.
4. Verdict mapping added so the total and the rubric verdict never disagree.
5. Dimension texts generalized; the owner-specific version stays in the
   project's `PLACAR.md`.
