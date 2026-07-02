# GitHub Actions — authoring

Writing workflow YAML. For running/watching/debugging existing workflows, see `actions-runtime.md`.

## Anatomy

Workflows live under `.github/workflows/*.yml`. Filename determines the workflow identity across `gh workflow run <file>` / `gh run list --workflow <file>`.

```yaml
name: CI                          # optional; falls back to filename
run-name: CI on ${{ github.ref_name }}  # optional per-run label

on:                               # what triggers this workflow
  push:
    branches: [main]
    paths: ['src/**', 'package.json']
  pull_request:
    branches: [main]
  workflow_dispatch:
    inputs:
      environment:
        type: choice
        options: [staging, production]
        default: staging
      version:
        type: string
        required: true

permissions:                      # least-privilege GITHUB_TOKEN scopes
  contents: read
  pull-requests: write

concurrency:                      # cancel superseded runs on the same ref
  group: ci-${{ github.ref }}
  cancel-in-progress: true

env:                              # workflow-level env
  NODE_ENV: test

jobs:
  test:
    runs-on: ubuntu-latest        # or [self-hosted, linux, x64, my-label]
    timeout-minutes: 15
    strategy:
      fail-fast: false
      matrix:
        node: [20, 22]
        os: [ubuntu-latest, macos-latest]
    steps:
      - uses: actions/checkout@v4    # pin actions
      - uses: actions/setup-node@v4
        with:
          node-version: ${{ matrix.node }}
          cache: npm
      - run: npm ci
      - run: npm test
```

## Triggers (events)

Most-used:

| Event | Notes |
|---|---|
| `push` | Filters: `branches`, `branches-ignore`, `tags`, `tags-ignore`, `paths`, `paths-ignore`. |
| `pull_request` | Filters as above + `types` (`opened`, `synchronize`, `ready_for_review`, `closed`, …). **Forks get read-only `GITHUB_TOKEN` and no access to secrets.** Use `pull_request_target` cautiously if you need writes on fork PRs. |
| `pull_request_target` | Runs in the *base* repo's context with write token + secrets. **Dangerous** if you check out the PR head SHA and run its code. |
| `workflow_dispatch` | Manual run via UI / `gh workflow run`. Supports typed `inputs`. |
| `schedule` | Cron. `- cron: '0 9 * * *'`. GitHub cron uses UTC and may drift under load. |
| `workflow_call` | Reusable workflow (called by another workflow via `uses: ./.github/workflows/reusable.yml`). Supports `inputs`, `outputs`, `secrets` (including `secrets: inherit`). |
| `workflow_run` | Chain after another workflow completes (`types: [completed]`). Runs with the base repo's context. |
| `release` | `types: [published, edited, released, prereleased]`. |
| `repository_dispatch` | External trigger via `POST /repos/{owner}/{repo}/dispatches`. |
| `issues`, `issue_comment`, `discussion`, `discussion_comment` | Automation on issues/discussions. |
| `deployment`, `deployment_status` | For deployment orchestration. |

Path filters use glob patterns matching changed files in the push/PR. Combine with `paths-ignore` for exclusion.

## `permissions:` block (GITHUB_TOKEN scopes)

Default is either "restricted" or "permissive" depending on repo/org settings. **Always set an explicit `permissions:` block** — least privilege prevents supply-chain damage from a compromised action.

```yaml
permissions:
  contents: read           # checkout, read files
  # add ONLY what you need:
  # contents: write        # push commits, tags, releases
  # pull-requests: write   # create/comment on PRs
  # issues: write          # create/comment on issues
  # actions: read          # read workflow runs
  # actions: write         # trigger workflows, cancel runs
  # checks: write          # create check runs (custom CI status)
  # deployments: write     # create deployments
  # discussions: write
  # id-token: write        # OIDC token for cloud auth (AWS, GCP, Azure)
  # packages: read / write # GHCR, npm/nuget/rubygems on GitHub Packages
  # pages: write           # deploy GitHub Pages
  # security-events: write # upload SARIF for code scanning
  # statuses: write        # commit status API
```

Set `permissions: {}` (empty) to grant nothing.

## Secrets and variables

### Scopes

- **Repo secrets/variables**: available to all repo workflows unless the environment overrides.
- **Environment secrets/variables**: available only when the job specifies `environment: <name>`. Environments can require reviewers, wait timers, and branch policies.
- **Org secrets/variables**: shared across selected repos or all repos in the org.
- **Codespaces / Dependabot** are separate namespaces from Actions.

