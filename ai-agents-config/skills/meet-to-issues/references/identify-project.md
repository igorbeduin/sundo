# Identifying the project of a recording

Decided by a blind council on 2026-11-09 (3 × opus, fable reviewer). Goal:
never write to a repo the owner did not intend, at the cost of one question per
recording.

## Phase A: settled facts (no question)

Checked in this order; the first that applies decides:

1. `state.json` has `project` (resume). A state without `project` predates the
   multi-project skill: it belongs to the profile with `legacy_default: true`.
   Write `project {slugs:[<that slug>], confirmed_by: legacy}` and `repo` on
   every item before anything else. Never ask the owner about it.
2. `src=<docId>` markers already exist on GitHub: they must all be in one
   registered repo, equal to the state's. Markers in a different repo → stop
   and ask the owner.
3. `--project <slug>` argument: use it, but stop and ask if the guard in phase
   C flatly contradicts it (every shared-screen segment shows another project's
   strong host).

## Phase B: evidence from the transcript (before asking)

Collect, per candidate project in `references/projects/`:

- aliases and product words spoken (profile `aliases`);
- known speakers (profile `speakers`);
- terms from the candidate clone's `CONTEXT.md` (`rg -i` on the term list);
- meeting title and Gemini notes (weak: whoever creates the meeting picks the
  title).

Never evidence: issue numbers or titles mentioned or shown on screen (an app
can render another project's issues; concrete cases are in the profiles'
"Project-only rules").

## The question (always, unless phase A decided)

One `AskUserQuestion` call, in Portuguese. Text written before the tool is often
hidden from the owner, so the evidence goes **inside** the question and option
descriptions, e.g. "Falas: '<alias>', '<termo do CONTEXT.md>' (00:03, 00:57);
título: '…'". Options:

1. `<recommended project> (recomendado)` with its evidence;
2. each other registered project;
3. "Mais de um projeto (dividir por pedido)";
4. "Só indexar no Notion, sem issues";
5. "Nenhum destes / criar projeto novo";
6. "Não fazer nada / aguardar instruções" (stop immediately when chosen).

A non-interactive run (no question tool) stops before any write and reports.
Store the answer in state: `project {slugs, confirmed_by: owner|argument|legacy,
evidence}`.

### "Nenhum destes / criar projeto novo"

The owner's rule (2026-11-09): a recording not tied to a registered project
leads to the question of creating a project. Ask, in one call:

- "Criar um projeto novo para esta reunião?" → options "Sim, criar projeto",
  "Associar a um projeto existente" (lists them), "Não associar a nenhum
  projeto", "Não fazer nada".
- **Sim:** interview the owner (name, GitHub repo if any, clone path, board,
  app hostnames, known speakers). Write `references/projects/<slug>.md` from
  `_template.md` on a hub branch, add the Notion "Projeto" option and view, open
  the hub PR (owner merges), then continue the run with the new project. A
  project without a repo is index-only (no issues).
- **Não associar:** write nothing to GitHub or Notion; record
  `project {slugs: [], confirmed_by: owner, decision: "none"}` in state so a
  re-run does not ask again.

## Phase C: guard after confirmation (only for runs that create issues)

Download the video and build the scene index only now. For each shared-screen
segment read the address bar at full scale (`meet_video.py frame … --scale 1`):

- only `hosts_strong` decide; `hosts_weak` (github.com/<repo>, localhost) count
  only when no strong host appears anywhere in the recording;
- the dominant strong host of the recording is the default repo of every item;
- an item goes to another repo only when the speech names that project
  explicitly, or the owner assigns it in the split;
- a strong host of another project inside a request's window → ask again for
  those items (one question per uncertain item, in one call, each with
  "Não fazer nada").

## Write safety

- Every `gh` command names the repo: `--repo <repo>` or a `repos/<repo>/…` path.
- Before each write, assert the target equals the item's `repo`.
- Per-repo preflight (clone remote, board title, labels) runs for every repo
  the run will write to; any mismatch stops before writing.
