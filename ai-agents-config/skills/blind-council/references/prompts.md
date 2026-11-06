# Prompt templates

Fill the `{placeholders}`. Keep the wording plain: no roles, no stances, no
adjectives that signal an expected answer. Every member gets the same text.

## Brief

```text
Date: {today}

Question
{one precise question or decision}

Context
{facts that are known, each stated once, without evaluation}

Unknowns
{what is not known; where it could be looked up}

Requirements
{hard constraints the user stated; write "None" if there are none}

Options to consider
{options in random order, each with the same amount of detail;
 write "Not limited to these" when other answers are acceptable}

Decision criteria
{what makes an answer better, in neutral terms}
```

## Leak check (fresh `sonnet` subagent, brief only)

```text
Below is a text that will be given to several people who must answer its
question independently.

1. Based only on the wording, does the author seem to expect or prefer a
   particular answer? If yes, which one, and which phrases suggest it?
2. Is any option described with more detail, warmth or certainty than the
   others? Quote the passages.
3. Is anything needed to answer well missing?

Text:
{brief}
```

## Round 1: independent answer

```text
{brief}

Answer the question above. Research as needed; when you rely on a source,
open it and cite its URL. Do not cite links you have not opened.

Reply in English using exactly these sections:
- Answer
- Key reasons (numbered)
- Evidence (claim → source)
- Assumptions
- Confidence (0–100) and why
- What would change my mind
```

## Round 2: cross-review (sent with SendMessage to the same member)

```text
Here are the answers given to the same question, in no particular order.
Evaluate them on their merits.

{Answer A}
{Answer B}
{Answer C}

1. For each answer: which claims hold up, which are wrong or unsupported, and
   what it misses. Check evidence where you can.
2. Give your final answer in the same sections as before. If it differs from
   your previous answer, name the specific argument or evidence that changed it.
   If nothing changed it, keep your answer.
```

## Stress test (fresh member, strongest model)

```text
{brief}

A proposed answer to this question follows. Evaluate whether it is correct
and complete. Look for concrete cases where it would fail, counterexamples,
wrong or unsupported claims, and alternatives it overlooks. State plainly what
holds up as well as what does not; it is fine to conclude it is right.

Proposed answer:
{leading answer, anonymized}

Reply in English with: Verdict (holds / holds with changes / does not hold),
Issues (each with evidence and severity), What holds, Confidence (0–100).
```

## Objection follow-up (to original members)

```text
A point was raised about the answers to this question:

{objection, anonymized, with its evidence}

Does it hold? If it does, how should the answer change? Reply with
your assessment and your final answer in the usual sections.
```

## Synthesis (fresh chair subagent)

```text
{brief}

Below are the final answers to the question above, in no particular order,
with the reviews they received.

{anonymized final answers}
{stress-test result and responses}

Write the best answer to the question, supported by the strongest evidence
presented. Do not average positions: decide on the merits. Keep any minority
position that was not refuted, and say what would need to be true for it to be
right. Report where the answers agreed and where they did not.
```
