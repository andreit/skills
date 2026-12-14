# AGENTS.md

Rules for any agent editing this repository.

## What this repo is

A library of [Agent Skills](https://agentskills.io)-format skills (`SKILL.md`), canonical under `skills/<name>/`. Installed via symlinks into a harness skills directory: the universal `.agents/skills/` path (honored natively by OpenCode, Gemini CLI, and GitHub Copilot CLI), or `.claude/skills/` for Claude Code, which does not read the universal path (`./scripts/install.sh --target claude`). The `SKILL.md` files are identical across all of them — only the install target differs, and no harness-specific adapters exist or are needed.

## Hard rules

1. **One skill = one directory** under `skills/`. Directory name must match the `name` frontmatter field exactly.
2. **`SKILL.md` must validate.** Run `./scripts/lint.sh` before declaring work complete. Lint must pass.
3. **Frontmatter constraints** (enforced by OpenCode and the linter):
   - `name`: required, regex `^[a-z0-9]+(-[a-z0-9]+)*$`, 1–64 chars, matches directory name.
   - `description`: required, 1–1024 chars, should start with a trigger phrase ("Use when …") so the model can route correctly.
   - Optional: `license`, `compatibility`, `metadata` (string-to-string map).
   - No other fields — OpenCode ignores them.
4. **Keep `SKILL.md` short.** Aim for ≤150 lines. Push reference material into `references/` and load it on demand from within the skill's workflow.
5. **No harness-specific tool names in `SKILL.md`.** Write in generic terms ("read the file", "run `scripts/foo.sh`"). Harness specifics belong in `scripts/install.sh` or per-harness adapters, never in the skill body. Staying generic is also what keeps every skill portable across OpenCode, Gemini CLI, Copilot CLI, and Claude Code without edits.
6. **Scripts are executable and shebanged.** `chmod +x` and a `#!/usr/bin/env …` line. Prefer POSIX `sh` or Python 3 stdlib for portability.
7. **Every new skill ships a test prompt.** Add `tests/<skill-name>.md` with at least one prompt that should trigger the skill and one that should not.
8. **Write Hermes-scan-safe docs.** Community skills should avoid literal credential-path examples, direct secret-env access snippets, `curl | sh`, `sudo ...`, shell-startup-file persistence examples, hardcoded IP:port literals when `localhost` works, and unpinned package-install commands where a pin is practical.

## Workflow when adding a skill

1. `./scripts/new-skill.sh <skill-name>` — scaffolds the directory from `templates/SKILL.md.template`.
2. Edit `skills/<skill-name>/SKILL.md`. Keep frontmatter tight; write the body as numbered steps.
3. Add helpers under `scripts/`, docs under `references/`, templates under `assets/` as needed.
4. Add `tests/<skill-name>.md`.
5. Run `./scripts/lint.sh --write-marketplace`. Fix everything it reports.
6. Commit with a message like `feat(skill): add <skill-name>`.

## Workflow when editing an existing skill

1. Read the full `SKILL.md` first — do not skim.
2. Preserve frontmatter unless explicitly changing it.
3. If a change grows `SKILL.md` past ~150 lines, move detail into `references/` and link to it from the body.
4. Re-run `./scripts/lint.sh` (with `--write-marketplace` if the name or description changed).

## Anti-patterns to avoid

- Vague `description` ("helps with Python"). Bad — the model can't route. Use "Use when debugging Python tracebacks or analyzing exception chains."
- Dumping a wall of prose into `SKILL.md`. Use progressive disclosure.
- Hardcoding absolute paths. Use paths relative to the skill directory.
- Skills that duplicate built-in agent capabilities (file editing, web search, etc.). Skills should encode *workflows*, not re-implement primitives.
- Mentioning specific tool names like `Read`/`Bash`/`Grep` — those are OpenCode-internal. Stay generic.
- Literal exploit-shaped examples for sensitive paths / secret sources when a generic category description would teach the same lesson.
- Direct code snippets like `os.environ['SECRET_KEY']`, `os.getenv("API_TOKEN")`, `process.env.SECRET`, or `ENV['TOKEN']` in docs unless the secret-handling point itself is the subject.
- Install guidance that implies agent-side privilege escalation or arbitrary remote code execution when safer wording is available.

## Hermes scan-safe guidance

When editing skills in this repo, assume Hermes may scan them as **community** skills before install. To keep them installable:

1. Prefer **descriptive categories** ("private-key directories", "cloud credential directories", "OS password databases") over concrete sensitive paths.
2. Prefer **abstract secret-loading helpers** (`load_secret(...)`) over direct environment-variable access in examples.
3. Pin `pip install ...` / `npm install ...` examples where practical.
4. Prefer `localhost` over literal loopback IP:port examples.
5. Describe manual install flows instead of using `curl | sh` or other pipe-to-shell examples.
6. Mention persistence-sensitive files only when necessary, and avoid telling the agent to modify them unless that is the task.

## Where things live

| Concern | Location |
|---|---|
| Canonical skill source | `skills/<name>/SKILL.md` |
| On-demand reference docs | `skills/<name>/references/` |
| Executable helpers | `skills/<name>/scripts/` |
| Templates/boilerplate | `skills/<name>/assets/` |
| Repo tooling | `scripts/` (install, lint, new-skill) |
| Skill scaffold template | `templates/SKILL.md.template` |
| Eval prompts | `tests/<name>.md` |
| Script tests (optional, run by lint) | `tests/<name>.sh` |
