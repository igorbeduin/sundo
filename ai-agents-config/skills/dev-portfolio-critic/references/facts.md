# Verified facts ledger

One file per target, outside any repository:
`~/.local/share/dev-portfolio-critic/reports/<target-slug>/facts.md`.
It carries what was already checked from one round to the next, so reviewers
do not lose points to a fact that a previous round had settled, and a wrong
check is corrected once instead of coming back.

## Entry format

```markdown
- **F12.** {one neutral claim, in English}
  - Status: confirmed | stated by the person | contradicted
  - Source: {path:line at commit | issue/ADR | URL | person, in chat | note}
  - Checked: {YYYY-MM-DD} by {orchestrator | person}
  - Valid: stable | until re-measured | while {condition}
  - Quote: "{short quote from the source, when it settles the wording}"
```

Keep ids stable. Group entries by topic (career, flagship, measurements,
decisions). Decisions of the person ("no photo", "no response time") go under
their own heading: they are constraints, not facts about the work.

## What goes in

- Facts only, as a statement that would still be true if the page did not
  exist. Never a score, verdict, finding, ranking, reviewer wording, or an
  opinion (the user's or yours).
- **Only what you opened yourself.** A subagent's fact-check is a lead: open
  the primary source before writing "confirmed" or "contradicted". Most of
  all for "contradicted", which a hurried reading gets wrong.
- "Not found in the repository" is not "contradicted" and not "invented".
  Look in the other places the person keeps facts (project notes, chat
  exports, CV, issues) and ask before treating a claim as unsourced.
- Keep the conditions with the number: tool, machine, date, build, runs.
  Never join two numbers from different measurements into one before/after.
- Nothing sensitive: no private messages verbatim, no credentials, no data
  about third parties beyond what the page itself shows.

## Use in a round

1. **Before the brief:** read the ledger, re-check every entry whose `Valid`
   is not `stable` (live status, measurements, counts, anything that changed
   since `Checked`), then copy the claims that still hold, with their source,
   into `facts.txt` in the review directory. Leave out ids, statuses and
   history. The leak check covers `facts.txt` too.
2. **Every claim on the page** that the previous judge or orchestrator had to
   look up belongs in the ledger before the next round starts. If a judge
   lists something as "could not be checked" and you can check it, add it.
3. **After step 8 of the workflow:** add or correct entries from this round's
   verification.

## Corrections

Do not delete a wrong entry. Change its status, add a line
`- Corrected: {date}, was "{old claim}", because {what the source says}`, and
add a dated note to the report of the round that used it. Scores already
recorded stay as they are; the note says which ruling leaned on the error.
