# Prompt templates

These follow the `blind-council` neutrality rules: members get the same text,
plain tasks, no personas, no stances, no "be critical". Rigor comes from the
rubric anchors, the evidence requirement and the blind structure. The blunt
voice belongs only to the final report written by the orchestrator.

Fill `{placeholders}`. Paths must be absolute.

## Brief (identical for every member and the judge)

```text
Date: {today}

Task
Evaluate the artifact(s) below as a reviewer who receives many developer
applications. Score them with the rubric and the AI slop catalog, and list
every finding with evidence.

Artifacts (open every file; images with the Read tool, PDFs with Read pages)
{list: absolute path → what it is (e.g. desktop first screen 1440x900,
 mobile full page 390 wide, CV page 1, extracted text, slop_scan output,
 capture notes)}

Context
- Artifact type and stage: {CV | landing page | both}; {wireframe | design
  mockup | live site | PDF}
- Target: {role, seniority, market/country, language, kind of opportunity}
- Audience: {recruiters | engineering managers | clients | a specific person}
- Facts the person stated about themselves: {only facts, e.g. "work was at
  companies with closed systems"; no opinions about the design}

Verified facts
{absolute path to facts.txt: checked claims with sources, for verifying what
 the artifact says; omit the section when there is none}

Unknowns
{what cannot be judged from these inputs, e.g. "no live URL: performance n/a"}

Rubric and catalog (read fully before scoring)
- {skill_dir}/references/rubric.md
- {skill_dir}/references/ai-slop.md
- Landing pages only: {skill_dir}/references/scorecard.md and
  {skill_dir}/references/sources.md

Output
Reply in English with exactly these sections:
1. Ten-second read: what a reader believes about the person after 10 s.
2. Scores: one line per rubric dimension, "name: score/10 — one-line reason
   with evidence" (or n/a with why).
3. Slop meter: 0–10 with the top tells and where each appears.
4. Findings: numbered; each with severity (Blocker/Major/Minor/Taste),
   location (artifact + section/element/region), what is wrong, why it costs
   the person, concrete fix.
5. What works: only items with evidence; "none" is acceptable.
6. Overall score, verdict (Pronto / Corrigir antes / Refazer) and the single
   biggest problem.
7. Landing pages only. Scorecard: a JSON block with the eleven dimension
   keys from scorecard.md (score 0–10 each) and the list of triggered gate
   keys, per variant, followed by one line of evidence for every score of 7
   or more and for every gate. Do not compute totals.
8. Confidence 0–100 and what you could not check.
```

## Leak check (fresh `sonnet` subagent, brief only)

Use the leak-check prompt from `blind-council/references/prompts.md`. Most of
the brief is fixed; the variable parts most likely to leak are the Context
lines (e.g. "the person is proud of the hero", "I think it looks great").

## Round 2: cross-review (SendMessage to each member)

```text
Below are independent evaluations of the same artifacts, labeled A, B, C in
random order (one of them may be yours; it is not marked).

{anonymized evaluations, rewritten into the same schema and neutral wording}

1. For each evaluation, list findings you think are wrong or unsupported by
   the artifacts, with the evidence (open the files again if needed).
2. List findings present in another evaluation that you missed and now
   accept, with why.
3. Give your final evaluation in the original output format. If you change a
   score by 2 or more, or the verdict, name the specific argument that caused
   it.
```

## Judge / chair (fresh `fable` subagent; never a member)

```text
{brief}

Below are final evaluations from independent reviewers, labeled in random
order, plus their first-round versions.

{anonymized round-1 and round-2 evaluations}

Open the artifacts yourself and check every Blocker and Major finding against
them. Then produce the final evaluation in the original output format, with
these additions:
- For every finding: "confirmed" (you saw it), "not confirmed" (drop it), or
  "taste" (keep, labeled).
- Disagreements: where reviewers split and which side the artifacts support;
  keep any unrefuted minority finding, marked as such.
- Final scores and verdict follow the rubric rules (overall gated by the
  first 10 seconds; scores of 7+ cite evidence).
```

## Quick judge (quick mode; single fresh `fable` subagent)

```text
{brief}

Open every artifact and produce the evaluation in the output format. Check
each Blocker and Major finding against the artifacts before listing it.
```

## Delta (orchestrator only, after the judge; never shown to members)

Compare the new final evaluation with the previous report: list what was
fixed, what is still broken, what regressed, and the score changes. Members
and the judge never see the previous report, so they cannot anchor on it.
