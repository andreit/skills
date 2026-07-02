# `gh` CLI

The GitHub CLI (`gh`) is the fallback when the GitHub MCP server is unavailable or lacks a tool. It's also the right choice for:

- **Git-local bridges** (`gh repo clone`, `gh pr checkout`) — actually fetch a branch into your working tree.
- **Workflow dispatch with runtime inputs** — `gh workflow run <file> -f key=value`.
- **Release asset upload/download** — MCP can list/get releases; only `gh release upload/download` moves files.
- **Secrets and variables** — MCP has no secret-write tools.
- **Actions cache management** — `gh cache list/delete`.
- **Everything else** via `gh api` (REST or GraphQL) — the escape hatch.

## Top-level command map

| Command | Purpose |
|---|---|
| `gh auth` | Log in / out / refresh / switch accounts / setup git credential helper. |
| `gh repo` | Repositories: create, clone, view, fork, list, edit, delete, archive, sync, set-default. |
| `gh issue` | Issues: create, list, view, close, reopen, comment, edit, delete, lock, pin, transfer, develop. |
| `gh pr` | Pull requests: create, list, view, checkout, checks, diff, review, merge, ready, close, reopen, comment, edit, revert, update-branch. |
| `gh workflow` | Actions workflows: list, view, run, enable, disable. |
| `gh run` | Workflow runs: list, view, watch, rerun, download, cancel, delete. |
| `gh release` | Releases: create, list, view, edit, delete, upload, download, delete-asset, verify, verify-asset. |
| `gh gist` | Gists: create, list, view, edit, delete, clone, rename. |
| `gh api` | Authenticated REST v3 or GraphQL v4 requests. |
| `gh search` | Search: repos, issues, prs, code, commits. |
| `gh browse` | Open repo/issue/PR/file/settings in the browser. |
| `gh label` | Labels: list, create, edit, delete, clone. |
| `gh secret` | Actions / Codespaces / Dependabot secrets: list, set, delete (repo / env / org). |
| `gh variable` | Actions / Dependabot variables: list, get, set, delete. |
| `gh cache` | Actions caches: list, delete. |
| `gh extension` | `gh-*` extensions: install, upgrade, remove, list, search, browse, create, exec. |
| `gh codespace` (`gh cs`) | Codespaces: create, list, view, ssh, code, jupyter, cp, ports, logs, rebuild, stop, edit, delete. |
| `gh org` | Organizations: list (small surface). |
| `gh project` | Projects v2: list, view, create, edit, close, delete, copy; item-add/create/edit/list/archive/delete; field-create/list/delete; link/unlink; mark-template. |
| `gh alias` | Command shortcuts: set, list, delete, import. |
| `gh config` | gh config: get, set, list, clear-cache — controls `git_protocol`, `editor`, `pager`, `browser`, `prompt`, telemetry, colors. |
| `gh completion` | Generate shell completion scripts. |
| `gh status` | Cross-repo summary of relevant issues, PRs, notifications. |
| `gh attestation` | Artifact attestations: verify. |
| `gh ruleset` | Repo rulesets: list, view. |
| `gh ssh-key`, `gh gpg-key` | Manage SSH / GPG keys. |
| `gh discussion` | Discussions (preview). |
| `gh copilot` | Copilot in the CLI (preview). |

## Most-used subcommands

### `gh repo`

```sh
# Create
gh repo create [<name>] --public --clone --add-readme --license mit --gitignore Node
gh repo create acme/api --private --source . --push --description "..."
gh repo create --template acme/next-starter my-new-app --clone

# Read
gh repo view [OWNER/REPO] [--web] [--json name,description,visibility,defaultBranchRef] [--jq]
gh repo list [<owner>] --limit 50 --visibility public --json name,description,pushedAt

# Modify
gh repo edit [OWNER/REPO] \
  --description "..." --homepage "https://..." \
  --default-branch main --visibility private \
  --enable-issues --enable-wiki --enable-projects --enable-discussions \
  --allow-squash-merge --delete-branch-on-merge

# Git-local bridges
gh repo clone OWNER/REPO [dest] [-- <git flags>]
gh repo fork [OWNER/REPO] --clone --remote

# Sync a fork
gh repo sync [OWNER/REPO] --source upstream/repo --branch main

# Set the default repo when the current dir has multiple GitHub remotes
gh repo set-default OWNER/REPO
```

### `gh issue`

```sh
gh issue create \
  --title "Bug: broken thing" \
  --body-file .github/ISSUE_TEMPLATE/bug.md \
  --label bug,triage --assignee @me --milestone Q3 \
  --project "Roadmap" [--web]

gh issue list --state open --author @me --label bug --search "sort:updated-desc" \
  --json number,title,labels,updatedAt --jq '.[] | "#\(.number) \(.title)"'

gh issue view <number> [--web] [--comments] [--json ...]
gh issue close <number> --comment "fixed in v1.4.0" --reason completed
gh issue reopen <number>
gh issue comment <number> --body "..." | --body-file - | --editor

gh issue edit <number> \
  --add-label needs-triage --remove-label bug \
  --add-assignee alice --milestone "Q3" \
  --add-project "Roadmap"

# Create a linked branch for an issue (starts the PR flow)
gh issue develop <number> --base main --branch-repo OWNER/REPO --checkout
```

