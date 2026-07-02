# Docs lookup — GitHub, gh CLI, MCP

For any non-trivial GitHub work, fetch the canonical doc before answering. GitHub ships changes weekly and stale answers (deprecated REST endpoints, removed workflow features, retired API versions, moved settings pages) are the top failure mode.

## Truth ranking (when sources disagree)

1. **GitHub REST/GraphQL API reference on `docs.github.com`** — the underlying source of truth. Version-scoped.
2. **`gh` manual on `cli.github.com/manual`** — matches the locally installed gh version; check `gh --version` and open the versioned page if the local install lags.
3. **GitHub MCP server README** (`github.com/github/github-mcp-server`) — tool catalog, toolsets, install flow. Trust `github-mcp-server tool-search` output over cached tool lists in blog posts.
4. **REST vs. GraphQL**: GraphQL usually has parity or ahead-of-REST features for issues / PRs / projects; REST is more forgiving for simple queries. When in doubt, prefer REST for reads (better cacheability) and GraphQL for writes that touch nested objects (single request, single mutation).
5. **Community blog posts and Stack Overflow answers** — assume they may be for a deprecated API version. Confirm against docs before using.

## Canonical URLs

### GitHub product & API docs

- `https://docs.github.com/` — top of the docs site. Version-scope with `/en/enterprise-server@X.Y` for GHES.
- `https://docs.github.com/en/rest` — REST API reference; every endpoint has a landing page with parameters, response schema, HTTP status codes, and required permissions.
- `https://docs.github.com/en/graphql` — GraphQL API reference; includes the schema explorer.
- `https://docs.github.com/en/actions` — Actions authoring: workflow syntax, contexts and expressions, events that trigger workflows, secrets and variables, environments, deployments.
- `https://docs.github.com/en/code-security` — Dependabot, code scanning (CodeQL), secret scanning, security advisories, security overview.
- `https://docs.github.com/en/repositories` — repo settings: branches, tags, releases, rulesets, branch protection, deploy keys, webhooks, CODEOWNERS.
- `https://docs.github.com/en/issues` — issues, sub-issues, projects v2, milestones, labels, discussions.
- `https://docs.github.com/en/pull-requests` — PR flow, reviews, merge queue, auto-merge, required checks.
- `https://docs.github.com/en/copilot` — Copilot for Business, Copilot Coding Agent, Copilot Autofix, Copilot in the CLI.
- `https://docs.github.com/en/authentication` — SSH keys, PATs (classic + fine-grained), GPG signing, SAML SSO.
- `https://docs.github.com/en/webhooks` — webhook events and payloads.

### gh CLI

- `https://cli.github.com/manual/` — the top of the manual, cross-linked to every subcommand.
- `https://cli.github.com/manual/gh_help_formatting` — the `--json` / `--jq` / `--template` formatting reference (template helpers: `color`, `join`, `pluck`, `tablerow`, `hyperlink`, `timeago`, `autocolor`, `truncate`).
- `https://cli.github.com/manual/gh_api` — the escape-hatch reference, including `-f` vs. `-F`, `--paginate`, `--slurp`, `--preview`, `--cache`.
- `https://github.com/cli/cli/releases` — release notes; helpful for "when did this flag land" questions.

### GitHub MCP server

- `https://github.com/github/github-mcp-server` — README with toolset catalog, install flow, remote vs. local, OAuth vs. PAT.
- `https://github.com/github/github-mcp-server/blob/main/docs/remote-server.md` — remote hosting details, headers (`X-MCP-Toolsets`, `X-MCP-Readonly`, `X-MCP-Insiders`), Insiders mode, GHEC data residency.
- `https://github.com/github/github-mcp-server/blob/main/docs/server-configuration.md` — recipes: minimal setup, read-only mode, combining tools with toolsets.
- `https://github.com/github/github-mcp-server/blob/main/docs/oauth-login.md` — native-binary OAuth flow, headless / device-code fallback, GHES OAuth, bringing your own OAuth or GitHub App.
- `https://github.com/github/github-mcp-server/blob/main/docs/tool-renaming.md` — old tool names kept as aliases for backward compatibility.

## `gh` as its own docs proxy

Every `gh` command has built-in help. When unsure:

```sh
gh help                        # top-level command list
gh <command> --help            # subcommand list for a command
gh <command> <subcommand> --help
gh help formatting             # --json / --jq / --template helper reference
gh help environment            # env var reference (GH_TOKEN, GH_HOST, ...)
gh help mintty                 # (Windows) Git Bash / mintty pitfalls
```

`gh api --help` alone documents the `-f` / `-F` / `--paginate` / `--jq` / `--template` / `--slurp` / `--preview` / `--cache` / `--hostname` flags exhaustively.

## GHES-specific docs

- Version-scope every URL: `https://docs.github.com/en/enterprise-server@3.14/rest` for GHES 3.14.
- The gh manual does not version its site; if a feature is missing on GHES, the docs will note "Available for … but not GitHub Enterprise Server."
- The GitHub MCP server local Docker image is compatible with GHES; the remote endpoint (`api.githubcopilot.com/mcp/`) is not (see `references/github-mcp.md`).

## GHEC data residency

- Docs live at `https://docs.github.com/` — the same site as `github.com`; the URL just resolves against your data-residency tenant when signed in.
- MCP remote URL: `https://copilot-api.<subdomain>.ghe.com/mcp` (replace `<subdomain>` with your tenant).
- `gh` needs `--hostname <subdomain>.ghe.com` on `gh auth login`, or set `GH_HOST`.

## Version detection

Before answering:

- `gh --version` — confirm the local gh matches what your docs advice assumes.
- Check the `X-GitHub-Api-Version` response header on `gh api /` (or any REST call) if you need to know which REST version you're targeting.
- MCP: `github-mcp-server --version` (if binary), or check the tool schema returned by `tools/list` — new toolsets and renamed tools show up there first.

## When the docs are wrong or missing

- REST endpoints occasionally have parameters not listed in the reference; the OpenAPI spec at `https://github.com/github/rest-api-description` is the authoritative source.
- GraphQL: the schema explorer at `https://docs.github.com/en/graphql/overview/explorer` (interactive) will show fields that haven't hit the reference yet.
- File an issue at `https://github.com/github/docs/issues` if you find a documented deprecation with no replacement path.
