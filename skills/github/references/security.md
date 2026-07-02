# GitHub security surfaces

GitHub ships four native security surfaces with their own APIs, alerts, and workflows. MCP exposes rich read tools for all of them (a big win over gh, which needs `gh api` for most); writes go through `gh api` in either case.

- **Dependabot** — vulnerability alerts for dependencies + automated version updates.
- **Code scanning** — static analysis alerts (CodeQL, or third-party tools uploading SARIF).
- **Secret scanning** — leaked-credential detection (in commits and PR pushes).
- **Security advisories** — CVE-track publications: repo advisories (draft → published) + a global database.

Plus:

- **Copilot Autofix** — auto-suggests fixes for code scanning alerts.
- **Push protection** — blocks a push containing a scanned secret.
- **Code quality findings** — CodeQL and third-party quality findings (separate from security).

## Dependabot

### Alerts

MCP:

- `list_dependabot_alerts` — filter by `state: open|dismissed|auto_dismissed|fixed`, `severity: critical|high|medium|low`, `ecosystem: npm|pip|maven|...`, `package`, `manifest`, `scope: development|runtime`.
- `get_dependabot_alert` — one alert with full context: vulnerability details, affected package + version range, patched version, dismissal reason.

CLI (gh api):

```sh
gh api /repos/{owner}/{repo}/dependabot/alerts?state=open --paginate \
  --jq '.[] | {n: .number, severity: .security_advisory.severity, pkg: .dependency.package.name, patched: .security_vulnerability.first_patched_version.identifier}'

gh api /repos/{owner}/{repo}/dependabot/alerts/<n>
```

### Dismiss (destructive — confirm)

MCP has no dismiss tool. Use `gh api`:

```sh
gh api -X PATCH /repos/{owner}/{repo}/dependabot/alerts/<n> \
  -f state=dismissed \
  -f dismissed_reason=tolerable_risk \
  -f dismissed_comment="Not exploitable: unreachable code path"
```

Dismiss reasons: `fix_started` | `inaccurate` | `no_bandwidth` | `not_used` | `tolerable_risk`.

Reopen a dismissed alert: `PATCH` with `-f state=open`.

### Update (`.github/dependabot.yml`)

Configures both **security updates** (for open Dependabot alerts) and **version updates** (weekly bumps regardless of alerts).

```yaml
version: 2
updates:
  - package-ecosystem: npm
    directory: /
    schedule:
      interval: weekly
      day: monday
      time: '09:00'
    open-pull-requests-limit: 5
    reviewers: ['acme/security']
    assignees: ['@octocat']
    labels: ['dependencies']
    groups:
      minor-and-patch:
        applies-to: version-updates
        update-types: [minor, patch]
    ignore:
      - dependency-name: 'react'
        versions: ['18.x']

  - package-ecosystem: github-actions
    directory: /
    schedule:
      interval: weekly

  - package-ecosystem: docker
    directory: /
    schedule:
      interval: monthly
```

Ecosystems: `npm`, `pip`, `pip-compile`, `poetry`, `bundler`, `maven`, `gradle`, `nuget`, `composer`, `docker`, `github-actions`, `terraform`, `gomod`, `cargo`, `mix`, `swift`, `hex`, `elm`, `submodules`, `devcontainers`.

## Code scanning (CodeQL and third-party SARIF)

### Alerts

MCP:

- `list_code_scanning_alerts` — filter by `state: open|closed|dismissed|fixed`, `severity: critical|high|medium|low|warning|note|error`, `tool_name` (e.g. `CodeQL`, `Semgrep`), `ref: refs/heads/<branch>`.
- `get_code_scanning_alert` — full alert: rule ID, rule description, location (file:line), most recent instance, dismissal history.

CLI:

```sh
gh api /repos/{owner}/{repo}/code-scanning/alerts?state=open --paginate \
  --jq '.[] | {n: .number, rule: .rule.id, severity: .rule.severity, path: .most_recent_instance.location.path}'

gh api /repos/{owner}/{repo}/code-scanning/alerts/<n>
```

### Dismiss / update (destructive — confirm)

```sh
gh api -X PATCH /repos/{owner}/{repo}/code-scanning/alerts/<n> \
  -f state=dismissed \
  -f dismissed_reason=false_positive \
  -f dismissed_comment="Analyzer misread the sanitizer"
```

Dismiss reasons: `false positive` | `won't fix` | `used in tests`.

Reopen: `-f state=open`.

### Enabling CodeQL (default setup)

Repo settings → Code security → CodeQL → Default. Enables `github/codeql-action` on push and PR for the default branch. Zero config for supported languages.

For custom queries / third-party tools, use the advanced setup:

```yaml
# .github/workflows/codeql.yml
name: CodeQL
on:
  push: { branches: [main] }
  pull_request: { branches: [main] }
  schedule: [{ cron: '0 6 * * 1' }]

permissions:
  contents: read
  security-events: write
  actions: read

jobs:
  analyze:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        language: [javascript-typescript, python, go]
    steps:
      - uses: actions/checkout@v4
      - uses: github/codeql-action/init@v3
        with:
          languages: ${{ matrix.language }}
          queries: security-extended
      - uses: github/codeql-action/analyze@v3
```

### Uploading SARIF from a third-party tool

```yaml
- uses: <analyzer>@v1
  with: { output: results.sarif }
- uses: github/codeql-action/upload-sarif@v3
  with:
    sarif_file: results.sarif
    category: <analyzer-name>          # separates per-tool alert lists
```

