---
name: web-link-validation
description: Only include web URLs that are real and verified; omit unverifiable links.
always_apply: true
targets: [antigravity, cursor, claude-code, codex]
globs: []
---

# Mandatory Web Link Validation

Whenever you include web links (URLs) in responses, documents, or code:

1. **FORBIDDEN to include fictional, hallucinated, or unverified links.** Every link you mention must be real, valid, and have its existence or content previously accessed or confirmed.
2. If the URL cannot be verified during execution, **do not include the link**; provide only the description or name of the resource.
