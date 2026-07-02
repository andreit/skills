# Issues and pull requests

The two most-used surfaces on GitHub. Both benefit from MCP's polymorphic read tools (`issue_read`, `pull_request_read`) which return a unified object — details plus comments plus reviews plus status — in a single call, sized for LLM reasoning.

## Issues

### Create

```sh
gh issue create \
  --title "Bug: broken thing" \
  --body-file .github/ISSUE_TEMPLATE/bug.md \
  --label bug,triage --assignee @me --milestone Q3 \
  --project "Roadmap"
```

MCP: `issue_write` with `method: create`, `owner`, `repo`, `title`, `body`, `labels: [...]`, `assignees: [...]`, `milestone: <number>`, `issue_type`, `issue_fields`.

Notes:
- `--body-file -` reads from stdin.
- `--assignee @me` resolves to the authenticated user.
- Issue templates live at `.github/ISSUE_TEMPLATE/*.yml` (form) or `.md` (markdown).
- Custom issue fields (org-level) are set via `issue_fields: {field-id: value}` in MCP.

### List / search

```sh
gh issue list --state open --author @me --label bug \
  --search "sort:updated-desc" --limit 50 \
  --json number,title,labels,updatedAt

# Cross-repo search
gh search issues "is:open label:regression org:acme" --sort updated --limit 30
```

MCP: `list_issues` (single repo), `search_issues` (cross-repo with GitHub search query syntax).

### Read

```sh
# Single issue
gh issue view <number> --comments --json number,title,body,state,labels,assignees,comments

# Via MCP: one call returns issue + comments + labels + sub-issues (polymorphic)
# Tool: issue_read
#   method: get | get_comments | get_sub_issues | get_parent | get_labels
```

### Modify

```sh
gh issue edit <number> \
  --title "..." --body-file - \
  --add-label needs-triage --remove-label bug \
  --add-assignee alice --remove-assignee bob \
  --milestone Q3 \
  --add-project "Roadmap" --remove-project "Old Project"

gh issue comment <number> --body "..." | --body-file - | --editor

# State transitions
gh issue close <number> --comment "fixed in v1.4.0" --reason completed
gh issue close <number> --reason "not planned"
gh issue reopen <number>

# Lock / pin / transfer (destructive — confirm before transfer)
gh issue lock <number> --reason resolved
gh issue unlock <number>
gh issue pin <number>
gh issue unpin <number>
gh issue transfer <number> owner/target-repo
```

MCP: `issue_write` with `method: update`.

### Sub-issues (hierarchies)

MCP: `sub_issue_write` (add / remove parent-child link). Sub-issues appear in the parent's timeline and allow multi-level breakdowns.

```
# Via MCP
sub_issue_write(action="add", parent_issue={owner,repo,number}, sub_issue={owner,repo,number})
```

### Labels

```sh
gh label list [--json name,color,description]
gh label create <name> --color <hex> --description "..."
gh label edit <name> --name <new-name> --color <hex>
gh label delete <name> --yes
gh label clone <source-repo>            # copy labels from another repo
```

MCP: `list_label`, `get_label`, `label_write` (create/update/delete).

### Linked branches

```sh
# Create a branch linked to an issue (starts the PR flow)
gh issue develop <number> --base main --branch-repo owner/repo --checkout

# List branches linked to an issue
gh issue develop <number> --list
```

Linked branches auto-close the issue on PR merge if the PR body includes `Closes #NNN` / `Fixes #NNN` / `Resolves #NNN` (where `NNN` is the issue number).

## Pull requests

### Create

```sh
# --fill infers title/body from the branch's commit(s)
gh pr create --fill --draft \
  --base main --head <fork-owner>:<branch> \
  --reviewer alice,bob --team acme/backend \
  --label needs-review --milestone Q3 --project "Roadmap"

# --fill-first uses only the first commit's message
gh pr create --fill-first --draft

# Interactive title/body
gh pr create --web
```

MCP: `create_pull_request` (owner, repo, title, body, head, base, draft, maintainer_can_modify).

**Draft first** is the safe default; convert with `gh pr ready <n>` when done. If required reviewers are configured, the PR will auto-request them; do not manually request the same reviewers.

### List / search

```sh
# Open PRs assigned to me
gh pr list --assignee @me --state open --json number,title,url,statusCheckRollup

# PRs I need to review
gh pr list --search "review-requested:@me is:open" --json number,title,url,updatedAt

# Cross-repo
gh search prs "org:acme is:open review-requested:@me" --limit 20
gh pr status                              # cross-repo dashboard
```

MCP: `list_pull_requests`, `search_pull_requests`.

### Read (unified with `pull_request_read`)

MCP `pull_request_read` methods:
- `get` — PR metadata (title, body, state, labels, assignees, requested reviewers, milestone, links).
- `get_diff` — unified diff.
- `get_files` — file list with additions/deletions.
- `get_comments` — issue-level comments.
- `get_reviews` — review summaries (approve / request_changes / comment).
- `get_review_comments` — inline review comments (per-file, per-line).
- `get_status` — combined status (checks, statuses, mergeability).
- `list_commits` — commit list.