### `gh pr`

```sh
# Create — --fill infers title/body from commit, --fill-first from just the first commit
gh pr create --fill --draft --base main --reviewer alice,bob \
  --label needs-review --milestone Q3 --project "Roadmap"

# Read
gh pr list --state open --author @me --draft=false --search "review-requested:@me" \
  --json number,title,url,statusCheckRollup
gh pr view [<number>|<branch>|<url>] [--web] [--comments] [--json ...]
gh pr diff [<number>] [--color always] [--patch] [--name-only]
gh pr status                     # cross-repo summary
gh pr checks [<number>] --watch --fail-fast --required

# Git-local bridge
gh pr checkout <number>

# Review
gh pr review [<number>] --approve
gh pr review [<number>] --request-changes --body-file review.md
gh pr review [<number>] --comment --body "..."

# Convert draft → ready
gh pr ready [<number>]

# Merge (choose strategy explicitly; --auto queues on required checks)
gh pr merge [<number>] --squash --delete-branch \
  [--body "release notes"] [--match-head-commit <sha>] [--admin]

# Other
gh pr comment <number> --body "..."
gh pr edit <number> --add-label foo --milestone Q3
gh pr close <number>            # without merging
gh pr reopen <number>
gh pr revert <number>           # opens a revert PR
gh pr update-branch [<number>]  # update PR branch from base
```

### `gh workflow`

```sh
gh workflow list [--all] [--limit N] [--json id,name,state,path]
gh workflow view <id-or-filename> [--yaml] [--ref] [--web]

# Dispatch a workflow_dispatch workflow with inputs
gh workflow run <file.yml> --ref main \
  -f environment=prod \
  -f version=1.2.3
# For complex input values, pipe JSON on stdin
gh workflow run <file.yml> --ref main --json < inputs.json

gh workflow enable <id>
gh workflow disable <id>
```

### `gh run`

```sh
gh run list [--workflow <file.yml>] [--branch main] [--event push] \
  [--status failure] [--user @me] [--limit 20] [--created "2026-07-01"] \
  [--json databaseId,name,status,conclusion,createdAt,url]

# View a run
gh run view [<run-id>] [-j <job-id>] [--log] [--log-failed] [--verbose] \
  [--exit-status] [--web]

# Live-tail an in-progress run
gh run watch [<run-id>] --exit-status --interval 5 --compact

# Re-run
gh run rerun [<run-id>]                       # re-run everything
gh run rerun [<run-id>] --failed              # only failed jobs
gh run rerun [<run-id>] --job <job-id>        # one job
gh run rerun [<run-id>] --debug               # with debug logging enabled

# Artifacts
gh run download [<run-id>] [-n <artifact-name>] [-D <dir>] [--pattern '*.log']

# Cancel / delete
gh run cancel [<run-id>]
gh run delete [<run-id>]
```

### `gh release`

```sh
gh release create <tag> [<files>...] \
  --title "v1.2.3" \
  --notes "Release notes body" \
  --notes-file NOTES.md \
  --generate-notes \
  --notes-start-tag v1.2.2 \
  --target main \
  --draft --prerelease --latest \
  --discussion-category "Announcements" \
  --verify-tag

gh release list [--limit N] [--exclude-drafts] [--exclude-pre-releases] \
  [--json tagName,name,isLatest,publishedAt]
gh release view [<tag>] [--web] [--json ...]

# Assets
gh release upload <tag> <files>... [--clobber]
gh release download [<tag>] [-p '*.tar.gz'] [-D dist/] [-A tar.gz|zip]

gh release edit <tag> \
  --tag <new> --target <branch> --title "..." --notes-file NOTES.md \
  --draft=false --prerelease=false --latest

gh release delete <tag> --yes --cleanup-tag
```

### `gh api` — the escape hatch

Positional: REST path (`repos/{owner}/{repo}/issues`) or literal `graphql`.

Placeholders `{owner}`, `{repo}`, `{branch}` auto-resolve from the current dir / `GH_REPO` env.

Method: auto-`GET` normally; auto-`POST` if any `-f` / `-F` fields are provided; override with `-X/--method`.

**Field flags**:
- `-f key=value` (`--raw-field`) — string parameter.
- `-F key=value` (`--field`) — typed: `true` / `false` / `null` / integers become JSON types; `@filename` reads value from file; `@-` reads stdin; `{owner}` placeholders resolved.
- Nested: `-F 'key[subkey]=value'`. Arrays: `-F 'key[]=v1' -F 'key[]=v2'`. Empty array: `-F 'key[]'`.

