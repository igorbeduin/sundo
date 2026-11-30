---
name: dev-portfolio-critic
description: >-
  Reviews developer CVs/resumes and developer portfolio or self-presentation
  landing pages (Figma exports, screenshots, PDFs or live URLs) as harshly and
  honestly as a reviewer who sees hundreds of them: scores them against a
  calibrated rubric, hunts for "AI slop" and anything that looks AI-generated
  or templated, checks every finding against the artifact, and has Fable judge
  the result of a blind council of independent reviewers. Use when the user
  asks to "avaliar meu currículo", "criticar meu CV", "revisar meu portfólio",
  "avaliar minha landing page", "nota para o meu site", "seja sincero",
  "seja brutal", "pode descer a lenha", "isso está com cara de IA?", "parece
  feito por IA?", "AI slop", "está genérico?", "esse design está bom?",
  "roast my resume", "review my portfolio", "critique my dev landing page",
  "placar do portfólio", "nota de 0 a 100", "estamos melhorando?", or sends
  a CV, portfolio design or dev landing page for feedback. Landing pages get a
  versioned 0–100 scorecard with a per-round delta.
---

# Dev Portfolio Critic

## Overview

Gives a developer the most honest possible verdict on a CV or a
self-presentation landing page (portfolio, "about me", link-in-bio page) while
it is still being designed or after it is live. The verdict is blunt and
evidence-based: every finding points at a specific place in the artifact,
says why it costs the person callbacks or clients, and gives a concrete fix.

Special focus: **AI slop**. Anything that looks generated, templated or
interchangeable is a defect, because readers now discount it on sight. The
catalog of tells and how to calibrate them is in
[`references/ai-slop.md`](references/ai-slop.md).

How judgment is made: independent reviewers (a blind council, following the
`blind-council` skill) evaluate the same files without seeing each other, then
cross-review anonymized evaluations, and a fresh **Fable** judge verifies every
serious finding against the artifacts and writes the final scores. The
orchestrator (you) only prepares information and writes the final report;
it never feeds its own opinion to the reviewers.

Non-goals: building or redesigning the page (use `frontend-design` /
`web-ui-house` after the review), writing the CV from scratch (offer rewritten
examples of the worst lines only), reviewing code quality of a repo, judging
the person instead of the work.

References:
- Rubric, anchors, severities, verdicts: [`references/rubric.md`](references/rubric.md)
- Scorecard 0–100 for landing pages (weights, gates, calibrations, version):
  [`references/scorecard.md`](references/scorecard.md)
- Sources behind the scorecard (16 videos, rules by dimension, disagreements):
  [`references/sources.md`](references/sources.md)
- AI slop catalog: [`references/ai-slop.md`](references/ai-slop.md)
- Verified facts ledger (format, rules, corrections):
  [`references/facts.md`](references/facts.md)
- Prompt templates: [`references/prompts.md`](references/prompts.md)

## Dependencies

- Agent tool with the `model` parameter (`fable`, `opus`, `sonnet`).
- `blind-council` skill (its neutrality rules and sizing apply here).
- `scripts/capture.sh`: Google Chrome/Chromium (headless), `pdftoppm`,
  `pdftotext`, `python3`; it calls `scripts/fullpage.mjs` (Node >= 22, no
  packages) for true full-page shots through the DevTools Protocol, so
  `min-height: 100vh` layouts are not stretched.
- `scripts/slop_scan.py` and `scripts/scorecard.py`: Python 3 standard
  library only. `scripts/anim_frames.py` needs Pillow.
- Optional for live sites: the `chrome-devtools` MCP (`lighthouse_audit`,
  console messages). If it is not connected, mark those checks n/a.

## Quick Start

> "Avalia meu currículo em ~/Downloads/cv.pdf, seja o mais brutal possível."
> "Exportei a home do meu portfólio do Figma em ~/Desktop/home.png, isso está com cara de IA?"
> "Revisa igorbeduin.com de novo, compara com a última avaliação."

## Modes

- **Full** (default): blind council of 3 (1 × `fable` + 2 × `opus`),
  2 rounds, then a fresh `fable` judge. Rough cost US$3–6 with images.
