# Destructive operations — allowlist

Every operation in this file requires **explicit user confirmation** before invocation. State the intent, name the target, and (when available) surface a `--dry-run` or preview before running the mutation. When an operation is not undoable, say so.

Grouped by surface. "How to undo" is best-effort; some ops are irreversible.

## Repositories

| Operation | MCP tool / gh command | Undo? |
|---|---|---|
| Delete a repo | `gh repo delete <owner/repo> --yes` | GitHub admins can restore within ~90 days; effectively **not undoable** for non-admins |
| Transfer to another owner | `gh api -X POST /repos/{owner}/{repo}/transfer -f new_owner=<x>` | Only by asking the new owner to transfer back |
| Rename | `gh repo edit <owner/repo> --rename-to <new>` | Yes — rename back. GitHub redirects old URLs for a period |
| Change visibility (private → public) | `gh repo edit <owner/repo> --visibility public` | Yes — flip back, but history is now indexed by third parties |
| Change visibility (public → private) | `gh repo edit <owner/repo> --visibility private` | Yes — but hides forks and disables Pages |
| Archive | `gh repo archive <owner/repo> --yes` | Yes — `gh repo unarchive` |
| Change default branch | `gh repo edit <owner/repo> --default-branch <name>` | Yes — flip back; may break clones expecting the old default |
| Delete a branch (server-side) | `gh api -X DELETE /repos/{owner}/{repo}/git/refs/heads/<branch>` | Recreate from a known SHA (`git reflog` on any clone) |
| Delete a tag (server-side) | `gh api -X DELETE /repos/{owner}/{repo}/git/refs/tags/<tag>` | Push the tag back |
| Force-push to a branch | `git push --force-with-lease origin <branch>` or `gh api -X PATCH /repos/{owner}/{repo}/git/refs/heads/<branch> -f sha=<sha> -F force=true` | Yes if a collaborator has the old SHA in their reflog; **not undoable** if not |
| Edit rulesets / branch protection | Repo settings → Rules; `gh api -X PUT /repos/{owner}/{repo}/rulesets/<id>` | Yes — replace with previous config |
| Delete a webhook | `gh api -X DELETE /repos/{owner}/{repo}/hooks/<id>` | Recreate manually |
| Delete a deploy key | `gh api -X DELETE /repos/{owner}/{repo}/keys/<id>` | Recreate manually |

## Issues

| Operation | MCP tool / gh command | Undo? |
|---|---|---|
| Delete a comment | `gh api -X DELETE /repos/{owner}/{repo}/issues/comments/<id>` | **Not undoable** |
| Transfer to another repo | `gh issue transfer <n> owner/target-repo` | Ask the target-repo maintainer to transfer back |
| Close as "not planned" | `gh issue close <n> --reason "not planned"` | `gh issue reopen <n>` |
| Delete an issue | `gh api -X DELETE /repos/{owner}/{repo}/issues/<n>` (repo admin only) | **Not undoable** |
| Lock conversation | `gh issue lock <n> --reason resolved` | `gh issue unlock <n>` |
| Pin | `gh issue pin <n>` (max 3 per repo) | `gh issue unpin <n>` |
| Remove parent/child link | MCP `sub_issue_write` with `action: remove` | Re-add the link |

## Pull requests

