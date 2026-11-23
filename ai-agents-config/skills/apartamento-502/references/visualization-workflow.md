# Visualization workflow: renders, studies and the two tracking pages

How the 3D visualization work on the apartment is run: Blender renders on
Colab, layout/colour/furniture studies, and the two places the owner follows,
"Decisões do Apê 502" and "Apê 502 em 3D". Load this file whenever a request
touches renders, a decoration study, a furniture test in 3D, or either page.

**Notion is the primary place for both** (owner decision, 2026-11-23, so that
any AI with a Notion connector and the owner on the phone can read them): the
database "Decisões do Apê 502" and the page "Apê 502 em 3D", both children of
Planta do apartamento (IDs in `notion-map.md`). The Artifacts with the same
names are **viewers only** (full-screen galleries, interactive cards): update
them after Notion, never instead of it, and never read the owner's choices
from them anymore.

Facts about the apartment (measurements, decided items, prices) stay in Notion
and in each round's `RELATORIO.md`; this file only says where they are and how
to work. Re-read them before stating anything.

## 1. Where things are

| What | Where |
| --- | --- |
| Master scene (the single truth for the 3D) | `~/Courses/planta-apartamento/blender/ape_502.blend` |
| Work copies per study | `~/Courses/planta-apartamento/blender/work/ape_502_<room>_<round>.blend` |
| Results of each round | `~/Courses/planta-apartamento/blender/previews/<room>_<round>/` with `renders/` (PNG), `renders_web/` (JPG 1280), plans, scripts and `RELATORIO.md` (what changed, clearances, units spent) |
| Shopping research (products, stores, delivery, assembly) | `~/Courses/planta-apartamento/compras/<room>/` (`RELATORIO*.md`, `COMPARACAO_*.md`, `ONDE_COMPRAR_*.md`, product JSON) |
| Reference images (Pinterest pins, ad photos) | `~/Courses/planta-apartamento/referencias/` (local only, see owner rules) |
| Page sources (durable) | `~/Courses/planta-apartamento/blender/artifacts/` with a `README.md` listing every page, its folder and URL |
| Colab and Blender lessons learned | `~/Courses/planta-apartamento/blender/artifacts/LEARNINGS-colab-blender.md` |
| Copies for the owner | Google Drive via `rclone` remote `gdrive:`, folder `01 Documentos Pessoais/Imóvel/Planta e 3D/` (`Cena 3D (Blender)/` holds `ape_502.blend` and `ape_502_anterior.blend`; `Renders/<room> - opções…/<round>-<dd-mm>/` holds renders and the report) |

Never work on page sources in the session scratchpad only: a reboot clears it.
Edit the copy under `blender/artifacts/` (or copy it back there right after).

## 2. The pages

The two Notion places are described first; the viewers and study pages are
private Artifacts whose URLs are in `blender/artifacts/README.md`. Before
republishing an Artifact that this session
has not published yet, `Artifact` `read` it (or publish with `url` and merge
the live version the refusal returns: compare a few distinctive strings with
the local source; if the live page has content the source lacks, merge it in
first).

### "Decisões do Apê 502" in Notion (primary)

