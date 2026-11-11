# Issue tracking

Work on Sundo is tracked as GitHub issues in `igorbeduin/sundo` and followed in **trama**, the owner's private issue-graph dashboard (`igorbeduin/trama`). trama reads only native GitHub data (issues, labels, sub-issues, "blocked by" relations, and open PRs linked with `Closes #N`), so nothing has to be kept in sync by hand. The model is the same one used by `igorbeduin/trama` and `igorbeduin/gabi.archive`; the canonical description is `docs/agents/grafo-de-issues.md` in the trama repository.

## Rules

1. **Every change starts from an issue.** A PR without an issue does not appear in trama. Open the issue first (or right after, for a small fix) and put `Closes #N` in the PR body.
2. **Issues are self-contained:** problem, acceptance, decisions already taken, dependencies and file paths. A decision taken in chat is written into the issue at once.
3. **Every later human action becomes an issue** labeled `ready-for-human` + a type, never only a line in chat or in a PR.
4. **Language:** issues and PRs may be written in Portuguese (the owner's language); rule and skill bodies stay in English (rule `english-rule-skill-bodies`).

## Labels

The set is copied from trama (`docs/agents/triage-labels.md` there).

| Group | Labels | Meaning |
| --- | --- | --- |
| Triage | `needs-triage` | The owner still has to evaluate it. Every new issue starts here plus a type. |
| | `needs-info` | A question is open in a comment. |
| | `ready-for-agent` | Fully specified; an agent can execute it alone. |
| | `ready-for-human` | Needs the owner (an account, a dashboard, a secret, a decision). |
| | `on-hold` | Deferred on purpose; a comment says why and what unblocks it. |
| | `wontfix` | Will not be done. |
| Type | `bug`, `feat`, `chore`, `docs` | Kind of work. |
| Priority | `P0` to `P3` | `P0` critical, `P1` high, `P2` normal (the default without a label), `P3` low. Priority is set by the owner. |

Sundo has no autonomous agent: the `agent-*` labels from trama are not used here.

## Relations

| Relation | Use it when | How |
| --- | --- | --- |
| Blocked by | One issue cannot start before another closes (including waiting for an event: the blocker is the issue whose closing is the event). | Issue page, *Relationships → Mark as blocked by*. |
| Sub-issue | A large piece of work is split into parts. | Parent issue, *Create sub-issue* or *Add existing issue*. |
| Related | Context only, no order. | A line `Relacionada a #N` in the body. |

Cross-repository blocks are allowed (for example, a Sundo issue blocked by a trama issue).

Through the API, when `gh` has no flag for it:

```bash
R=repos/igorbeduin/sundo
id() { gh api $R/issues/$1 --jq .id; }
gh api -X POST $R/issues/PARENT/sub_issues -F sub_issue_id=$(id CHILD)
gh api -X POST $R/issues/DEPENDENT/dependencies/blocked_by -F issue_id=$(id BLOCKER)
```

## Seeing Sundo in trama

trama lists only the private repositories included in its read-only GitHub token. `igorbeduin/sundo` must be selected in that token (trama `docs/deploy/README.md`, section on `GITHUB_TOKEN`); after that it shows up in trama's repository picker within about a minute.