| Operation | MCP tool / gh command | Undo? |
|---|---|---|
| Merge (squash / merge / rebase) | `gh pr merge <n> --squash --delete-branch`; MCP `merge_pull_request` | Revert commit(s) on base branch (`gh pr revert <n>` opens a revert PR). Squash-merges collapse history — reverting is one commit but the individual commits are gone |
| Merge with `--admin` bypass | `gh pr merge <n> --squash --admin` | Same as above; bypass audit-logged |
| Auto-merge queue | `gh pr merge <n> --squash --auto` | `gh pr merge <n> --disable-auto` before merge; after merge, revert |
| Close without merging | `gh pr close <n>` | `gh pr reopen <n>` (unless branch deleted) |
| Delete a review | MCP `pull_request_review_write` with `method: delete_pending` (pending only) | Cannot delete a submitted review; can dismiss it: `gh api -X PUT /repos/{owner}/{repo}/pulls/<n>/reviews/<id>/dismissals` |
| Dismiss a review | `gh api -X PUT /repos/{owner}/{repo}/pulls/<n>/reviews/<id>/dismissals -f message="..." -f event=DISMISS` | Reviewer must re-review |
| Delete a review comment (inline) | `gh api -X DELETE /repos/{owner}/{repo}/pulls/comments/<id>` | **Not undoable** |
| Revert a merged PR | `gh pr revert <n>` (opens a revert PR) | Merge another PR that undoes the revert |
| Update PR branch (server-side merge/rebase into PR) | `gh pr update-branch <n>` (`--rebase` optional) | Force-push the previous branch state (destructive) |
| Delete branch on merge | `gh pr merge <n> --delete-branch` | Recreate branch server-side from a SHA |

## Actions

| Operation | MCP tool / gh command | Undo? |
|---|---|---|
| Cancel a run | `gh run cancel <run-id>`; MCP `actions_run_trigger` `cancel_workflow_run` | Rerun with `gh run rerun` |
| Delete a run | `gh run delete <run-id>` | **Not undoable**: logs and artifacts are gone |
| Delete run logs | `gh api -X DELETE /repos/{owner}/{repo}/actions/runs/<id>/logs`; MCP `actions_run_trigger` `delete_workflow_run_logs` | **Not undoable** |
| Delete artifacts | `gh api -X DELETE /repos/{owner}/{repo}/actions/artifacts/<id>` | **Not undoable** |
| Delete all Actions caches | `gh cache delete --all` | Caches regenerate on next run |
| Disable a workflow | `gh workflow disable <id>` | `gh workflow enable <id>` |
| Re-run with `--admin` scope on a required check bypass | Not possible; requires repo admin merging past required checks | N/A |
| Enable / disable Actions on the repo | `gh api -X PUT /repos/{owner}/{repo}/actions/permissions -F enabled=false` | Toggle back |
| Register / delete self-hosted runner | `gh api -X DELETE /repos/{owner}/{repo}/actions/runners/<id>` | Re-register the runner |
| Set repo secret | `gh secret set <name> < value.txt` | Delete or re-set with old value (which you must have) |
| Delete repo/env/org secret | `gh secret delete <name> [--env <e>] [--org <o>]` | **Not undoable**: workflows relying on it will fail until re-set |
| Set/Delete Actions variable | `gh variable set / delete` | Re-set |

## Releases

| Operation | MCP tool / gh command | Undo? |
|---|---|---|
| Create a release | `gh release create <tag> ...` | `gh release delete <tag>` |
| Edit a published release | `gh release edit <tag> --notes-file ...` | Edit again with previous notes (kept in git if versioned) |
| Delete a release | `gh release delete <tag> --yes --cleanup-tag` | **Not undoable**; if `--cleanup-tag` also removed the tag, push the tag back |
| Delete a single asset | `gh release delete-asset <tag> <asset>` | Re-upload the asset |
| Republish (unmark draft) | `gh release edit <tag> --draft=false --latest` | Re-mark as draft |
| Mark as `--latest` | `gh release edit <tag> --latest` | `--latest=false` (marks another release as latest per default logic) |

## Security

