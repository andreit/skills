# Repositories

Repository operations span create/fork/clone/archive/transfer, branch and tag management, protected branches and rulesets, file contents (single-file vs. batch), and collaborators/permissions. This reference covers the GitHub-server side; local `git` primitives (add/commit/rebase/cherry-pick) are baseline agent knowledge.

## Create, fork, transfer, archive, delete

### Create

```sh
# Personal repo
gh repo create my-app --public --add-readme --license mit --gitignore Node --clone

# Org repo
gh repo create acme/api --private --description "API server"

# From an existing local dir
gh repo create acme/api --private --source . --push --description "..."

# From a template repo
gh repo create --template acme/next-starter my-new-app --clone --public
```

MCP: `create_repository` (owner, name, description, private, autoInit, gitignoreTemplate, licenseTemplate).

### Fork

```sh
gh repo fork acme/upstream --clone --remote --org my-org
```

MCP: `fork_repository` (owner, repo, organization).

### Transfer / rename / change visibility (destructive — confirm)

```sh
# Transfer to another user or org — NOT undoable via CLI, must be undone manually
gh api -X POST /repos/{owner}/{repo}/transfer -f new_owner=<user-or-org>

# Rename — updates URLs; GitHub redirects old URLs for a while
gh repo edit OWNER/REPO --rename-to new-name

# Visibility — private → public exposes history; public → private hides forks
gh repo edit OWNER/REPO --visibility private
```

### Archive / delete

```sh
gh repo archive OWNER/REPO --yes
gh repo unarchive OWNER/REPO

# Delete requires admin + the exact --yes flag
gh repo delete OWNER/REPO --yes
```

