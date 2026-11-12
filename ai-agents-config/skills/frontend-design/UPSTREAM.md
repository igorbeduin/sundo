# Upstream

This skill is vendored, unchanged, from Anthropic's public skills repository.

| Field | Value |
| --- | --- |
| Source | https://github.com/anthropics/skills/tree/main/skills/frontend-design |
| Pinned commit | `41bbe19d1a1a7eaab5e7bb9050a417e5c6cffc8f` (2026-09-03) |
| License | Apache License 2.0, see `LICENSE.txt` |
| Local changes | None. `SKILL.md` and `LICENSE.txt` are byte-identical to the pinned commit; only this file was added. |

## Updating

1. Compare the pinned commit with upstream `main`:
   `gh api repos/anthropics/skills/compare/41bbe19...main --jq '.files[] | select(.filename | startswith("skills/frontend-design/")) | .filename'`
2. Read the diff before pulling it in. Reject updates that add scripts, hooks or network fetches without a review.
3. Replace `SKILL.md` and `LICENSE.txt`, update the commit and date above, and open a pull request.

Do not also install the Claude Code `frontend-design` plugin: it would load a second copy of the same skill.

The companion skill `web-ui-house` holds the owner's own rules and is applied together with this one.