- **Deep** (user asks for maximum rigor or it is the final version before
  sending): 5 members (2 × `fable` + 3 × `opus`) + `fable` judge. Ask before
  running; often above US$10.
- **Quick** (user says "rápido", "só uma olhada", or is iterating on one small
  section): one fresh `fable` judge, no council. Rough cost US$0.5–1.

Costs follow `blind-council/references/sizing.md`; image-heavy inputs cost
more. Re-check prices there when in doubt. Measured on 2026-11-28 (ten
landing-page variants, 40 screenshots, Full mode): about 210–260K tokens per
member per round and per judge, roughly US$7–9 in total and 35–40 minutes
wall time (each round runs in parallel, 10–15 minutes). Many variants scale
cost almost linearly; announce it.

## Workflow

### 1. Intake

1. Identify each artifact: CV, landing page, or both; stage (wireframe,
   design mockup, live site, PDF); language.
2. Identify the target: role, seniority, market/country, kind of opportunity
   (job, freelance, a specific client or person). Infer it from the CV or page
   when possible. When the target is the owner's own site (igorbeduin.com),
   load the `portfolio-igor` skill and take target and audience facts from
   there.
3. If the target cannot be inferred and it changes the verdict, ask with the
   interactive question tool (always include "Do nothing / Wait for new
   instructions"). Do not ask about anything you can default.
4. Pick the mode (see Modes).
5. Look for a previous report for the same artifact in
   `~/.local/share/dev-portfolio-critic/reports/<target-slug>/`. If one
   exists, this is a re-review: keep it for step 10 only. The exception is
   `facts.md` in that folder, the ledger of verified facts: read it now.

### 2. Capture into files

Reviewers are subagents: they can only judge what exists on disk.

1. Create a review directory:
   `<scratchpad>/dev-portfolio-critic/<target-slug>-<YYYYMMDD-HHMM>/`.
2. Run `scripts/capture.sh <url|html|pdf|image> <review_dir>` for each artifact.
   - URL or local `.html`: desktop and mobile first screen, desktop and
     mobile full page, DOM, text, links.
   - PDF: page PNGs, layout text, raw text (what an ATS sees). The script
     warns when the PDF has no extractable text.
   - Image: copied.
3. **Figma:** prefer frames the user exports as PNG (2×). The Figma MCP plan
   has a very small monthly call quota; use `get_screenshot` only when the
   user has no export, one call per frame, and save the result to the review
   directory.
4. **Claude Design canvas** (a claude.ai artifact of type "Design"): read
   `project/canvas.json` to map pages and artboards (a `#page-...` id in the
   link is the viewer's own; match the request to the `pages` names), read
   each artboard's `project/<name>.dc.html` and the `/_blob/<id>` assets it
   uses (Artifact `read` with the asset id). Artboards with no `{{holes}}`,
   `<sc-*>` or `<dc-import>` are static: rebuild each as plain HTML
   (`<helmet>` contents into `<head>`, the rest of `<x-dc>` into `<body>`,
   blobs pointed at the saved files) and capture it as a local `.html`.
   Canvas titles and notes such as "chosen as base" are opinions and never
   reach the brief.
5. **Videos** in the page (hero loops, demos): run
   `scripts/video_frames.sh <video> <review_dir>/video-frames.png` so reviewers
   can see what plays in the first seconds; a screenshot shows one frame only.
   For animated WebP or GIF use `scripts/anim_frames.py <file> <out.png>`.
   A `<video loop>` restarts at 0 s even with a `#t=` fragment: check what the
   start of the file shows, not only the first play.
6. **Images pasted in chat** are not on disk; ask the user for the file path
   or an export.
7. Open every captured PNG yourself (for many variants a contact sheet of
   first screens is enough) and confirm it shows the real content
   (not a blank page, cookie wall, loader or login). Recapture or note it.
   Do not form or write down an opinion of the design at this point.

### 3. Deterministic checks (evidence files)

Save every output into the review directory; reviewers read them.

1. `python3 -I scripts/slop_scan.py <review_dir>/text.txt > <review_dir>/slop_scan.txt`
   (for a CV use `text-raw.txt`).
2. Live URL only:
   - Link check: resolve each entry of `links.txt` against the page URL
     (relative paths like `/cv.pdf` included), then for each http(s) URL run
     `curl -sS -o /dev/null -w '%{http_code} %{url_effective}\n' -L
     --max-time 10 <url>`; check that in-page anchors (`#id`) exist in
     `dom.html`; list `#`, empty and `(no href)` links as placeholders;
     skip `mailto:`/`tel:` but note them. Save to `link_check.txt`.
   - Lighthouse mobile and desktop via `chrome-devtools` when connected;
     save scores and the top failing audits to `lighthouse.txt`.
   - Metadata: `<title>`, meta description, `og:*`, `lang`, favicon from
     `dom.html`; save to `meta.txt`.
3. Build `facts.txt` from the ledger (`references/facts.md`): re-check the
   entries that can change, then copy the claims that still hold, with their
   sources. On a first review, start the ledger with the facts you verify.
4. Record what could not be checked in `unknowns.txt`.

### 4. Brief and leak check

1. Fill the brief template in `references/prompts.md` with absolute paths to
   every file in the review directory, the context facts and the unknowns.
2. Only facts go into Context and `facts.txt`. The user's own opinions ("I love the hero",
   "they all look like X"), your impressions, and the previous report never
   go in. An opinion the user gives mid-review is kept for the report: say
   whether the reviewers reached it independently, and explain with evidence
   what causes it (or why the evidence does not support it).
3. Run the leak check with a fresh `sonnet` subagent (prompt in
   `blind-council/references/prompts.md`). Rewrite at most twice.

### 5. Announce the plan

Before launching reviewers, write one line to the user, for example:

> Avaliação: modo Full · 3 revisores cegos (1 × fable, 2 × opus) · 2 rodadas ·
> juiz final fable · custo estimado ~US$3–6

For Deep mode or an estimate above about US$10, ask before running.

### 6. Blind council (Full and Deep)

1. **Round 1:** send the identical brief to every member in one message
   (fresh `general-purpose` subagents with `model` set; never forks).
2. **Anonymize:** rewrite each evaluation into the same schema and neutral
   wording, label A/B/C in random order, keep the mapping private.
3. **Round 2:** SendMessage each member the cross-review prompt with all
   anonymized evaluations. No third round unless verdicts still split on a
   Blocker; hard cap of 3 rounds.
4. Keep every round-1 evaluation; it goes to the judge.

### 7. Fable judge

Spawn a **fresh** `fable` subagent that took no part in the council (in Quick
mode it is the only reviewer). Give it the brief and the anonymized round-1
and round-2 evaluations with the judge prompt. It opens the artifacts, marks
each finding confirmed / not confirmed / taste, preserves unrefuted minority
findings, and writes final scores and verdict under the rubric rules. This
judge also plays the role of the blind-council stress test.

### 8. Verify load-bearing claims yourself

Before reporting, check every Blocker and Major in the judge's output against
the files: open the screenshot region, re-read the text line, recompute a
contrast ratio from the colors, re-run a link. Drop or downgrade anything that
does not hold and say so in the report. A finding that rests on a claim being
unsourced is checked in the primary source, not in a subagent's summary.
Then record in the facts ledger every fact settled here, and correct the
entries that turned out wrong. Never add a finding the reviewers did
not produce without labeling it as yours.

### 9. Scorecard (landing pages)

1. Take the judge's final scorecard JSON (eleven dimension scores and gate
   keys per variant), apply any change from step 8, and save it as
   `<YYYY-MM-DD-HHMM>-scores.json` with `"scale"` set to the version in
   `scorecard.md`.