### Referencing

```yaml
env:
  DATABASE_URL: ${{ secrets.DATABASE_URL }}    # secret (masked in logs)
  DEPLOY_ENV: ${{ vars.DEPLOY_ENV }}           # variable (visible in logs)
  # In steps
steps:
  - run: echo "Deploying $DEPLOY_ENV"
    env:
      DATABASE_URL: ${{ secrets.DATABASE_URL }}
```

### Setting secrets (from the CLI)

```sh
gh secret set MY_SECRET < secret.txt                                    # repo
gh secret set MY_SECRET --env production < secret.txt                   # environment
gh secret set MY_SECRET --org acme --visibility selected --repos r1,r2  # org (subset)
```

Secrets are masked in logs (`***`). Do not print them, do not concatenate with delimiters that could bypass masking (multi-line secrets are trickier — GitHub masks each line separately).

### OIDC for cloud auth (recommended over long-lived cloud secrets)

```yaml
permissions:
  id-token: write
  contents: read

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/gh-deploy
          aws-region: us-east-1
```

Configure the cloud IAM to trust `token.actions.githubusercontent.com` with a `sub` claim matching your repo + branch/environment.

## Environments (deployment gates)

Set at repo settings → Environments. Each environment can:

- Require reviewers (jobs pause until approval).
- Restrict which branches can deploy (`main` only, tags only).
- Add a wait timer (delay before running).
- Hold environment-scoped secrets.

Reference from a job:

```yaml
jobs:
  deploy:
    environment:
      name: production
      url: https://app.example.com
    steps: ...
```

## Matrix jobs

```yaml
jobs:
  test:
    strategy:
      fail-fast: false            # don't cancel other matrix legs on failure
      max-parallel: 4
      matrix:
        node: [20, 22]
        os: [ubuntu-latest, macos-latest]
        include:                  # extra combos
          - node: 18
            os: ubuntu-latest
        exclude:                  # remove specific combos
          - node: 20
            os: macos-latest
    runs-on: ${{ matrix.os }}
    steps:
      - run: node -v
        env:
          NODE_VER: ${{ matrix.node }}
```

## Job dependencies (`needs:`) and outputs

```yaml
jobs:
  build:
    runs-on: ubuntu-latest
    outputs:
      version: ${{ steps.meta.outputs.version }}
    steps:
      - id: meta
        run: echo "version=$(cat VERSION)" >> $GITHUB_OUTPUT

  publish:
    needs: build
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    steps:
      - run: echo "Publishing ${{ needs.build.outputs.version }}"
```

## `if:` conditionals

```yaml
if: github.event_name == 'pull_request' && github.event.pull_request.draft == false
if: startsWith(github.ref, 'refs/tags/v')
if: contains(github.event.pull_request.labels.*.name, 'deploy')
if: always()                # run even if a needed job failed
if: failure()               # run only when a previous step in the same job failed
if: cancelled()
```

## Marketplace actions — pinning

**Always pin third-party actions to a full commit SHA**, not a tag:

```yaml
# BAD — tag can be moved to point at compromised code
- uses: some-org/some-action@v1

# GOOD — immutable
- uses: some-org/some-action@6a747e79c98cb2ce7f3cbf3ea24bafc55e3b1e58  # v1.4.2
```

Renovate/Dependabot can auto-update pinned SHAs while keeping the tag comment as a version hint. First-party (`actions/*`, `github/*`) can be pinned to a major (`@v4`) safely — GitHub controls the tag.

## Reusable workflows

Callable workflow file:

```yaml
# .github/workflows/reusable-tests.yml
on:
  workflow_call:
    inputs:
      node-version:
        type: string
        required: true
    secrets:
      NPM_TOKEN:
        required: false

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: ${{ inputs.node-version }}
      - run: npm ci && npm test
        env:
          NPM_TOKEN: ${{ secrets.NPM_TOKEN }}
```

Caller:

```yaml
jobs:
  ci:
    uses: ./.github/workflows/reusable-tests.yml
    with:
      node-version: '22'
    secrets: inherit               # or explicit: NPM_TOKEN: ${{ secrets.NPM_TOKEN }}
```

Reusable workflows can also live in other repos (`uses: acme/shared/.github/workflows/tests.yml@v1`) if the calling repo has access.

## Composite actions

Bundle several steps as a reusable step, live in a `action.yml` at the root of a repo or in `.github/actions/<name>/action.yml`.

