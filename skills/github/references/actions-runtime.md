# GitHub Actions — runtime

Operating existing workflows: listing, triggering, watching, downloading artifacts, and debugging failed runs. For workflow authoring (writing YAML), see `actions-authoring.md`.

## Concept map

- **Workflow**: a YAML file under `.github/workflows/*.yml`. Identified by its filename (`ci.yml`) or numeric ID.
- **Run**: one execution of a workflow. Identified by run ID (numeric) or `<workflow-name>#<run-number>`.
- **Job**: a phase within a run. Runs in parallel with other jobs unless `needs:` is set. Runs on one runner.
- **Step**: a unit within a job — a shell command or a marketplace action (`uses:`).
- **Artifact**: files uploaded from a job (`actions/upload-artifact`) for download later.
- **Cache**: keyed blob restored/saved by `actions/cache` — separate from artifacts.
- **Environment**: named target (`production`, `staging`) with its own secrets, variables, protection rules, and reviewers.

## Listing

### Workflows

```sh
gh workflow list [--all] [--limit 50] \
  --json id,name,state,path
```

MCP: `actions_list` with `method: list_workflows`.

### Runs

```sh
# All runs for a workflow
gh run list --workflow ci.yml --limit 20 \
  --json databaseId,name,status,conclusion,createdAt,url

# Filter by status / branch / event / user / date
gh run list --workflow ci.yml \
  --status failure --branch main --event push --user @me \
  --created "2026-07-01..2026-07-31" \
  --limit 50 --json databaseId,name,conclusion,createdAt

# Every run in the repo
gh run list --limit 30
```

MCP: `actions_list` with `method: list_workflow_runs`, plus `workflow_runs_filter: { status, branch, event, actor, created }`.

### Jobs of a run

```sh
gh run view <run-id> --json jobs --jq '.jobs[] | {name, status, conclusion, databaseId}'
```

MCP: `actions_list` with `method: list_workflow_jobs`, `resource_id: <run-id>`.

### Artifacts of a run

```sh
gh api /repos/{owner}/{repo}/actions/runs/<run-id>/artifacts --jq '.artifacts[] | {id, name, size_in_bytes}'
```

MCP: `actions_list` with `method: list_workflow_run_artifacts`.

## Triggering

### `workflow_dispatch` — manual trigger with inputs

Only works for workflows that declare a `workflow_dispatch` trigger. If the workflow doesn't have it, add it in a separate PR first.

```sh
# Simple
gh workflow run ci.yml --ref main

# With inputs
gh workflow run release.yml --ref main \
  -f environment=production \
  -f version=1.2.3 \
  -f dry_run=false

# From a JSON file
gh workflow run release.yml --ref main --json < inputs.json
```

MCP: `actions_run_trigger` with `method: run_workflow`, `workflow_id`, `ref`, `inputs`.

**Getting the new run's ID** (dispatch doesn't return it directly):

```sh
gh workflow run ci.yml --ref main
sleep 2
RUN_ID=$(gh run list --workflow ci.yml --limit 1 --json databaseId --jq '.[0].databaseId')
gh run watch "$RUN_ID" --exit-status
```

### `repository_dispatch` — external trigger with custom event type

```sh
gh api -X POST /repos/{owner}/{repo}/dispatches \
  -f event_type=deploy \
  -F 'client_payload[env]=staging' \
  -F 'client_payload[version]=1.2.3'
```

Workflows respond via `on: repository_dispatch: { types: [deploy] }`.

### Re-run

```sh
gh run rerun <run-id>                # everything
gh run rerun <run-id> --failed       # only failed jobs
gh run rerun <run-id> --job <job-id> # single job
gh run rerun <run-id> --debug        # with runner + step debug logging enabled
```

MCP: `actions_run_trigger` with `method: rerun_workflow_run` | `rerun_failed_jobs` | `cancel_workflow_run`.

**Prefer root-cause fixes over blind re-runs.** Re-run only when you have evidence the failure was transient (flaky test, network blip, GitHub-side incident). Otherwise fix the code and push a new commit.

## Watching a run

```sh
# Live-tail with exit code
gh run watch <run-id> --exit-status --interval 5 --compact

# When you don't know the run ID yet (block until a new one appears)
RUN_ID=$(gh run list --workflow ci.yml --limit 1 --json databaseId --jq '.[0].databaseId')
gh run watch "$RUN_ID" --exit-status
```

`--exit-status` returns non-zero on failure, usable in scripts.

## Debugging a failed run

The workflow:

1. Identify the failed run: `gh run list --status failure --limit 5`.
2. See which jobs failed: `gh run view <run-id> --json jobs --jq '.jobs[] | select(.conclusion=="failure") | {name, databaseId}'`.
3. Get failure logs for those jobs:

```sh
# Print all failed jobs' logs (interactive)
gh run view <run-id> --log-failed

# Or via MCP for cleaner LLM parsing
# get_job_logs(owner, repo, run_id=<id>, failed_only=true, return_content=true, tail_lines=200)
```

