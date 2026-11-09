---
slug: gabi-archive
name: gabi.archive
repo: igorbeduin/gabi.archive
clone: ~/Coding/gabi.archive
board: 1
board_title: gabi.archive
hosts_strong:
  - gabi-archive.beduinigor.workers.dev     # production site
  - gabi-archive-admin.pages.dev            # admin panel
  - gabi-archive.pages.dev                  # legacy Pages build (stale, see rules)
hosts_weak:
  - github.com/igorbeduin/gabi.archive
  - localhost:4321                          # site dev
  - localhost:4322                          # admin dev
aliases: ["gabi.archive", "site da Gabi", "portfólio", "Archive", "Acervo", "Showcase", "colagens", "prancheta", "Trabalhos Selecionados", "Branding", "admin"]
speakers:
  Gabi: "Pedido da Gabi."
quote_line: "Pedido na gravação de revisão do site"
local_reference_paths:
  - ~/.var/app/org.telegram.desktop/data/TelegramDesktop/tdata/temp_data/   # Gabi's portfolio PDF ("portfoliodigital 2.pdf"; contact card "Let's talk!" = page 16)
  - ~/Downloads/
confirm: always
legacy_default: true             # run states from before 2026-11-09 have no project field and belong here
---

# gabi.archive

Gabi's digital portfolio (public site + media admin). Context skill:
`gabi-archive` (hub).

## Project-only rules

- **Gabi as speaker:** Gabi (the client) sometimes joins the call. Her merely
  agreeing is not her request; a request she makes is written in the issue as
  "Pedido da Gabi."
- **Local references:** a reference to a file only on the owner's machine
  (portfolio PDF, board, print) is found together with the owner before the
  issue is created (owner's rule, 2026-11-06). Search read-only in the paths
  above and in paths cited by repo issues (e.g. #53). PDFs over 100 MB: open in
  Chrome's PDF viewer in a new tab and screenshot. Crop the relevant part and
  attach it under "Referência", naming file and page. Only if it cannot be found
  now → `needs-info` asking for it.
- **Legacy build:** `gabi-archive.pages.dev` serves a stale build (it will be
  deleted in #82). A "regression" seen there is not evidence of a bug in
  production; check `gabi-archive.beduinigor.workers.dev` before filing, and
  comment on #82 instead (done on 2026-11-06 for the vanished prancheta).
- **Legacy runs:** the skill served only gabi.archive until 2026-11-09, so a
  run state without a `project` field belongs to this project
  (`legacy_default: true`). The two runs of 2026-11-06 were already migrated.
- **Vocabulary:** use the repo's `CONTEXT.md` terms (prancheta, bandeja, peça,
  Acervo, Showcase, halo…). Known mishearings: "relo" → halo, "faturas" →
  features, "pênndice" → referências.