| Operation | MCP tool / gh command | Undo? |
|---|---|---|
| Dismiss a Dependabot alert | `gh api -X PATCH /repos/{owner}/{repo}/dependabot/alerts/<n> -f state=dismissed -f dismissed_reason=<r> -f dismissed_comment="..."` | Reopen: `-f state=open` |
| Dismiss a code scanning alert | `gh api -X PATCH /repos/{owner}/{repo}/code-scanning/alerts/<n> -f state=dismissed -f dismissed_reason=<r>` | Reopen: `-f state=open` |
| Resolve a secret scanning alert | `gh api -X PATCH /repos/{owner}/{repo}/secret-scanning/alerts/<n> -f state=resolved -f resolution=<r>` | Reopen: `-f state=open` — but **rotate the secret first**, regardless |
| Publish a repo security advisory | `gh api -X PATCH /repos/{owner}/{repo}/security-advisories/<ghsa-id> -f state=published` (after draft complete) | **Not undoable**: advisory is public and propagated to advisory databases (`npm audit`, dependabot) |
| Delete a draft advisory | `gh api -X DELETE /repos/{owner}/{repo}/security-advisories/<ghsa-id>` | **Not undoable** |
| Enable / disable push protection | `gh api -X PUT /repos/{owner}/{repo}/private-vulnerability-reporting` etc. | Toggle back |
| Enable / disable CodeQL default setup | Repo settings → Code security | Toggle back |

## Organization + collaborators

| Operation | MCP tool / gh command | Undo? |
|---|---|---|
| Add repo collaborator | `gh api -X PUT /repos/{owner}/{repo}/collaborators/<login> -f permission=push` | Remove: `-X DELETE .../<login>` |
| Remove repo collaborator | `gh api -X DELETE /repos/{owner}/{repo}/collaborators/<login>` | Re-add — but they've lost any in-flight PR/issue notifications |
| Change team repo permission | `gh api -X PUT /orgs/{org}/teams/<team>/repos/{owner}/{repo} -f permission=<pull|push|admin>` | Set back |
| Remove team from repo | `gh api -X DELETE /orgs/{org}/teams/<team>/repos/{owner}/{repo}` | Re-add |
| Remove a member from an org | `gh api -X DELETE /orgs/{org}/members/<login>` | Re-invite |
| Transfer ownership of an org | UI-only | Ask the new owner to transfer back |

## Projects (v2)

| Operation | MCP tool / gh command | Undo? |
|---|---|---|
| Delete a project | `gh project delete <n>` | **Not undoable** |
| Close a project | `gh project close <n>` | `gh project reopen <n>` |
| Delete a project item | MCP `projects_write` (delete-item) or `gh project item-delete` | Re-add the item |
| Delete a project field | `gh project field-delete` | **Not undoable** (data on that field is lost) |
| Archive project items | `gh project item-archive` | `gh project item-unarchive` (varies by client) |

## Discussions

| Operation | MCP tool / gh command | Undo? |
|---|---|---|
| Delete a discussion | GraphQL `deleteDiscussion` mutation via `gh api graphql` | **Not undoable** |
| Delete a comment | MCP `discussion_comment_write` `delete` | **Not undoable** |
| Mark answer | MCP `discussion_comment_write` `mark_answer` | `unmark_answer` |

## Confirmation script — what to say to the user

Before invoking anything in this file, produce a message shaped like:

> I'm about to run a **destructive** operation:
>
> - **Action**: delete branch `feature/x`
> - **Target**: `acme/api`
> - **Effect**: server-side branch is removed; anyone with local copies still has the SHA in their reflog until git GC runs
> - **How to undo**: recreate the branch server-side from SHA `abc1234` (which I've noted)
>
> Confirm to proceed?

Only run once you have an unambiguous confirmation from the user. If the user says "actually, don't" or asks for a preview instead, do not run and offer alternatives (a dry-run, a listing of what would be affected, or a smaller-scope operation).

## Preview / dry-run patterns

- `gh pr merge <n> --squash --dry-run` — validates but does not merge (recent gh versions).
- `gh api /repos/... --method GET` — read the current state before writing.
- `gh cache list --key <prefix>` — enumerate before `gh cache delete`.
- `gh release view <tag>` before `gh release delete`.
- MCP polymorphic reads (`issue_read`, `pull_request_read`) before their write counterparts.

## What is safe

Reads with `--read-only` MCP mode, `gh api` GET calls, list / view / search commands, gist reads, and CodeQL alert reads are all safe. When in doubt, prefer `--read-only` posture until the user explicitly asks for a write.
