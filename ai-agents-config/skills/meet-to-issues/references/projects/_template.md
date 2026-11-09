---
# Machine-facing routing data for meet-to-issues. This file is the copy the
# skill reads; a project's context skill (if any) only points here.
slug: example-project            # kebab-case, equals the file name
name: example-project            # value of the Notion "Projeto" option
repo: igorbeduin/example         # null for a project without a GitHub repo (index-only)
clone: ~/Coding/example          # null when repo is null
board: 3                         # GitHub Project number (gh project list --owner igorbeduin)
board_title: example             # exact Project title, checked live every run
hosts_strong:                    # app hostnames that identify the project in the address bar
  - example.beduinigor.workers.dev
hosts_weak:                      # github.com/<repo> and localhost ports (can collide)
  - github.com/igorbeduin/example
  - localhost:5173
aliases: ["example", "nome falado do projeto"]   # spoken names and product words
speakers: {}                     # known non-owner speakers, e.g. {Nome: "Pedido de Nome."}
quote_line: "Pedido na gravação de revisão do projeto"
local_reference_paths: []        # where owner-machine references usually live
confirm: always                  # always | on_doubt (on_doubt only by owner decision)
legacy_default: false            # true only for the project that owns pre-multi-project states (one profile at most)
---

# <name>

## Project-only rules

- Rules that apply only to this project's recordings (speaker rules, things on
  screen that are not evidence, where local references live).

## Adding a project (checklist)

1. Copy this file to `references/projects/<slug>.md` and fill every field.
   Verify `board`/`board_title` with `gh project list --owner igorbeduin`
   and `repo` with `git -C <clone> remote get-url origin`.
2. The repo should have `AGENTS.md`, `CONTEXT.md`, `docs/agents/issue-tracker.md`,
   `docs/agents/triage-labels.md` and `.github/ISSUE_TEMPLATE/`. If it does
   not, say in "Project-only rules" which files replace them.
3. Add the `name` as an option of the "Projeto" property in the Notion
   database and a filtered view (see `../notion-index.md`).
4. If the project has a context skill in the hub, add one line pointing to
   this file.
5. Hub branch → PR; run `~/.config/ai-agents/sundo-doctor.sh`. No linker run is
   needed for files added inside this skill folder.
