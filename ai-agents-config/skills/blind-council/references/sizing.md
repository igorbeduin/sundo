# Member sizing by token cost

Choose how many instances of each model to run so the council spends where it
buys accuracy. Prices change: before relying on them, check the current table
(the `claude-api` skill or Anthropic's pricing page).

## Prices (Anthropic API, cached 2026-10-06, USD per 1M tokens)

| Model (`model` param) | Input | Output | Cost unit (Opus = 1) | Council use |
| --- | --- | --- | --- | --- |
| Fable 5.1 (`fable`) | 10.00 | 50.00 | 2.5 | Member, stress tester, chair |
| Opus 5.5 (`opus`) | 4.00 | 20.00 | 1 | Member, stress tester, chair |
| Sonnet 5.5 (`sonnet`) | 2.00 | 10.00 | 0.5 | Leak check only |
| Haiku 5.5 (`haiku`) | 0.10 | 0.50 | 0.025 | Not used |

On a Claude subscription the same ratios apply to usage limits instead of
dollars.

## Rough cost per member-round (estimates; measure and update)

| Member work | Tokens (in / out) | Opus | Fable |
| --- | --- | --- | --- |
| Reasoning only, no research | ~10K / 4K | ~$0.12 | ~$0.30 |
| Web research | ~60K / 8K | ~$0.40 | ~$1.00 |

Round 2 costs about as much as round 1 per member (the member's context is
re-read). Add the stress test and the chair (one member-round each) and the
leak check (negligible).

**Total ≈ members × rounds × member-round + stress test + chair.**

## Step 1: classify the question

- **Difficulty**
  - *Hard*: multi-step reasoning, contested evidence, novel design, high cost
    of error.
  - *Standard*: well-defined, mostly lookup or established practice.
- **Answer type**
  - *Checkable*: short answer that can be voted on (a number, an option, yes/no).
  - *Open-ended*: needs synthesis.
- **Tier**
  - *Lite*: reversible or low-stakes.
  - *Standard*: the default.
  - *Deep*: irreversible, expensive, or the user asks for maximum quality.

## Step 2: pick the preset

| Tier | Hard | Standard |
| --- | --- | --- |
| Lite | 3 × opus; stress test: fable | 3 × opus; stress test: opus |
| Standard | 2 × fable + 3 × opus; stress test: fable | 5 × opus; stress test: fable |
| Deep | 3 × fable + 4 × opus; stress test: fable; chair: fable | 7 × opus; stress test: fable |

Adjustments:

- **Checkable answers** use short outputs, so instances are cheap. Add
  instances of the same models (up to 9, odd), because sample-and-vote accuracy
  grows with count. Returns diminish and can turn negative on very hard
  queries, so stop growing once two additional members no longer change the
  vote.
- **Open-ended answers** gain little past 5 members. Spend the extra budget on
  stronger models (more `fable`), not on more members.
- **Research-heavy questions** make each member-round about 3× more expensive.
  Go down one tier unless the stakes require it.
- **User-given budget** ("até US$5", "barato"): compute the total with the
  formula above and drop to the largest preset that fits. Never go below 3
  members, and never fill seats with weaker models; use fewer members instead.
- **Mixing `fable` and `opus`** buys some diversity between comparable models.
  Keep at least one `fable` member on hard questions when the budget allows.

## Step 3: announce before spending

Compute the estimate with the formula above and write the plan line in the
format given in `SKILL.md` step 3, before the round-1 Agent calls. For the Deep
tier, or an estimate above about US$10, ask before running. In the final
report, state the estimate next to the members actually run.