One row per question. The owner answers by setting `Escolha` (one shared
select; pick or create the value prefixed with the question, e.g. "Mesa da
sala · …") and optionally `Nota do dono`. On every invocation that touches
decisions, query the rows with `Situação` = 'Aberta' and non-empty `Escolha`
or `Nota do dono`: for each answer, set `Situação` = 'Decidida' and
`Decidido em`, act on the note, and run the update checklist (section 4).
A new question is a new row: title = the question, `Cômodo`, `Situação`
'Aberta', `Recomendada`, the body with the why, each option (render and plan
uploaded with the Notion file-upload tools, pros and cons with every number as
text, extra angles as file names plus the Drive folder), and an
instruction callout at the top. When a question is superseded, set
`Situação` = 'Substituída' and link the new row; never delete rows. Link the
matching Decoração row in `Linha da Decoração`.

### "Decisões do Apê 502" Artifact viewer (folder `decisoes/`, file `decidir.html`)

The visual viewer of the same questions. It declares the `db` capability; its
`escolhas` collection holds choices made before 2026-11-23 (already copied to
Notion).

- **Questions** are the entries of the JS array `const D=[ … ]`. Each entry:
  `id`, `room` (`sala`, `escritorio`, `quarto`), `short`, `q` (the question,
  numbered per room), `why` (context: what is already decided, what the
  options trade off), optional `plan:true` + `stack:true` (cards show render +
  plan), and `opts`.
- **Options** (`opts[]`): `v` (stable value saved in the db), `name`,
  `rec:true` for the recommended one, `img` (main render), optional `img2`,
  `plan` (plan image), `extra` (list of `[file, label]` thumbnails, the
  generic way to add more angles), `pros[]`, `cons[]`. Images are
  `img/<file>.jpg` without the extension in the data. The legacy `angles` key
  points to `img/v4x_<angles>_<k>.jpg`; use `extra` for new rounds.
- **Already decided** is an HTML table ("Já decidido") above the questions;
  each room also has a lead paragraph. Keep both in sync with Notion.
- **Legacy choices** are in the db collection `escolhas` (one document per
  question `id`: `opcao`, `rotulo`, `nota`, `em`). Notion is now where the
  owner answers; if the owner still picks something on the viewer, copy it to
  the Notion row and say so.
- A full-screen viewer is built in (click, ← →, swipe, "Tela cheia"). Keep it
  when editing.
- After replacing a question, check the array still parses (extract
  `const D=[…]` and `eval` it with `node`) and that every referenced image
  exists before publishing.

### "Apê 502 em 3D" in Notion (primary)

Same sections as the viewer below, as Notion blocks: a callout on top, tables
for calibration and finishes, one section per room with the current round
first and older rounds in toggles, the decision log as a table (data, item,
por quê) and "O que falta" as a to-do list. Update it with targeted edits
(`update_content` / `insert_content`), never `replace_content`.

### "Apê 502 em 3D" Artifact viewer (folder `ape-502-em-3d/`, file `ape-502-acabamentos.html`)

The project notebook: calibration against photos, finishes table, per-room
versions, proposals, decision log, what is left.

- Each room in "Propostas e escolhas" is a `div.room-block` with an `h3`
  carrying a version tag (`span.ver`) and a state pill (`span.pill` for
  chosen, `span.pill out` for in test or replaced). A new round goes in as a
  new block **above** the previous one; the previous one gets
  `pill out` "substituída pela <round>" and older rounds fold into
  `details.old`.
- **Decision log** (`section#decisoes`): one `div.log-item` per decision with
  date, what and why.
- **What is left** (`section#proximos`): checklist `li` / `li.done`. Tick what
  was done, add new owner actions.
- Bump the version and date in the header eyebrow and in the footer on every
  publish.

### Study pages and galleries

One-off pages (colour studies, product comparisons, full-screen galleries)
live in their own folders under `blender/artifacts/` and are listed in its
README. When the owner asks to "see the renders in full screen", build a
one-screen gallery: image fills the stage, tabs per group, filmstrip, ← → for
images, ↑ ↓ for groups, F for full screen, swipe on phones. `galeria-verona/`
(`tpl.html` + `data.json` → `sala-verona.html`) is the template.

### Publishing rules

- Images: JPG, renders 1280 px wide at quality ~84, plans up to ~900 px.
- One publish sends at most 255 files; a version holds at most 511. Send only
  new or changed files (files left out are kept). For a page near the limit,
  embed small images as base64 in the HTML instead of separate files.
- Publish with `url` (or the same file path within a session) so the link
  never changes, and give the owner the link in the reply.

## 3. Render rounds

### Before touching anything

1. Back up the master: copy `ape_502.blend` to the scratchpad and to Drive as
   `ape_502_anterior.blend` (keep only the latest previous copy there), and
   verify the copy.
2. Run studies on a work copy (`blender/work/…`); change the master only when
   the owner decided, or when a decision obviously applies everywhere (a
   bought item replaces the placeholder in every layout).
3. Blender is the 5.2 flatpak, run headless with `--filesystem` access to the
   project. In headless scripts some objects' saved positions can be stale:
   check positions against the plan before measuring clearances.

### Where to render

All renders, calibration tests and iterations run on **Google Colab** through
the `colab-gpu-jobs` skill (owner decision, 2026-11-12), never on the laptop.
Lessons that cost units before (details in `LEARNINGS-colab-blender.md`):

- wrap the local orchestration in `systemd-inhibit --what=sleep:idle`;
- confirm the job started (a STARTED marker or log line within 5 minutes);
- keep the VM alive with a `colab exec` at most every 8 minutes (it drops
  about 20 minutes after the last exec);
- download every image as soon as it exists, not at the end;
- restart Blender every 30 frames or fewer (materials turn black after about
  110 frames);
- at most 2 VMs at once; always stop them and confirm none is left;
- check the units balance before and after, and report the cost.

Set a unit cap for every round in the brief and stop before exceeding it.

### Calibration in use

Daylight: world "Mundo Nublado" at strength 32, AgX view; exposure per room
(escritório 4.25, quarto 1.0, sala 1.0). Night: world 0.015, exposure 0.5,
only the room's lamps (2700 K). Current renders: 1600 × 900, 768 samples,
OIDN. Wall paints are matched to the photos, not to the Suvinil hex (see the
"Calibração v2" section of the 3D page).

### Delegating

A round (modelling, clearances, renders) is long: give it to a background
subagent with a self-contained brief (files, decisions already taken, what to
render and name, output folder, unit cap, constraints: no purchases, no
`npx`, do not touch Notion, Drive or the pages). The main session publishes.
When the owner adds requests mid-round, send them to the same subagent
instead of starting another.

When the owner asks for progress, read the output folders and the Colab job
logs (file counts and timestamps) and give a time estimate in local time;
never read a subagent's transcript file.

### Modelling a real product

When the owner buys or considers a product, model it from the ad photos and
published dimensions, then prove fidelity: render it on a plain backdrop from
the same angle as the main ad photo and build a "photo × model" board. Keep
that board local (it contains the store's photo); only the model-only studio
render may go on a page.

## 4. After every decision or round: update checklist

Do all that applies, in this order, then give the owner the links:

1. **Master `.blend`** updated (backup first) when a decision changes the 3D.
2. **Round report**: `previews/<room>_<round>/RELATORIO.md` with what changed,
   the clearance table (minimum / comfortable per the `home-interior-design`
   skill), invalid options and why, files, units spent.
3. **Notion › Decoração**: a row per new item or option (Status `Testando`
   for options, `Aprovado` for decided or bought items with price and link,
   `Descartado` with the reason for dropped ones); update `Notas` of rows the
   decision affects, keeping their history (prepend the dated change).
4. **Decisões do Apê 502 in Notion**: add or update the question row (or
   mark it Decidida / Substituída), with images and every number as text.
5. **Apê 502 em 3D in Notion**: the room section, a decision log row, the
   "O que falta" list.
6. **Viewers** (Artifacts with the same names, plus any gallery): only when
   the round produced images the owner will browse; replace the question,
   the room lead and the "Já decidido" table; new room block, log entry,
   checklist and version on the 3D viewer.
7. **Drive**: new master (previous one as `ape_502_anterior.blend`) and the
   round's `renders_web/`, plans and report under `Renders/`.
8. **Memory**: one dated line in the project's visualization memory note
   (what was decided, what is pending for the owner).

## 5. Owner preferences for this work

- Decoration references come from the owner's Pinterest boards, one per room:
  sala "decoração de casa", quarto "Quarto", escritório "Escritório". Read
  them through the browser; save pins only locally under `referencias/`.
- Never re-host Pinterest pins or store/ad photos on a page or in Notion;
  pages show only our own renders.
- Room design reasoning (clearances, palettes, sizing) always goes through the
  `home-interior-design` skill, and its numbers appear on the plans.
- The owner likes many plants: offer a plant-heavy variant of the leading
  options.
- When the owner asks for periodic status ("a cada 5/10 minutos"), give a
  percentage or time estimate at that interval until the round ends.
- Decisions go to the Notion decisions database (with renders) before being
  asked in chat; when asking in chat, use the question tool with a "do
  nothing" option.