```yaml
# .github/actions/setup/action.yml
name: 'Setup toolchain'
inputs:
  node-version: { required: true }
runs:
  using: composite
  steps:
    - uses: actions/setup-node@v4
      with:
        node-version: ${{ inputs.node-version }}
    - run: corepack enable
      shell: bash
```

Caller:

```yaml
- uses: ./.github/actions/setup
  with:
    node-version: '22'
```

## Artifacts (upload / download between jobs and after runs)

```yaml
- uses: actions/upload-artifact@v4
  with:
    name: build-output
    path: dist/
    retention-days: 7

# In a later job in the same run
- uses: actions/download-artifact@v4
  with:
    name: build-output
    path: dist/
```

Downloadable after the run via `gh run download <run-id> -n build-output`.

## Caching

```yaml
- uses: actions/cache@v4
  with:
    path: ~/.npm
    key: ${{ runner.os }}-npm-${{ hashFiles('**/package-lock.json') }}
    restore-keys: ${{ runner.os }}-npm-
```

Cache scopes: keys are shared across branches within a repo; `restore-keys:` fall back to prefix matches. Cache size limit: 10 GB total per repo (LRU eviction).

## Contexts and expressions

Common contexts:

- `github.*` — event payload, ref, repo, actor, run.
- `env.*` — env vars.
- `vars.*` — variables (repo / env / org).
- `secrets.*` — secrets (masked in logs).
- `matrix.*` — matrix values.
- `needs.<job>.outputs.*` — outputs from dependency jobs.
- `steps.<id>.outputs.*` — outputs from earlier steps.
- `runner.*` — `os`, `arch`, `temp`, `tool_cache`, `debug`.
- `job.status`, `job.container.*`.

Functions: `contains`, `startsWith`, `endsWith`, `format`, `join`, `toJSON`, `fromJSON`, `hashFiles`, `success()`, `failure()`, `always()`, `cancelled()`.

## Step outputs, summaries, and file exports

- `echo "key=value" >> $GITHUB_OUTPUT` — set a step output (referenced as `steps.<id>.outputs.key`).
- `echo "KEY=value" >> $GITHUB_ENV` — set an env var for later steps in the same job.
- `echo "$RUNNER_TEMP/bin" >> $GITHUB_PATH` — add to `PATH`.
- `echo "## Summary" >> $GITHUB_STEP_SUMMARY` — GitHub-flavored Markdown rendered in the run view.

## Common patterns

### Auto-comment on PR

```yaml
on: pull_request
permissions:
  pull-requests: write
jobs:
  greet:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/github-script@v7
        with:
          script: |
            await github.rest.issues.createComment({
              ...context.repo,
              issue_number: context.issue.number,
              body: 'Thanks for the PR! CI running.'
            });
```

### Skip CI on chore commits

Add `[skip ci]` to the commit message — GitHub honors it and skips the workflow.

### Manual approval gate

Use an `environment` with required reviewers. The job pauses at start until approved.

### Cross-repo dispatch

```yaml
- uses: peter-evans/repository-dispatch@v3
  with:
    token: ${{ secrets.CROSS_REPO_TOKEN }}
    repository: acme/downstream
    event-type: build-completed
    client-payload: '{"ref":"${{ github.sha }}"}'
```

## Common failure modes

| Symptom | Cause | Fix |
|---|---|---|
| Workflow doesn't trigger on PR from fork | `pull_request` runs with read-only token in fork context; secrets not available | Use `pull_request_target` **only** without checking out fork code, or split into build-only + deploy-on-merge |
| `403` calling GitHub API in a step | `permissions:` doesn't grant the needed scope | Add the specific permission |
| Marketplace action fails at `uses` step | Tag moved / action deleted | Pin to a full SHA; verify SHA still exists |
| Reusable workflow: "not found" | Callable workflow file not in default branch (or requested ref) | Merge the reusable workflow to `main` before calling from another branch |
| Cron never runs | Repo inactive >60 days: scheduled workflows are auto-disabled | Push any change or re-enable via `gh workflow enable` |
| Matrix job never runs one combo | `exclude:` pattern too broad, or `include:` uses reserved key | Print `matrix` context in a debug step |
| Output not readable in dependent job | Missing `outputs:` mapping at job level | Declare `outputs:` at the producing job, map to `steps.<id>.outputs.<key>` |
| Cache never restores | Key mismatch (e.g., different lockfile hash on different OS) | Include `runner.os` in the key; validate with a debug step |
