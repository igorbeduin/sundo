---
name: blind-council
description: >-
  Runs a blind council of Claude subagents: several independent members built
  on the strongest available Claude models answer the same neutral brief on
  their own, review each other's anonymized answers, get checked by a fresh
  reviewer with no stake, and converge on a decision with dissent preserved.
  Use when the user asks for multiple agents or models to research, decide,
  compare options, reach consensus, cross-check or debate something, or says
  "vários modelos", "multiagentes", "conselho", "consenso", "segunda opinião",
  "debate", "council", "second opinion".
---

# Blind Council

## Overview

Gets the best possible answer to one hard question or decision by combining
independent judgments from several strong Claude subagents, then checking them
against each other without letting anyone anchor, herd or play a role.

The core principle: **the orchestrator controls only the information, never the
attitude.** Members receive the same neutral brief and plain tasks ("answer",
"evaluate"), never personas, stances or labels such as critic, adversary or
devil's advocate. Contradiction comes from structure (independent drafts,
anonymized cross-review, a fresh reviewer with no stake), not from instructing
anyone to disagree.

Non-goals: routine questions a single model answers well (use the council only
when being wrong is costly or the question is contested); code review of a diff
(use a review tool); tasks that need members to edit files.

Evidence behind each rule (people, papers, existing tools):
[`references/evidence.md`](references/evidence.md).
Prompt templates: [`references/prompts.md`](references/prompts.md).
Member sizing and cost: [`references/sizing.md`](references/sizing.md).

## Dependencies

- The Agent tool (`subagent_type: general-purpose`), with the `model` parameter.
- No external CLIs or API keys.

## Quick Start

> "Usa o blind-council para decidir se migramos a fila do trama de Durable
> Objects para Queues."

## Workflow

### 1. Decide whether a council is worth it

- Checkable answer (math, fact, "does X exist") → a council can help, but
  aggregate by **vote**; extra debate rounds rarely add accuracy.
- Open-ended decision or research → full workflow below.

### 2. Write the brief (the only thing members ever see from you)

Use the brief template in `references/prompts.md`. It contains: the question,
the facts and constraints, the user's **requirements** (hard constraints the
user stated), the options to consider (if any) in **shuffled** order with equal
detail, the decision criteria, today's date, and the output schema.

Neutrality rules:

1. No hint of your own hypothesis or the user's hunch. A user preference is
   included only if it is a requirement, phrased as a constraint.
2. No personas, stances, roles, or "be critical/skeptical/creative".
3. Describe every option with the same level of detail and tone.
4. State output language and format explicitly (members inherit the user's
   global instructions, which can change their output).
5. Facts only: what is known, what is unknown, where to look.

**Leak check (mandatory):** give the brief alone to a fresh subagent
(`model: sonnet`) with the leak-check prompt.

- **Every check uses a new subagent**, re-checks included. Never resume the
  previous checker with SendMessage: it has seen the old version and its own
  critique, so it grades the diff instead of reading the text cold.
- **Pass** when the checker names no expected answer, or when the only lean
  it names comes from detail an option needs to be well defined (state that
  reason in one line to the user).
- **Otherwise rewrite and re-check, at most 2 rewrites.** If a lean remains
  after the second rewrite, proceed and list the residual lean in the final
  report.

### 3. Choose the members by token cost

Follow [`references/sizing.md`](references/sizing.md): classify the question
(difficulty, answer type, tier), pick the preset that sets **how many
instances of each model** to run, and adjust for budget.

**Announce the plan before launching round 1 (mandatory).** Write it to the
user in the message before the round-1 Agent calls, in this format, with a
dollar estimate computed from `sizing.md`:

> Conselho: tier Lite, pergunta Hard/Open-ended · membros 3 × opus · revisor
> final 1 × fable · até 2 rodadas · custo estimado ~US$2–4

For the Deep tier, or an estimate above about US$10, ask the user before
running.

- Members come only from the **top-tier** models of the Agent tool's `model`
  parameter (currently `fable` and `opus`); check the options at run time.
  Weaker models (`sonnet`, `haiku`) never fill member seats: weak members pull
  strong ones down. `sonnet` runs only the leak check.
