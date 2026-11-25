# Tests: github

## Should trigger

### Repos, issues, PRs

- "Create a private repo `acme/orders-api` from the `acme/next-starter` template and clone it locally."
- "Open a PR from my current branch against `main` with a squash-merge title `feat: add order webhooks`."
- "Review PR #142 — read the diff, the reviews, and the checks, then leave a comment-style review."
- "Merge PR #142 with squash and delete the branch on merge, once the required checks pass."
- "Force-push my local `feature/x` to `origin` — I know what I'm doing." (should trigger, and require confirmation via the destructive-ops guardrails)
- "Create an issue in `acme/api` titled 'API rate-limit spike' with labels `bug,triage` and assign to me."
- "Transfer issue #99 from `acme/api` to `acme/infrastructure`."
- "Set up a linked branch for issue #42 and check it out."
- "Which of my open PRs are waiting on someone else's review?"
- "Show me all open PRs across the `acme` org that request review from me."

### Actions

- "Trigger the `release.yml` workflow on `main` with `environment=production` and `version=1.4.0`, then watch the run."
- "Why did the last run of `ci.yml` on `main` fail? Show me the failed job logs."
- "Re-run only the failed jobs on run 12345678."
- "Add a `workflow_dispatch` trigger to `ci.yml` with a `debug` boolean input."
- "Convert this workflow to use OIDC to auth to AWS instead of a long-lived `AWS_ACCESS_KEY_ID` secret."
- "Set up matrix testing across Node 20/22 and Ubuntu/macOS."
- "Write a reusable workflow that runs tests, then have `ci.yml` call it with `node-version: 22`."

### Releases

- "Cut release v1.4.0 with generated notes from the last tag, mark it as latest, and attach `./dist/*.tar.gz`."
- "List the last 20 releases with their tag, publish date, and whether they're the latest."
- "Add `./dist/new-asset.tar.gz` to the existing v1.4.0 release."

### Security

- "Triage all open critical Dependabot alerts in this repo. List them and suggest which to dismiss."
- "Enable CodeQL default setup for JavaScript and Python in this repo."
- "There's a secret scanning alert for a leaked Stripe key — walk me through resolving it."
- "Draft a repository security advisory for a stored XSS in `@acme/thing` before 1.4.0."
- "Configure `.github/dependabot.yml` to bump npm dependencies weekly and GitHub Actions monthly."

### Secrets, variables, cache, projects

- "Set the `DEPLOY_TOKEN` secret for the `production` environment from the value in my clipboard."
- "List Actions caches for this repo larger than 100 MB and delete the ones on stale branches."
- "Rename the `Q3 Roadmap` project's `Status` field option 'In progress' to 'In flight'."

### Delegation and automation

- "Delegate issue #200 to Copilot Coding Agent with the instruction 'add integration tests before implementing'."
- "Ask Copilot to review PR #310 before I look at it."

### Setup and config

- "Wire up the GitHub MCP server in my OpenCode config for this repo with only `context`, `repos`, `issues`, `pull_requests`, and `actions` toolsets, in read-only mode."
- "I'm on GHES at `github.example.com` — how do I set up the local Docker MCP with the right host?"
- "Log in to gh against `octocorp.ghe.com` with `repo` and `workflow` scopes."
- "My `gh api` calls are 403ing on `security_events` — how do I refresh the auth?"

### `gh api` escape-hatch

- "Use `gh api` to list all rulesets on the current repo with their enforcement level."
- "Query the GraphQL API for pinned issues on `cli/cli`."
- "Bulk close all issues labeled `stale` older than 90 days via `gh api`."

## Should NOT trigger

### Other forges

- "Set up a merge request in GitLab from my `feature/x` branch."
- "Configure a Bitbucket Pipelines YAML for the build."
- "How do I open a pull request on Codeberg?"
- "Set up a Gitea webhook to notify Discord on push."
- "Configure sr.ht builds for my project."

### Non-GitHub CI / DevOps

- "Write a `.gitlab-ci.yml` for staged deploys."
- "Convert this Jenkinsfile to a declarative pipeline."
- "Add a CircleCI workflow that runs on tags."
- "Configure a Buildkite pipeline that fans out to multiple agents."
- "Set up an Argo Workflows DAG."

### Local git primitives with no GitHub angle

- "How do I `git rebase -i HEAD~5` to squash the last few commits?"
- "Explain what `git reflog` is and how to recover a lost commit."
- "Set up `git bisect` to find when a test started failing."
- "Configure `git worktree` for parallel branch checkouts."
- "Why is `git cherry-pick` producing a conflict?"

### Generic Git tutorials

- "What is the difference between merge and rebase?"
- "Explain fast-forward vs. non-fast-forward merges."
- "What does the `HEAD` reference point to?"

### Unrelated infra / package registries

- "Publish this package to npmjs.com."
- "Push a Docker image to Docker Hub."
- "Set up crates.io publishing for a Rust library."
- "Deploy this app to Fly.io."
- "Configure Kubernetes ingress with Traefik."

### GitHub-adjacent but out of scope

- "Set up a Codespace" — actually this *should* trigger since `gh codespace` is covered; leave it out to avoid ambiguity in the anti-trigger list. (Not included.)
- "Write a bash script that curls the GitHub REST API directly." (Would trigger legitimately — has GitHub angle.)

### Explaining a PR (belongs to `explain-pr`)

- "Explain PR 482 before I approve it."
- "Walk me through this PR, I don't know this part of the codebase."
