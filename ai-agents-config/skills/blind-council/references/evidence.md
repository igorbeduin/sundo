# Evidence behind the protocol

Researched 2026-11-06. Links were opened and confirmed at that date.

## People and products using councils

| Who | Method | Anti-bias idea worth keeping |
| --- | --- | --- |
| Andrej Karpathy, [llm-council](https://github.com/karpathy/llm-council) | Independent answers → anonymized peer ranking → chairman synthesis | Hide identities during review; drafts before seeing peers |
| Perplexity, [Model Council](https://www.perplexity.ai/hub/blog/introducing-model-council) | 3 models in parallel → synthesizer shows agreement and disagreement | Disagreement is surfaced, not hidden |
| Peter Steinberger, [oracle](https://github.com/steipete/oracle) | Second-model review grounded in repo files; `--models` panel | Ground critique in real artifacts |
| Anton Babenko, [deliberation](https://github.com/antonbabenko/deliberation) | Orchestrator records its verdict blind before the panel; issues accepted/dismissed with reasons; ≤5 rounds | No self-approval; logged dismissals; date injected into prompts |
| Trail of Bits, [second-opinion](https://github.com/trailofbits/skills/tree/main/plugins/second-opinion) | Identical input to each reviewer, independently, report only | No stances, no cross-contamination |
| BeehiveInnovations, [PAL MCP `consensus`](https://github.com/BeehiveInnovations/pal-mcp-server/blob/main/docs/tools/consensus.md) | Sequential models with for/against/neutral stances | Counter-example: assigned stances are an explicit bias source |

## Research findings and how the protocol uses them

- **Voting does most of the work.** [Choi, Zhu, Li 2025, "Debate or Vote"](https://arxiv.org/abs/2508.17536);
  [Huang et al. 2023](https://arxiv.org/abs/2310.01798);
  [Smit et al. 2023, "Should we be going MAD?"](https://arxiv.org/abs/2311.17371);
  [Zhang et al. 2025](https://arxiv.org/abs/2502.08788).
  → Vote for checkable answers; keep debate short.
- **The original debate result** ([Du et al. 2023](https://arxiv.org/abs/2305.14325))
  shows gains, but models were "agreeable" and converged on wrong answers.
  → Contested; rounds capped.
- **Forced devil's advocate hurts.** In Smit et al., the angel/devil setup ended
  worse than the first agent's answer because the devil disagrees even with
  correct answers. [Liang et al. 2023](https://arxiv.org/abs/2305.19118): only
  moderate disagreement helps; forcing it polarizes.
  → No stances or adversary labels; contradiction comes from structure.
- **Personas do not improve accuracy.** [Zheng et al. 2023](https://arxiv.org/abs/2311.10054)
  (162 personas, no gain); [Gupta et al. 2023](https://arxiv.org/abs/2311.04892).
  → No personas.
- **Conformity and herding.** [Weng, Chen, Wang 2025](https://arxiv.org/abs/2501.13381)
  (bigger majorities and more rounds → more conformity);
  [Wynn, Satija, Hadfield 2025](https://arxiv.org/abs/2509.05396) (correct
  answers flip to wrong); [Yao et al. 2025](https://arxiv.org/abs/2509.23055)
  (sycophancy). → Never reveal the majority; changes need a named argument;
  round-1 answers stay in the vote.
- **Identity skews debate.** [Choi, Zhu, Li 2025, anonymization](https://arxiv.org/abs/2510.07517);
  [Panickssery, Bowman, Feng 2024](https://arxiv.org/abs/2404.13076) (models
  recognize and favor their own text). → Anonymize and rewrite answers in
  neutral wording; shuffle order.
- **Position and verbosity bias in judges.** [Wang et al. 2023](https://arxiv.org/abs/2305.17926);
  [Shi et al. 2024](https://arxiv.org/abs/2406.07791);
  [Saito et al. 2023](https://arxiv.org/abs/2310.10076). → Random order;
  normalized format; evidence over length.
- **Diversity vs. strength.** Mixed panels help when members are comparably
  strong ([ReConcile](https://arxiv.org/abs/2309.13007);
  [Verga et al. 2024, juries](https://arxiv.org/abs/2404.18796)); sampling
  the single best model beats mixing in weaker ones
  ([Li et al. 2025, Self-MoA](https://arxiv.org/abs/2502.00674)).
  → Only top-tier models; sample the strongest several times.
- **More instances: helps, then saturates.** Sample-and-vote accuracy grows
  with the number of agents ([Li et al. 2024, "More Agents Is All You Need"](https://arxiv.org/abs/2402.05120));
  it can rise then fall, helping easy queries and hurting hard ones
  ([Chen et al. 2024, "Are More LLM Calls All You Need?"](https://arxiv.org/abs/2403.02419));
  open-ended evaluation peaked at 3–4 members ([ChatEval](https://arxiv.org/abs/2308.07201)).
  → Sizing presets: up to 9 for checkable votes, ≤5 for open-ended.
- **Synthesis beats picking** on open-ended tasks
  ([Mixture-of-Agents, Wang et al. 2024](https://arxiv.org/abs/2406.04692)).
  → Chair synthesizes; does not just choose.
- **Critique works when anchored to evidence.** [Kamoi et al. 2024](https://arxiv.org/abs/2406.01297);
  [McAleese et al. 2024](https://arxiv.org/abs/2407.00215) (critics also
  invent bugs). → Objections must carry evidence and severity.
- **Problem drift.** [Becker et al. 2025](https://arxiv.org/abs/2502.19559)
  (76–89% of generative debates drift). → Final drift check.
- **Same-family errors are correlated.** [Goel et al. 2025](https://arxiv.org/abs/2502.04313).
  → Unanimity is not proof; require evidence for load-bearing claims.

## Open question

No study found directly measures whether telling a model to argue a stance it
believes is wrong degrades its own reasoning. The protocol avoids the risk by
never assigning stances.