Prefer chaining multiple methods on the same PR (`get` → `get_diff` → `get_status`) over parsing browser URLs.

CLI equivalents:

```sh
gh pr view [<n>|<branch>|<url>] --comments --json number,title,body,state,labels,statusCheckRollup
gh pr diff [<n>] [--color always] [--patch] [--name-only]
gh pr checks [<n>] --watch --fail-fast --required
```

### Checkout (git-local bridge)

```sh
gh pr checkout <number>
# → fetches the PR branch (even from a fork) and switches your working tree
```

This is the primary bridge from GitHub-server to your local git. Use it when the user says "let me look at this PR locally" or when you need to run tests against the branch.

### Review

```sh
# Approve
gh pr review [<n>] --approve --body "LGTM"

# Request changes
gh pr review [<n>] --request-changes --body-file review.md

# Comment (no verdict)
gh pr review [<n>] --comment --body "..."
```

MCP: `pull_request_review_write` — create/submit/delete reviews with `event: APPROVE | REQUEST_CHANGES | COMMENT`; supports `comments: [{path, position, body}, ...]` for inline comments in the same submission.

For a two-phase review (pending + submit later):
- MCP: `pull_request_review_write` with `event: PENDING` for the first call; add comments via `add_comment_to_pending_review`; submit later with a new call using `event: APPROVE|...`.
- `add_reply_to_pull_request_comment` — reply to an inline comment in a review thread.

### Merge

```sh
gh pr merge [<n>] --squash --delete-branch \
  [--body "release notes"] [--match-head-commit <sha>] \
  [--admin]

# Queue for auto-merge on required checks passing
gh pr merge <n> --squash --auto --delete-branch
```

MCP: `merge_pull_request` (owner, repo, pullNumber, merge_method: `merge | squash | rebase`, commit_title, commit_message, sha).

**Strategy choice**:
- `--squash` — combines all commits into one on the base; good for feature branches with WIP commits.
- `--merge` — preserves history, adds a merge commit; good for release branches or when history matters.
- `--rebase` — replays commits onto the base with no merge commit; good for linear-history repos.

Refuse to merge without explicit user confirmation. `--admin` bypasses required checks and reviews — do not use without explicit user request.

### Update branch (resolve out-of-date PR)

```sh
gh pr update-branch [<n>]                  # merge base into PR branch server-side
gh pr update-branch [<n>] --rebase         # rebase PR branch onto base
```

MCP: `update_pull_request_branch`.

### Convert draft ↔ ready

```sh
gh pr ready [<n>]                          # draft → ready
gh pr ready [<n>] --undo                   # ready → draft
```

### Close without merging / reopen / revert

```sh
gh pr close [<n>]                          # without merging
gh pr reopen [<n>]
gh pr revert <n>                           # opens a revert PR (destructive — confirm)
```

MCP: `update_pull_request` with `state: closed`; there is no dedicated MCP revert tool — use `gh` for this.

## Merge queue

Enable at repo settings → Pull Requests → "Allow merge queue". Once enabled:

- `gh pr merge <n> --squash --auto` queues the PR; GitHub tests it in queue order.
- To remove from queue: `gh api -X DELETE /repos/{owner}/{repo}/pulls/{n}/merge_queue`.

## PR templates

- Repo template: `.github/PULL_REQUEST_TEMPLATE.md` (or `docs/PULL_REQUEST_TEMPLATE.md`).
- Multiple templates: `.github/PULL_REQUEST_TEMPLATE/<name>.md` → append `?template=<name>.md` to the compare URL.

## Review comments (inline, per-line)

CLI: `gh pr comment <n>` is issue-level. For per-line inline comments in a review, use MCP `pull_request_review_write` with the `comments` array, or gh api:

```sh
gh api -X POST /repos/{owner}/{repo}/pulls/<n>/reviews \
  -f event=COMMENT -f body="Overall notes" \
  -F 'comments[][path]=src/index.js' \
  -F 'comments[][position]=42' \
  -F 'comments[][body]=Consider using ...'
```

## Common failure modes

| Symptom | Cause | Fix |
|---|---|---|
| `gh pr create` fails with "no commits between" | Nothing pushed to `--head` branch | `git push -u origin <branch>` first |
| Merge blocked: "waiting for status checks" | Required check not yet run/passed | `gh pr checks --watch` and wait; do not `--admin` bypass |
| Merge blocked: "review required" | Rulesets or branch protection require approvals | Request review; do not force-merge |
| PR shows conflicts | Branch out of date with base | `gh pr update-branch <n>` or rebase locally |
| Can't push after PR is queued | Repo policy locks branches in merge queue | Wait for queue result, then push |
| `--fill` used wrong commit message | Multi-commit branch with unhelpful first commit | Use `--fill-verbose` (compact commit messages) or write body explicitly |
| Reviewer request fails | Cannot request review from PR author or someone without repo access | Use a different reviewer, or grant access |