2. Run `python3 -I scripts/scorecard.py <scores.json>` (with `--previous
   <last scores.json>` on a re-review) and paste its result into the report.
   Never compute totals by hand.
3. If the project keeps a scoreboard (for igorbeduin.com, the Notion base
   named in the `portfolio-igor` skill), add one row per variant per round:
   dimension scores 0–10, total after gates, scale version, report path.
4. Changing weights, gates or anchors means a new scale version in
   `scorecard.md` with a "Changes from" note; never rewrite old rows.

### 10. Delta (re-reviews only)

Compare with the previous report: fixed, still broken, regressed, score
changes, and the per-dimension scorecard delta. Do this only now, after the
blind evaluation.

### 11. Report and save

1. Write the report (output contract below) in the user's language.
2. Save it to
   `~/.local/share/dev-portfolio-critic/reports/<target-slug>/<YYYY-MM-DD-HHMM>.md`
   together with the judge's raw output, so the next review can compute a
   delta. Keep it outside any repository.
3. Offer, in one line, to publish it as a private Artifact if the user wants
   to share it.

## Output contract

Voice: direct, specific, no compliment sandwich, no "overall it's great", no
hedges ("talvez", "pode ser interessante considerar"). Say what is wrong,
where, why it costs the person, and what to do. Harsh on the work, never on
the person. Every claim backed by evidence; taste labeled as taste.

