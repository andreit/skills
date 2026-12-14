# Contributing

Bug reports and fixes to existing skills are welcome: open an issue or a PR. This is a personal library, so proposals for new skills are out of scope. If you built one, publish it from your own repo; `npx skills` and plugin marketplaces install from any GitHub repo.

## Adding a skill

```sh
./scripts/new-skill.sh my-skill-name
$EDITOR skills/my-skill-name/SKILL.md
./scripts/lint.sh --write-marketplace
```

## Writing a good `SKILL.md`

### Frontmatter

```yaml
---
name: my-skill-name           # must match the directory name; ^[a-z0-9]+(-[a-z0-9]+)*$
description: Use when ...     # 1–1024 chars; start with a trigger phrase
license: MIT                  # optional
compatibility: opencode       # optional, free-form string
metadata:                     # string-to-string map
  category: engineering       # required: engineering | web-stack | design | documents | product | productivity
  version: 1.0.0              # required; bump on every change so installs update
---
```

The `description` is the only thing the model sees when deciding whether to load the skill. Make it a precise trigger:

- Bad: `Helps with git.`
- Good: `Use when preparing a tagged release: drafts changelog from merged PRs, proposes a version bump, and emits a gh release create command.`

### Body

Keep it under ~150 lines. Structure as:

1. **When to use** — concrete triggers and anti-triggers.
2. **Workflow** — numbered, deterministic steps. Reference `scripts/` and `references/` by relative path.
3. **Resources** — short index of bundled files.

Push long reference material into `skills/<name>/references/` and instruct the agent to read it on demand. Ship deterministic logic as scripts under `skills/<name>/scripts/` rather than asking the model to re-derive it.

### Things to avoid in the body

- Mentioning harness-specific tool names (e.g. `Read`, `Bash`, `Grep`). Stay generic — say "read the file" or "run the script".
- Hardcoded absolute paths. Use paths relative to the skill directory.
- Re-implementing primitives the agent already has (file editing, web search). Skills encode *workflows*.

## Testing

Each skill ships `tests/<skill-name>.md` with:

- At least one prompt that **should** trigger the skill.
- At least one prompt that **should not** trigger it (anti-trigger).

Try the prompts by hand: install the repo into your harness and run them.

A skill with scripts can also ship `tests/<skill-name>.sh`: offline checks that feed the scripts fixture inputs and compare output and exit codes. Lint runs it and fails on a non-zero exit. Source `tests/lib.sh` for the `expect` / `expect_has` helpers; see `tests/copywriting.sh`.

## Linting

`./scripts/lint.sh` checks:

- Frontmatter present and valid.
- `name` matches directory name and regex.
- `description` length in bounds.
- `SKILL.md` line count under cap.
- All referenced files in `scripts/`, `references/`, `assets/` exist.
- Scripts have a shebang, are executable, and parse (`sh -n`, Python `compile`, `shellcheck -S warning` when installed).
- `tests/<skill-name>.md` exists.
- `metadata.category` is one of the marketplace categories, and `metadata.version` is `MAJOR.MINOR.PATCH`. Bump the version in every PR that changes a skill: Claude Code and Copilot only update an installed skill when its version changes. Lint fails when a skill changed since `origin/main` (override with `LINT_BASE`) without a bump.
- `.claude-plugin/marketplace.json` matches `skills/`: one plugin per skill, described by its frontmatter `description` and grouped by `metadata.category`. Lint fails when it is stale; `./scripts/lint.sh --write-marketplace` regenerates it. Never edit it by hand.
- `tests/<skill-name>.sh`, if present, exits 0. Use it for offline fixture checks of a skill's scripts.

CI runs lint on every PR. Lint must be green before merge.
