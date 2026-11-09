# Issue format and GitHub commands

The repo's own rules win: re-read `docs/agents/issue-tracker.md`,
`docs/agents/triage-labels.md` and `.github/ISSUE_TEMPLATE/*.yml` of the
target repo on every run (they also say how to create issues: `gh issue create`
or REST). This file only fixes what the skill adds.
`<repo>` and `<board>` come from the project profile
(`references/projects/<slug>.md`); every command names the repo explicitly.

## Body skeleton (Portuguese)

```markdown
<!-- meet-to-issues src=<docId> item=<docId>@<seconds> -->
## Contexto
<what is wrong / wanted, in the repo's CONTEXT.md terms>
<the profile's speaker label (profile `speakers`), when a known non-owner speaker made the request>

<profile quote_line> (Meet, <dd/mm/aaaa>, <mm:ss>–<mm:ss>):

> "<verbatim transcript quote>"

## Reprodução            (bug)   |   ## O que fazer   (feat/chore/content/docs)
...

<!-- meet-to-issues:images -->

## Aceite
- ...

## Decisões já tomadas
- <only what was said in the recording; options the owner allowed>

## Arquivos
- `<path>`: <why> (found with rg in the clone; never guessed)

## O que não fazer
- ...

## Pendências            (only if any; the issue then also gets needs-info)
- ...
```

- Title: Conventional prefix as in the target repo's templates (`fix: `,
  `feat: `, `chore: `, `docs: `; `content: ` exists only where the repo has the
  `content` label).
- Labels: `needs-triage` + one type label that exists in the repo
  (`gh api repos/<repo>/labels`); add `needs-info` when there are Pendências. Never `P*`, `ready-*`, `on-hold`.
- Related closed issue: `Relacionada a #N` in Contexto. Partial match:
  `Possível duplicata de #N`.
- Images block after upload: a bold line "Quadros da gravação" + one line per
  image saying the timestamp and what it shows, then the `<img …>` markup.
  Dropped image: "Imagem omitida: <reason>". A live-site screenshot (extra
  evidence only) goes after the recording frames with the caption
  "Não é da gravação: screenshot de <URL> em <dd/mm/aaaa>, <what it shows>".
- Notion: the run's Notion page is not linked from the issue body (the index
  links to the issues, not the other way around).
- Pending images: add `<!-- meet-to-issues images=pending -->` and the visible
  line "Imagens pendentes: serão anexadas na próxima execução da skill."
- Never write that an external fact was "conferido/verificado".

## Marker scan (REST, paginated; not the search API)

```bash
# run for every repo in references/projects/ (reconcile scans all of them)
gh api --paginate "repos/<repo>/issues?state=all&per_page=100" \
  --jq '.[] | select(.body != null and (.body | contains("meet-to-issues src="))) | {number, state, title, body}'
gh api --paginate "repos/<repo>/issues/comments?per_page=100" \
  --jq '.[] | select(.body | contains("meet-to-issues src=")) | {id, issue_url, body}'
```

The issues listing also returns PRs; ignore items with `pull_request`.

## Create, board, update

```bash
# when the repo's issue-tracker.md uses gh issue create
url=$(gh issue create --repo <repo> --title "…" --body-file body.md \
  --label needs-triage --label bug)
# when the repo's issue-tracker.md prescribes REST creation
url=$(gh api -X POST repos/<repo>/issues -f title="…" -F body=@body.md \
  -f 'labels[]=needs-triage' -f 'labels[]=bug' --jq .html_url)
gh project item-add <board> --owner igorbeduin --url "$url"   # gh 2.63: no --project flag
gh api -X PATCH repos/<repo>/issues/N -F body=@body-final.md
gh api -X POST repos/<repo>/issues/N/comments -F body=@comment.md
```

## Dependencies (gh 2.63.2 has no blocked-by flag)

```bash
id=$(gh api repos/<repo>/issues/BLOCKER --jq .id)
gh api -X POST repos/<repo>/issues/BLOCKED/dependencies/blocked_by -F issue_id="$id"
```
