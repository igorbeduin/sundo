---
slug: trama
name: trama
repo: igorbeduin/trama
clone: ~/Coding/trama
board: 2
board_title: trama
hosts_strong:
  - trama.beduinigor.workers.dev            # app (behind Cloudflare Access; the Access login screen counts too)
hosts_weak:
  - github.com/igorbeduin/trama
  - localhost:5173                          # Vite dev
  - localhost:4610                          # E2E mock server
aliases: ["trama", "grafo", "fila", "relógio", "aba Agente", "aba Consumo", "aba Triagem", "próxima do agente", "agent clock"]
speakers: {}
quote_line: "Pedido na gravação de revisão da trama"
local_reference_paths: []
confirm: always
legacy_default: false
---

# trama

The owner's private app that shows GitHub issue graphs live, plus the agent
clock. Context skill: `trama` (hub).

## Project-only rules

- **gabi.archive inside trama is not evidence:** trama renders the issue graph
  of other repos, including gabi.archive, and links every node to
  `github.com/igorbeduin/gabi.archive/issues/N` (`src/web/agent-view.ts`). Issue
  numbers, titles and those github.com pages on screen during a trama
  walkthrough do not make a request about gabi.archive. A remark about how
  trama shows a node is a trama request.
- **Requests about a gabi.archive issue's content** seen inside trama ("essa
  issue do gabi devia…") go to the owner in the split question; never route
  them on your own.
- **Sister issues:** a defect that applies to both repos becomes one issue in
  each, each saying "Issue irmã: <repo>#N".
- **Creating issues:** trama's `docs/agents/issue-tracker.md` prescribes REST
  creation (`gh api -X POST repos/igorbeduin/trama/issues …`) and
  `gh project item-add 2`; follow it.
- **Production needs Access login;** for screenshots of the UI as extra
  evidence prefer the E2E mock (`node e2e/mock-server.ts --port 4610`).
