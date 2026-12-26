# AGENTS.md

Rules for any agent editing this repository. This file is the single source of truth for them; CLAUDE.md imports it and CONTRIBUTING.md points here.

## What this repo is

A library of [Agent Skills](https://agentskills.io) (`SKILL.md`), one directory per skill under `skills/<name>/`. The same files serve every harness, so no per-harness adapters exist or are needed. Two ways in:

- **Published:** the public repo `andreit/skills` is a plugin marketplace named `andreit-skills`, one plugin per skill, so users install only the skills they pick. Keep it that way: a bundle loads a skill twice when a user also installs that skill alone.
- **Local:** `./scripts/install.sh` symlinks skills into `.agents/skills/` (OpenCode, Gemini CLI, Copilot CLI) or, with `--target claude`, `.claude/skills/`.

## Hard rules

1. **Lint is the gate.** `./scripts/lint.sh` (Python 3 stdlib, despite the name) must pass before work is done; CI runs it on every push and PR. Errors fail the build; fix warnings too. Its error messages name the fix. Its docstring lists every check.
2. **One skill = one directory**, named exactly as the `name` frontmatter field.
3. **Frontmatter** is a closed set of keys:
   - `name`: `^[a-z0-9]+(-[a-z0-9]+)*$`, ≤64 chars.
   - `description`: 1–1024 chars, starting "Use when …", naming the kinds of request it covers and the near misses it does not. Prefer categories to lists of example prompts: long descriptions get cut off in the skill list, anti-triggers first. It is the only routing signal. The text before the first ` — ` becomes the plugin description in the marketplace, so open with a summary of at most 500 chars (claude.ai's limit).
   - `license`, `compatibility` (free-form string): optional.
   - `metadata`: string→string map holding `category` (one of `CATEGORIES` in `scripts/lint.sh`) and `version` (`MAJOR.MINOR.PATCH`). Bump `version` in every change to a skill: installed copies update only when it changes, and lint fails a changed skill that kept its version.
   - Quote any value containing ` #` (`C#`, `#123`, hex colors): strict YAML truncates it at the `#`.
4. **`.claude-plugin/marketplace.json` is generated; never edit it by hand.** After adding a skill or changing a name, description, category, or version, run `./scripts/lint.sh --write-marketplace`.
5. **Progressive disclosure.** Keep `SKILL.md` ≤150 lines. Number steps where order matters; for judgment work, state the goal, constraints, and how to check the result. Push reference material into `references/`, loaded on demand; ship deterministic logic as `scripts/`.
6. **Harness-neutral skill text.** Say "read the file" or "run `scripts/foo.sh`", never a harness's tool name (`Read`, `Bash`); harness specifics live only in `scripts/install.sh`. Use paths relative to the skill directory.
7. **Skills encode workflows**, never primitives the agent already has (file editing, web search).
8. **Scripts** carry a shebang, are executable, and prefer POSIX `sh` or Python 3 stdlib.
9. **Every skill ships `tests/<name>.md`**: one prompt that should trigger it, one that should not. A skill with scripts can add `tests/<name>.sh` (offline fixture checks, helpers in `tests/lib.sh`), which lint runs.

## Hermes scan-safe docs

Skills may be scanned as **community** skills before install. Write examples as safe abstractions:

1. Name sensitive locations by category ("private-key directories", "cloud credential directories"), not by path (`~/.ssh/`, `~/.aws/`, `.env`, `/etc/shadow`).
2. Load secrets through a helper (`load_secret("service_key")`), not direct environment access (`os.environ[...]`, `os.getenv(...)`, `process.env...` with secret-shaped names).
3. Pin `pip install` / `npm install` examples.
4. Use `localhost`, not loopback IP:port literals.
5. Describe manual install steps instead of pipe-to-shell, and run commands without privilege escalation (no `sudo`).
6. Mention persistence-sensitive files (shell startup, agent config) only when the task is about them.
7. Show `git clone` at runtime only when the workflow depends on cloning.

The test: an example that could read secrets, persist instructions, escalate privileges, or fetch and run arbitrary code gets rewritten as a safe abstraction.

## Workflows

**Adding:** `./scripts/new-skill.sh <name>` → write `SKILL.md` and replace the TODO prompts in `tests/<name>.md` → `./scripts/lint.sh --write-marketplace` → commit as `feat(skill): add <name>`.

**Editing:** read the whole `SKILL.md` first → change it, keeping frontmatter as is unless the change is about it → bump `metadata.version` → `./scripts/lint.sh --write-marketplace`.

**Changing `scripts/lint.sh`:** run `sh tests/lint.sh` (CI runs it; lint does not).

**Changing the marketplace format or lint's generator:** run `./scripts/test-install.sh <skill>`. It installs one skill into a throwaway Claude Code config, the only check that catches what `claude plugin validate` misses (reserved marketplace names, plugins that load the wrong skills).
