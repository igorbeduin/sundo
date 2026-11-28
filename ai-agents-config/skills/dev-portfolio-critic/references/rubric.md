# Rubric

Score each dimension 0–10 against the anchors below. The anchors are harsh on
purpose: they compare the work with what a reviewer actually sees in a pile of
applications, not with the person's previous version.

## Score anchors (all dimensions)

| Score | Meaning |
| --- | --- |
| 0–2 | Actively hurts the person; a reviewer would stop here. |
| 3–4 | Below the pile average; visible problems. |
| 5 | The pile average: competent, forgettable, no reason to call back. |
| 6 | Slightly above average; one thing stands out, others drag. |
| 7 | Stands out; a reviewer would remember it and likely call back. |
| 8 | Strong at a top-company or high-end-client level; only small fixes. |
| 9 | Top ~1% of what reviewers see; a reference others would copy. |
| 10 | Not used unless nothing reasonable could be improved. |

Rules:

1. A score of 7 or more must cite the specific evidence that earns it.
2. A score is about the artifact as a reader experiences it, not about effort,
   intent or how hard the tech was.
3. Unknown is not average: if a dimension cannot be judged from the input
   (e.g. performance of a static mockup), write `n/a` and why. Scorecard
   dimensions never take `n/a`; follow the stage rules in `scorecard.md`.
4. CVs: the overall score is **not** the mean. It is the score of the
   weakest dimension that a reader hits in the first 10 seconds, raised by at
   most 1 point for strengths found later. First impressions gate everything.
   Landing pages: the overall score is the scorecard total divided by 10
   (`scorecard.md`), where the first screen carries the largest weight.

## Verdict (one per artifact)

- **Pronto** — ship as is; remaining issues are minor.
- **Corrigir antes** — the foundation works; listed blockers/majors must be
  fixed before anyone sees it.
- **Refazer** — the concept, structure or content fails; polishing will not
  save it.

## Severity (one per finding)

- **Blocker** — causes rejection, breaks the page, lies or looks dishonest, or
  hides who the person is.
- **Major** — clearly lowers the score of a dimension; most reviewers notice.
- **Minor** — polish; noticed by careful reviewers.
- **Taste** — a subjective preference; label it as such and never let it
  drive the verdict.

## CV dimensions

1. **6-second scan** — name, target role, seniority, location/remote,
   contact and links readable at a glance; the eye lands on the right things.
   Eye-tracking studies of recruiters (Ladders, 2018) report an initial scan
   of only a few seconds.
2. **Impact and specificity** — bullets show outcomes, scope, systems, users,
   constraints and the person's own role; numbers have a baseline and are
   plausible for the role.
3. **Credibility** — dates consistent, titles match scope, claims verifiable
   (links, repos, public talks), no inflated seniority, no gaps left
   unexplained when they matter.
4. **Fit for the target** — content and keywords match the role and market
   the person is aiming for; irrelevant items cut.
5. **Parsability** — real text (not an image), single reading order, standard
   section names, no tables/columns that scramble in ATS, file name and format
   sensible.
6. **Structure and length** — ordering by relevance, 1 page for early career,
   2 pages max for senior; no orphan lines; consistent date and tense format.
7. **Writing** — grammar and spelling in the CV's language, concision, active
   voice, no filler, consistent tense.
8. **Visual craft** — hierarchy, alignment, spacing, typography, density;
   readable when printed in grayscale.
9. **Authenticity** — AI slop meter (see `ai-slop.md`), scored inversely
   (meter 8 → dimension 2).
10. **Market norms** — Brazil vs international conventions: no CPF/RG, no
    marital status, no full street address; photo optional in Brazil and
    usually omitted for US/UK/EU applications; language versions match the
    target.

## Landing page / portfolio dimensions

Landing pages and portfolio sites are scored with the 0–100 scorecard in
`scorecard.md`: eleven weighted dimensions (first screen, flagship and proof,
case narrative, positioning and offer, call to action, copy, visual craft,
behaves like a site, mobile, performance/accessibility/SEO, authenticity),
gates that cap the total, and a fixed mapping from total to verdict. Score
each dimension with the anchors above. Accessibility checks to apply inside
those dimensions: contrast (WCAG 2.2 AA: 4.5:1 text, 3:1 large text and UI),
visible keyboard focus, semantic headings, alt text, language attribute,
`prefers-reduced-motion`, no scroll-jacking. When a CV is reviewed together
with the page, check that titles, dates and claims match across both (part
of `copy`).

## Questions every review must answer

- What does a reader believe about this person after 10 seconds? Is that what
  the person wants them to believe?
- What is the single biggest thing costing the person callbacks right now?
- What would make a reviewer remember this tomorrow? If nothing, say so.
- Which claims could a skeptical reader not verify?