Deleting a repo is **irreversible** after ~90 days (GitHub's grace period allows admin restoration until then). Always confirm with the user.

## Clone and sync

```sh
gh repo clone OWNER/REPO [dest] [-- <git flags>]

# Sync a fork's default branch from upstream
gh repo sync OWNER/REPO --source upstream/repo --branch main

# Sync a specific branch
gh repo sync OWNER/REPO --branch develop --force
```

`gh repo clone` sets up the `origin` remote and (for forks) an `upstream` remote pointing at the parent.

## Branches

### List / view

```sh
gh api /repos/{owner}/{repo}/branches --jq '.[] | .name' --paginate
gh api /repos/{owner}/{repo}/branches/main --jq '.commit.sha, .protected'
```

MCP: `list_branches` (repos toolset).

### Create

```sh
# Server-side branch from a SHA / branch
gh api -X POST /repos/{owner}/{repo}/git/refs \
  -f ref='refs/heads/feature/x' -f sha='<base-sha>'
```

MCP: `create_branch` (owner, repo, branch, from_branch).

### Delete (destructive — confirm)

```sh
# Server-side branch delete
gh api -X DELETE /repos/{owner}/{repo}/git/refs/heads/<branch>
```

Or delete on merge: `gh pr merge <n> --delete-branch`, or repo setting "Automatically delete head branches".

### Force-push (destructive — confirm; use `--force-with-lease` locally)

```sh
# Local + safer: refuses if remote has commits you don't have
git push --force-with-lease origin feature/x

# Server-side ref update (avoid unless the local approach isn't available)
gh api -X PATCH /repos/{owner}/{repo}/git/refs/heads/<branch> \
  -f sha=<new-sha> -F force=true
```

Force-push destroys history — verify no other collaborators are working on the branch. Not usable on branches with `require_linear_history` + protection unless the repo permits it.

## Branch protection and rulesets

### Rulesets (preferred, modern)

- Managed at repo settings → Rules → Rulesets, or org → Repository rulesets.
- Support layered enforcement (org-level rulesets stack on top of repo rulesets).
- Query with `gh api /repos/{owner}/{repo}/rulesets` or MCP via `gh` fallback.
- Common rules: `require_pull_request`, `required_status_checks`, `deletion` (prevent), `non_fast_forward` (prevent force-push), `required_signatures`, `pull_request` with required reviewer counts + dismiss-stale.

### Legacy branch protection

```sh
gh api /repos/{owner}/{repo}/branches/main/protection --jq .
```

Prefer rulesets for new configuration. Legacy branch protection is still supported but is being superseded.

## Tags

```sh
gh api /repos/{owner}/{repo}/tags --paginate --jq '.[] | .name'

# Create annotated tag server-side (requires a tag object then a ref)
gh api -X POST /repos/{owner}/{repo}/git/tags \
  -f tag=v1.4.0 -f message="Release v1.4.0" -f object=<sha> -f type=commit
gh api -X POST /repos/{owner}/{repo}/git/refs \
  -f ref='refs/tags/v1.4.0' -f sha=<tag-object-sha>

# Or push locally
git tag -a v1.4.0 -m "Release v1.4.0" && git push origin v1.4.0
```

MCP: `list_tags`, `get_tag`.

Deleting a tag is server-side:

```sh
gh api -X DELETE /repos/{owner}/{repo}/git/refs/tags/<tag>
```

## Releases

See `references/gh-cli.md` § `gh release` for the full CLI surface. Highlights:

```sh
# Cut a release from a tag (creates the tag if it doesn't exist)
gh release create v1.4.0 --generate-notes --target main ./dist/*.tar.gz ./dist/*.zip

# Draft, then publish later
gh release create v1.4.0 --draft --notes-file NOTES.md
gh release edit v1.4.0 --draft=false --latest

# List / view
gh release list --limit 20 --json tagName,isLatest,publishedAt
gh release view v1.4.0

# Assets
gh release upload v1.4.0 ./dist/new-asset.tar.gz --clobber
gh release download v1.4.0 -p '*.tar.gz' -D dist/
```

MCP: `list_releases`, `get_latest_release`, `get_release_by_tag` (reads only). For asset upload/edit, use `gh`.

## File contents

### Read

```sh
# Single file
gh api /repos/{owner}/{repo}/contents/<path>?ref=<branch-or-sha> --jq '.content' | base64 -d

# Directory listing
gh api /repos/{owner}/{repo}/contents/<dir>?ref=<branch> \
  --jq '.[] | {name, type, size}'
```

MCP: `get_file_contents` (owner, repo, path, ref).

### Write a single file

```sh
# Requires SHA of existing file if it exists
gh api -X PUT /repos/{owner}/{repo}/contents/<path> \
  -f message="Add config.json" \
  -f content="$(base64 < config.json)" \
  -f branch=main \
  -f sha="$(gh api /repos/{owner}/{repo}/contents/<path> --jq .sha 2>/dev/null || echo '')"
```

MCP: `create_or_update_file` (owner, repo, path, message, content, branch, sha for updates).

### Write multiple files atomically

MCP: `push_files` (owner, repo, branch, message, files: `[{path, content}, ...]`) — commits all files in a single commit. Preferred for multi-file changes to preserve atomicity.

For gh-only, use local git: `git add ...; git commit -m ...; git push origin <branch>`.

### Delete a file

```sh
gh api -X DELETE /repos/{owner}/{repo}/contents/<path> \
  -f message="Remove obsolete file" \
  -f sha="$(gh api /repos/{owner}/{repo}/contents/<path> --jq .sha)" \
  -f branch=main
```

MCP: `delete_file` (owner, repo, path, message, sha, branch).

### Repository tree (server-side walk)

MCP: `get_repository_tree` (sha or ref; supports `recursive`, `path` filter). Returns a flat list of blobs and trees — useful for LLM reasoning without cloning.

`gh api /repos/{owner}/{repo}/git/trees/{sha}?recursive=1` for the same via CLI.

## Commits

```sh
# List commits on a branch (paginated)
gh api /repos/{owner}/{repo}/commits?sha=main&per_page=100 --paginate \
  --jq '.[] | {sha, msg: .commit.message | split("\n")[0], author: .commit.author.name, date: .commit.author.date}'

# Get a specific commit (files + stats)
gh api /repos/{owner}/{repo}/commits/<sha> --jq '{sha, files: [.files[] | .filename]}'

# Compare two refs
gh api /repos/{owner}/{repo}/compare/<base>...<head> --jq '{ahead: .ahead_by, behind: .behind_by, files: [.files[] | .filename]}'
```

MCP: `list_commits`, `get_commit`, `search_commits`.

## Collaborators and permissions

```sh
gh api /repos/{owner}/{repo}/collaborators --jq '.[] | {login, permissions}'

# Invite (destructive — confirm)
gh api -X PUT /repos/{owner}/{repo}/collaborators/<login> -f permission=push

# Remove
gh api -X DELETE /repos/{owner}/{repo}/collaborators/<login>
```

MCP: `list_repository_collaborators`. Writes go through `gh api`.

For team-based permissions on org repos, use `gh api -X PUT /orgs/{org}/teams/<team-slug>/repos/{owner}/{repo} -f permission=push`.

## CODEOWNERS

Not an API — it's a file at `.github/CODEOWNERS` (or `docs/CODEOWNERS` / `CODEOWNERS`). GitHub uses it to auto-request reviews on PRs that touch matching paths, and rulesets can require approvals from code owners.

Syntax:

```
# Comment
*.js        @acme/frontend
/src/api/   @alice @bob
/infra/     @acme/platform-team
```

Verify with `gh api /repos/{owner}/{repo}/codeowners/errors --jq '.errors'` (no output = valid).

## Search

```sh
# Code search
gh search code "http.Client" --language=go --repo cli/cli --limit 20

# Repo search
gh search repos "topic:mcp topic:llm" --language=typescript --stars '>100' --limit 20

# Commits, issues, prs, users
gh search commits "fix: memory leak" --author @me --sort=committer-date
gh search issues "is:open label:bug repo:acme/api" --sort=created
gh search prs "review-requested:@me is:open" --sort=updated
gh search users "type:user location:'San Francisco' language:rust"
```

MCP: `search_code`, `search_repositories`, `search_commits`, `search_issues`, `search_pull_requests`, `search_users`, `search_orgs`.

## Common failure modes

| Symptom | Cause | Fix |
|---|---|---|
| 422 on file write | Missing / stale `sha` for existing file | Fetch current `sha` first, then re-issue write |
| 409 on branch delete | Branch is default or protected | Change default branch, or disable protection (confirm) |
| Rate-limited on search | GitHub Search API is heavily rate-limited | Cache results (`gh api --cache 1h`), narrow queries |
| Content-length errors on file write | Content must be base64-encoded and can't exceed 100 MB | Use Git LFS or a release asset instead |
| Ruleset blocks a write | Rule targets your branch (e.g. `deletion`, `required_status_checks`) | Comply with the rule; do not bypass |