**Pagination**:
- `--paginate` — REST: follows `Link` header. GraphQL: requires `$endCursor: String` variable + `pageInfo{hasNextPage,endCursor}` in the query. Emits separate JSON objects per page.
- `--slurp` — wraps paginated pages into a single JSON array.

**Filtering**:
- `--jq <expr>` — post-filter with jq syntax.
- `--template <go-template>` — Go-template format. Helpers: `color`, `join`, `pluck`, `tablerow`, `hyperlink`, `timeago`, `autocolor`, `truncate`.

**Headers, previews, cache, hostname**:
- `-H 'Accept: application/vnd.github+json'`
- `-p <name>` — enable a preview API: `application/vnd.github.<name>-preview+json`.
- `--cache 1h` (or `3600s`) — client-side response cache.
- `--hostname github.example.com` — override for GHES.
- `--input <file>` or `--input -` — pre-built JSON body.

Examples:

```sh
# List open PRs I've been requested to review
gh api "search/issues?q=is:pr+is:open+review-requested:@me" --jq '.items[] | .html_url'

# List rulesets for the current repo
gh api /repos/{owner}/{repo}/rulesets --jq '.[] | {id, name, enforcement}'

# Dismiss a Dependabot alert (destructive — confirm first)
gh api -X PATCH /repos/{owner}/{repo}/dependabot/alerts/42 \
  -f state=dismissed -f dismissed_reason=tolerable_risk \
  -f dismissed_comment="Not exploitable in our config"

# GraphQL: pinned issues on a repo
gh api graphql -f query='
  query($owner:String!,$name:String!) {
    repository(owner:$owner, name:$name) {
      pinnedIssues(first:10) { nodes { issue { number title } } }
    }
  }' -F owner=cli -F name=cli --jq '.data.repository.pinnedIssues.nodes[]'
```

## `gh secret` / `gh variable`

```sh
# Repo secret (default scope)
gh secret set MY_SECRET < secret.txt
gh secret set MY_SECRET --env production            # environment scope
gh secret set MY_SECRET --org acme --visibility selected --repos repo1,repo2

gh secret list [--env <name>] [--org <org>] [--app actions|codespaces|dependabot]
gh secret delete MY_SECRET [--env production]

gh variable set MY_VAR --body "value"
gh variable list
gh variable get MY_VAR
gh variable delete MY_VAR
```

Never expose secret values on the command line where shell history captures them. Prefer stdin (`<`) or reading from env with `--body "$MY_SECRET"` only in sanitized shells.

## `gh cache`

```sh
gh cache list [--limit 30] [--key <partial>] [--ref refs/heads/main]
gh cache delete <cache-id-or-key>
gh cache delete --all       # nukes every cache in the repo (destructive)
```

## `gh browse` / `gh status`

```sh
gh browse                     # current repo's homepage
gh browse issues              # /issues
gh browse 42                  # issue/PR #42 (whichever exists)
gh browse path/to/file:20     # file at line 20 on default branch
gh browse -b feature/x        # switch branch context

gh status                     # cross-repo dashboard of issues + PRs + mentions
```

## JSON / jq / template idiom

Almost every `list` / `view` command supports:

- `--json <field1,field2,...>` — run without value to see available fields.
- `--jq <expr>` — filter with jq.
- `--template <tmpl>` — Go template with the formatting helpers listed above.

Cheat sheet:

```sh
# List PRs open against me with their URLs
gh pr list --search "review-requested:@me" --json number,title,url \
  --template '{{range .}}{{printf "#%v %s\n%s\n\n" .number .title .url}}{{end}}'

# One-line ID list for scripting
gh run list --status failure --limit 5 --json databaseId --jq '.[].databaseId'
```

## Enterprise / GHES

```sh
# Log in to a GHES instance
gh auth login --hostname github.example.com --scopes "repo,workflow"

# Target GHES for a single command
GH_HOST=github.example.com gh repo list acme

# Env-based auth for CI on GHES
export GH_ENTERPRISE_TOKEN=…    # never echo, never commit
```

## Aliases and extensions

```sh
gh alias set co 'pr checkout'
gh alias set --shell prc 'gh pr create --fill --draft && gh pr view --web'

gh extension install dlvhdr/gh-dash          # third-party TUI
gh extension upgrade --all
gh extension list
gh extension search
```

`gh` extensions are `gh-*` repos with an executable of the same name. They are **not** verified or signed by GitHub — vet them like any third-party tool.

## Tips for agents

- Prefer `--json <fields> --jq` over parsing human output. Human output changes; JSON keys are stable within a major.
- Use `gh api --paginate --slurp` to get a single JSON array for large list queries.
- `gh pr status` and `gh status` are cheap ways to answer "what should I be looking at right now?"
- `gh run watch <id> --exit-status` blocks and sets exit code on run failure — usable directly in scripts.
- When a `gh` subcommand refuses ("required check", "protected branch", "requires admin"), that is a repo policy — do not add `--admin` without confirming with the user.