- Several instances of the same model are expected; each one is an
  independent sample. Always an odd number of members, 3 at minimum.
- Members are always **fresh** subagents (never forks): a fork inherits this
  conversation, including the user's hunches and your own reasoning.

### 4. Round 1: independent answers (parallel)

Send the identical brief with the round-1 prompt to every member in the same
message (one Agent call each, run in parallel).

Each member returns: answer, key reasons, evidence with verified sources,
assumptions, confidence (0–100), and what would change their mind.

Keep every round-1 answer; it counts in the final aggregation even if its
author later changes their mind.

### 5. Anonymize

Rewrite each answer into the output schema in neutral wording (this also
removes the stylistic tells that let a model recognize its own text), label the
answers with letters in **random order**, and keep a private mapping. Never
tell a member which answer is theirs, how many members agree, or which answer
is leading.

### 6. Round 2: cross-review (parallel)

Continue each member with SendMessage (so it keeps its own research) and send
the cross-review prompt with all anonymized answers: evaluate claims (what
holds, what is wrong or unsupported, what is missing), check evidence where
possible, then give a final answer. Changing an answer requires naming the
specific argument that caused it.

Stop here when the final answers converge with no unresolved substantive
objection. Otherwise run at most one more round (3 rounds total, hard cap).

### 7. Stress test by a fresh reviewer

Spawn one **new** member (strongest model, took no part in rounds 1–2). Give it
the brief plus the leading answer as "a proposed answer" (never "the
consensus") with the stress-test prompt: evaluate whether it is correct, look
for concrete failure cases, counterexamples and overlooked alternatives, and
say plainly what holds. It must be free to conclude the proposal is right.

If it raises a substantive objection backed by evidence, send that objection
(anonymized, attributed to no one) to the original members for one response,
then aggregate.

### 8. Aggregate

- Checkable answers: vote, weighting by stated confidence; include round-1
  answers. Discount any change of answer that names no new argument.
- Open-ended: a fresh chair subagent (wrote no answer) synthesizes from the
  anonymized final answers with the synthesis prompt; it must keep minority
  positions that were not refuted.
- Consensus = a clear majority **and** no unresolved substantive objection.
  Unanimity is not proof, especially within one model family: members share
  training errors, so require evidence for every load-bearing claim.
- No consensus → report the split honestly. Never force agreement.

### 9. Drift check

Compare the final answer with the original question and the user's
requirements. If it drifted, say so and correct.

### 10. Report to the user

Use the output contract below, in the user's language.

## Output contract

1. **Decision / answer**, with overall confidence.
2. **Agreement map:** who converged, on what; where they split.
3. **Strongest objections** and how each was resolved (or not).
4. **What would change the decision.**
5. **Members:** who took part, which models (de-anonymized now), rounds run, who changed
   position and why; residual brief lean, if any; estimated cost.
6. **Sources:** only links a member actually opened; re-verify any link you show.

## Common Mistakes

1. **Assigning attitudes** ("you are the critic/adversary/devil's advocate").
   Forced opposition disagrees even with correct answers and lowers quality.
2. **Leaking the hypothesis** through option order, wording, or detail level.
3. **Using a fork as a member**; it carries the whole conversation's bias.
4. **Showing named or self-labeled answers** in cross-review; members defer to
   peers and favor their own text.
5. **Telling the stress tester that a majority agrees**; it invites conformity.
6. **Too many rounds**; accuracy and independence fall after 2–3.
7. **Diluting the council with weak models.**
8. **Dropping dissent** in the synthesis, or treating unanimity as truth.
9. **Missing members silently**: if a member fails, rerun it or say so.
10. **Re-checking the brief with the same checker**; always spawn a new one.
11. **Launching round 1 without the plan line** (tier, members per model,
    rounds, estimated cost).

## Scope

- **In scope:** decisions, research questions, option comparisons, plans,
  fact-checking, any question where independent judgment helps.
- **Out of scope:** editing code or files through members; diff review;
  questions with a cheap, authoritative answer (run it, look it up).