### Copilot Autofix

If enabled at org, most CodeQL alerts show a "Copilot Autofix" button on the alert page that generates a patch and opens it as a suggestion in the PR flow. No CLI/MCP surface — user-triggered from the UI or PR review.

## Secret scanning

### Alerts

MCP:

- `list_secret_scanning_alerts` — filter by `state: open|resolved`, `secret_type` (e.g. `github_personal_access_token`, `aws_access_key_id`, `stripe_api_key`), `resolution` (when closed).
- `get_secret_scanning_alert` — includes commit locations, first/last seen, secret partial view.

CLI:

```sh
gh api /repos/{owner}/{repo}/secret-scanning/alerts?state=open --paginate \
  --jq '.[] | {n: .number, type: .secret_type_display_name, created: .created_at}'
```

### Resolve (destructive — confirm)

```sh
gh api -X PATCH /repos/{owner}/{repo}/secret-scanning/alerts/<n> \
  -f state=resolved \
  -f resolution=revoked                          # or false_positive | wont_fix | used_in_tests | pattern_deleted | pattern_edited
```

If a secret is real: **revoke first, then resolve**. Do not resolve a real secret as false_positive.

### Push protection

Repo/org setting; blocks pushes that contain detected secrets. If a developer bypasses (with a documented reason), an alert is created and can be reviewed. Custom patterns are configurable at org/enterprise level.

### Custom patterns

Repo/org → Code security & analysis → Secret scanning → Custom patterns. Regex-based, with a required `secret` capture group and optional `before_secret` / `after_secret` context.

## Repository security advisories

Draft → publish workflow for reporting a vulnerability in your own project.

MCP:

- `list_repository_security_advisories` — for a specific repo.
- `list_org_repository_security_advisories` — org-wide.

CLI:

```sh
gh api /repos/{owner}/{repo}/security-advisories --paginate
gh api /repos/{owner}/{repo}/security-advisories/<ghsa-id>

# Create a draft
gh api -X POST /repos/{owner}/{repo}/security-advisories \
  -f summary="XSS in ..." \
  -f description="..." \
  -f severity=high \
  -F 'vulnerabilities[][package][ecosystem]=npm' \
  -F 'vulnerabilities[][package][name]=@acme/thing' \
  -F 'vulnerabilities[][vulnerable_version_range]=<1.4.0' \
  -F 'vulnerabilities[][patched_versions]=1.4.0'
```

Flow: create draft → coordinate a fix → request CVE (if applicable) → publish. Publishing propagates to the GitHub Advisory Database, `npm audit`, `dependabot`, etc.

**Confirm every publish** — a public advisory can't be un-published.

### Private vulnerability reporting

Enable in repo settings → Security → Advisories. Lets researchers report a vulnerability privately (which becomes a draft advisory).

## Global security advisories

Public database of known vulnerabilities across ecosystems.

MCP:

- `list_global_security_advisories` — filter by `ecosystem`, `severity`, `type: reviewed|malware|unreviewed`, `cve_id`, `ghsa_id`, `cwes`, `published`, `updated`, `modified`.
- `get_global_security_advisory` — one advisory by GHSA ID.

CLI:

```sh
gh api "/advisories?ecosystem=npm&severity=critical&per_page=50" --paginate
gh api /advisories/GHSA-xxxx-xxxx-xxxx
```

## Code quality findings

MCP: `get_code_quality_finding` — for CodeQL quality queries and third-party quality tools. Similar shape to code scanning alerts but on the "quality" pillar (maintainability, reliability) rather than security.

Typically less agent-driven; enable via the same CodeQL workflow with a quality-focused query pack (`security-and-quality`).

## Triage playbook (Dependabot / code scanning / secret scanning)

1. List open alerts, filter by severity.
2. For each, `get_*_alert` to load context: package/rule, location, remediation.
3. **Real** → open a fix PR (or `Fixes GHSA-...` in commit message so the alert auto-closes on merge).
4. **False positive / not exploitable** → dismiss/resolve with the right reason + a clear comment describing why. Never dismiss without a comment.
5. **Need more info** → leave open; add a comment on the alert page explaining what's pending.

## Notifications for security

- Security alerts show under repo Security tab and (with the right notification settings) email/Slack.
- `manage_repository_notification_subscription` (MCP notifications toolset) can subscribe to a repo's security events.

## Common failure modes

| Symptom | Cause | Fix |
|---|---|---|
| `list_dependabot_alerts` returns 403 | PAT missing `security_events` scope (or fine-grained "Dependabot alerts: Read") | Add scope; refresh with `gh auth refresh -s security_events` |
| Code scanning uploads succeed but no alerts | Language not in CodeQL supported list, or SARIF category mismatch | Verify language is supported; align `category:` across upload steps |
| Secret scanning misses a custom secret | Regex too broad → auto-disabled | Refine pattern; include `before_secret` / `after_secret` context |
| Advisory publish rejected | Missing required fields (severity, affected package range) | Fill required fields; use draft → publish flow, not direct publish |
| Dependabot PR conflict never resolves | `open-pull-requests-limit` too low + stale PRs | Bump limit, merge/close stale, let Dependabot re-open |
| Push protection blocking a legitimate commit | Test fixture that looks like a real secret | Rewrite fixture; document with an approved bypass reason |