1. **Veredito:** Pronto / Corrigir antes / Refazer · nota geral X/10 · one
   sentence on why. For landing pages, add the scorecard line: total/100,
   band, gates, and the delta against the previous round; the verdict follows
   the scorecard mapping.
2. **Em 10 segundos o leitor acha que…** — and whether that is what the
   person wants.
3. **O que mais está te custando** — top 3 problems, each with the fix.
4. **Medidor de AI slop: X/10** — the tells, where they appear, and the
   authored alternative for this person.
5. **Notas por dimensão** — table: dimension, score, one-line reason. For
   landing pages this is the scorecard table (score, weight, points, delta).
6. **Achados** — Blocker → Major → Minor → Taste; each with location, what is
   wrong, why it matters, fix. For CVs, rewrite the 3 worst bullets as
   examples (using only facts the person gave; mark gaps as `[número real]`).
7. **O que funciona** — only what earned it, with evidence; "nada ainda" is a
   valid answer.
8. **Divergências** — where reviewers split and how it was resolved.
9. **Delta** (re-review only).
10. **Não verificado** — checks marked n/a, plus mode, members and models,
    rounds, and estimated cost.

## Common Mistakes

1. **Softening the verdict** to be nice; a 5 is a 5. The user asked for the
   harshest honest read.
2. **Inventing flaws to sound critical**; a finding without a location in the
   artifact is noise. Unconfirmed findings are dropped.
3. **Calling slop on a single tell** (Inter, dark mode). Slop is a cluster.
4. **Accusing the person of using AI.** Report how it reads, not how it was made.
5. **Telling reviewers to be harsh, critical or skeptical**, or giving them
   personas; rigor comes from the rubric and the blind structure.
6. **Leaking opinions** (the user's, yours, the previous report) into the brief.
7. **Using forks as reviewers or the judge**; they carry this conversation.
8. **Reviewing what is not on disk** (pasted images, unexported Figma).
9. **Grading effort or tech difficulty** instead of what the reader experiences.
10. **Spending the Figma MCP quota** when an export would do.
11. **Generating images** as redesign examples; describe the fix or point to
    real references instead.
12. **Counting projects instead of depth**: one flagship told in depth is a
    valid choice (see the scorecard calibrations).
13. **Editing the scorecard without a new version**, or computing totals by
    hand; both break the series that shows whether rounds improve.
14. **Losing facts between rounds**: a claim checked in round 4 and missing
    from `facts.txt` in round 5 becomes a false finding. Carry the ledger.
15. **Writing down a subagent's "contradicted" without opening the source**,
    or treating "not found in the repo" as invented.

## Scope

- **In scope:** developer CVs/resumes, cover pages, portfolio and personal
  landing pages, "about me" pages, link-in-bio pages, LinkedIn/GitHub profile
  text when given as text or screenshots; any stage from wireframe to live.
- **Out of scope:** implementing the fixes, code review, non-developer
  portfolios (the rubric still helps, but the anchors are calibrated for devs),
  judging the person.
