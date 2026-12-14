# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A personal, shareable library of agentic skills in the [Agent Skills](https://agentskills.io) open standard (`SKILL.md` format). Each skill is one directory under `skills/`. Skills are installed into the universal `.agents/skills/` path via symlinks and are consumed unchanged by any compatible harness (OpenCode, Gemini CLI, GitHub Copilot CLI) — there are no per-harness adapters, and none should be added.

**`AGENTS.md` is the source of truth for the rules an agent must follow when editing this repo. Read it before making changes.** This file is a fast orientation; `AGENTS.md` and `CONTRIBUTING.md` carry the full detail.

## Commands

```sh
./scripts/lint.sh                 # validate ALL skills — must pass before any work is "done"
./scripts/new-skill.sh <name>     # scaffold skills/<name>/ + tests/<name>.md from the template
./scripts/install.sh              # symlink every skill into ~/.agents/skills (OpenCode/Gemini/Copilot)
./scripts/install.sh --target claude   # symlink into ~/.claude/skills (Claude Code)
./scripts/install.sh --scope project   # ./.agents/skills instead (--target/--scope compose)
./scripts/install.sh --dry-run    # preview install without touching anything
./scripts/uninstall.sh            # remove the symlinks (takes the same --target/--scope flags)
```

**Installing into Claude Code:** Claude Code discovers skills under `~/.claude/skills/` (user) or `./.claude/skills/` (project) — it does **not** read the universal `.agents/skills/` path the other harnesses share, so it needs `--target claude`. Install uses **symlinks** into that directory, and Claude Code follows them (verified: the symlinked `SKILL.md` resolves and is discovered), so no copy mode is needed. Newly installed skills only appear in a **new** session, not the running one.

- **Lint is the gate.** `scripts/lint.sh` is a Python 3 stdlib script (despite the `.sh` name) with no dependencies. CI (`.github/workflows/lint.yml`) runs it on every push and PR; it must be green to merge. Errors fail the build; warnings do not but should be addressed.
- `tests/<name>.md` files are manual eval prompts (one that should trigger the skill, one that should not), tried by hand in a harness. Skills with scripts can add an executable `tests/<name>.sh`: offline fixture checks that lint runs and fails on a non-zero exit (helpers in `tests/lib.sh`; see `tests/copywriting.sh`). Lint also syntax-checks every skill script (`sh -n`, Python `compile`, and `shellcheck -S warning` when installed, as on CI).

## Architecture

Every skill directory follows the same shape:

```
skills/<name>/
  SKILL.md        # frontmatter + concise workflow (the ONLY file always loaded)
  references/     # progressive-disclosure docs, loaded on demand from SKILL.md
  scripts/        # executable helpers (shebang + chmod +x required)
  assets/         # templates / boilerplate the skill emits
tests/<name>.md   # eval prompts (required for every skill; lint enforces existence)
```

The design hinges on **progressive disclosure**: the model only ever sees `SKILL.md` (and, first, only its `description`) when deciding whether to engage. Keep `SKILL.md` ≤150 lines of numbered, deterministic steps; push everything else into `references/` and have the body instruct the agent to read those files on demand. Ship deterministic logic as `scripts/`, not as prose the model re-derives. This is why some skills (e.g. `github`, `stripe`, `supabase`, `pandoc`) have a thin `SKILL.md` but a dozen reference docs.

The `description` frontmatter field is load-bearing: it is the sole signal for skill routing, so it must start with a precise "Use when …" trigger and enumerate concrete triggers **and** anti-triggers. Vague descriptions break routing.

## Hard constraints (enforced by lint or convention)

- **Directory name === `name` frontmatter field**, both matching `^[a-z0-9]+(-[a-z0-9]+)*$`, ≤64 chars.
- **Frontmatter keys are a closed set**: `name`, `description` (required); `license`, `compatibility`, `metadata` (optional; `metadata` is a string→string map). Any other key is ignored by OpenCode and warned by lint.
- **No harness-specific tool names in `SKILL.md`.** Never write `Read`, `Bash`, `Grep`, etc. — those are OpenCode-internal. Say "read the file" / "run `scripts/foo.sh`". Harness specifics live only in `scripts/install.sh`.
- **No hardcoded absolute paths in skills.** Use paths relative to the skill directory.
- **Skills encode workflows, not primitives.** Don't re-implement file editing, web search, etc.
- **The ` #` YAML trap:** a bare (unquoted) frontmatter value containing ` #` is silently truncated at the `#` by strict YAML parsers (the lint parser is lenient and won't catch the effect, but it warns on the pattern). Any description mentioning `C#`, issue/PR `#123`, hex colors, IRC/Slack channels, etc. must be wrapped in double quotes. Heed lint warnings about this.

## Hermes scan-safe authoring

Skills may be scanned as **community** skills before install, so docs must avoid patterns that trip the scanner: literal credential paths (prefer "private-key directories" over `~/.ssh/`), direct secret-env access snippets (prefer `load_secret(...)` over `os.getenv("API_TOKEN")`), `curl | sh`, `sudo`, shell-startup-file persistence, hardcoded IP:port literals (prefer `localhost`), and unpinned `pip install` / `npm install`. See the full list in `AGENTS.md` and `README.md`.

## Adding or editing a skill

Adding: `./scripts/new-skill.sh <name>` → edit `SKILL.md` (tight frontmatter, numbered steps) → fill in `tests/<name>.md` (replace the TODO trigger/anti-trigger prompts) → `./scripts/lint.sh` → commit as `feat(skill): add <name>`.

Editing: read the whole `SKILL.md` first, preserve frontmatter unless intentionally changing it, move any detail that pushes the body past ~150 lines into `references/`, then re-run lint.