4. Root-cause the failure. Common patterns:
   - Missing secret (`env: FOO: ${{ secrets.FOO }}` with `FOO` unset) → add via `gh secret set`.
   - Wrong `permissions:` block → `GITHUB_TOKEN` lacks the scope; grant the specific permission in the workflow.
   - Path/glob mismatch on `paths:` filter → the workflow didn't trigger.
   - Cache miss on a hash-keyed step → check the `key:` expression against the files it hashes.
   - Rate limit against a third-party API → back off, retry with exponential delay.
5. Fix, push, watch again. Don't cargo-cult "just re-run" without evidence.

## Job logs (raw)

```sh
# Full run log
gh run view <run-id> --log

# Specific job
gh run view <run-id> -j <job-id> --log

# Just failed steps
gh run view <run-id> --log-failed

# Download raw logs for offline analysis
gh api /repos/{owner}/{repo}/actions/runs/<run-id>/logs > run.zip
unzip run.zip -d run-logs/
```

MCP `get_job_logs` supports:
- `job_id: <id>` — single job.
- `run_id: <id>` + `failed_only: true` — all failed jobs in the run.
- `return_content: true` — inline the log text; without it, returns a URL.
- `tail_lines: <n>` — last N lines only (essential for long logs; default returns everything).

## Artifacts

```sh
# List
gh run download <run-id> --dry-run

# Download all
gh run download <run-id> -D artifacts/

# Specific artifact
gh run download <run-id> -n build-output -D dist/

# Filter files inside artifacts
gh run download <run-id> --pattern '*.log' -D logs/
```

MCP: `actions_get` with `method: download_workflow_run_artifact`, `resource_id: <artifact-id>` — returns a signed download URL, not the bytes.

Artifacts expire per repo setting (default 90 days).

## Cancel / delete

```sh
gh run cancel <run-id>
gh run delete <run-id>      # deletes the run and its logs (destructive — confirm)
```

MCP: `actions_run_trigger` with `method: cancel_workflow_run` | `delete_workflow_run_logs`.

## Enable / disable workflows

```sh
gh workflow disable <id-or-filename>   # workflow won't trigger; existing runs unaffected
gh workflow enable <id-or-filename>
```

MCP: no dedicated tool; use `gh api -X PUT /repos/{owner}/{repo}/actions/workflows/<id>/enable`.

## Workflow run URL patterns

- Run: `https://github.com/{owner}/{repo}/actions/runs/{run_id}`
- Job: `https://github.com/{owner}/{repo}/actions/runs/{run_id}/job/{job_id}`
- Attempt: append `/attempts/{n}` (for re-runs).

Report these in every debugging playbook — they're clickable for the user.

## Runner types

- **GitHub-hosted** (`runs-on: ubuntu-latest`, `windows-latest`, `macos-latest`, or a specific version like `ubuntu-24.04`) — ephemeral VM per job, ~2 vCPU / 7 GB RAM (public repos) or size-configurable via billing.
- **Larger runners** (`runs-on: ubuntu-latest-8-cores`, etc.) — paid, configured at org.
- **Self-hosted** (`runs-on: [self-hosted, linux, x64, my-label]`) — org- or repo-configured runners; more control but you manage them. Never expose self-hosted runners to public-fork PRs without safeguards.

## Concurrency and rate

- Job concurrency: `concurrency:` at workflow or job level, with `cancel-in-progress: true` to kill superseded runs.
- Repository run concurrency: managed by GitHub across your plan.
- `gh api` calls from within Actions are authenticated by `GITHUB_TOKEN` — high but not unlimited rate.

## Debug logging (deep dive)

Set repo variables to enable extra logging on the next run:

```sh
gh variable set ACTIONS_STEP_DEBUG --body true
gh variable set ACTIONS_RUNNER_DEBUG --body true
```

Or one-off: `gh run rerun <id> --debug`. Delete the variables afterwards to avoid noisy logs.

## Common failure modes

| Symptom | Cause | Fix |
|---|---|---|
| `gh workflow run` returns 422 | Workflow doesn't declare `workflow_dispatch` | Add `on: workflow_dispatch:` in a separate PR |
| Inputs not applied | Wrong flag: use `-f key=value` (repeat for each), not `--input` | Use repeated `-f`, or `--json` from a file |
| Watch never exits | Wrong run ID (belongs to another workflow) | Use `--workflow <file>` when listing to filter |
| Logs truncated / gigantic | Job log > MCP context | Use `tail_lines`, `failed_only`, or download the zip and grep locally |
| `GITHUB_TOKEN` gets 403 on an API call | Workflow's `permissions:` too narrow | Add the specific permission (e.g. `contents: write`, `issues: write`) |
| Artifact 410 Gone | Expired past retention window | Rerun the workflow; adjust retention (`retention-days:`) if you need longer |
| Cache hits on the wrong branch | Cache scope: keys are shared across branches; `restore-keys:` may match unexpectedly | Include branch or ref in the `key:` |
| Merge queue never processes | Required checks include a check no run has produced yet | Verify required check names match a job's `name:` exactly |
