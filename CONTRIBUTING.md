# Contributing

Bug reports and fixes to existing skills are welcome: open an issue or a PR. This is a personal library, so proposals for new skills are out of scope. If you built one, publish it from your own repo; `npx skills` and plugin marketplaces install from any GitHub repo.

The rules every change follows (frontmatter, length, scan-safe wording) live in [AGENTS.md](./AGENTS.md). This page is the walkthrough.

## Changing a skill

1. Edit it, then bump `metadata.version` in its frontmatter. Installed copies update only when the version changes, so lint fails a changed skill that kept its version.
2. Run `./scripts/lint.sh --write-marketplace` and fix what it reports. CI runs lint on every PR.

## Adding a skill

```sh
./scripts/new-skill.sh my-skill-name
$EDITOR skills/my-skill-name/SKILL.md
./scripts/lint.sh --write-marketplace
```

The scaffold's frontmatter looks like this once filled in:

```yaml
---
name: my-skill-name
description: Use when ...
license: MIT
metadata:
  category: engineering
  version: 0.1.0
---
```

The `description` is the only thing the model sees when deciding whether to load the skill, so make it a precise trigger:

- Bad: `Helps with git.`
- Good: `Use when preparing a tagged release: drafts changelog from merged PRs, proposes a version bump, and emits a gh release create command.`

Structure the body as **When to use** (triggers and anti-triggers), **Workflow** (numbered steps that point at `scripts/` and `references/` by relative path), and **Resources** (a short index of bundled files).

## Testing

`tests/<skill-name>.md` holds one prompt that should trigger the skill and one that should not. Try them by hand after `./scripts/install.sh`.

A skill with scripts can also ship `tests/<skill-name>.sh`: offline checks that feed the scripts fixture inputs and compare output and exit codes. Lint runs it. Source `tests/lib.sh` for the `expect` / `expect_has` helpers; see `tests/copywriting.sh`.
