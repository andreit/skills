# agent-skills

A personal, shareable library of agentic skills in the [Agent Skills](https://agentskills.io) open standard (`SKILL.md` format).

The `SKILL.md` format is shared, so the skills themselves work unchanged across harnesses — only the install directory differs.

Harnesses that honor the universal [`.agents/skills/`](https://agentskills.io) interoperability path (one install target reaches all three):

- [OpenCode](https://opencode.ai/docs/skills)
- [Gemini CLI](https://geminicli.com/docs/cli/skills/)
- [GitHub Copilot CLI](https://docs.github.com/en/copilot/concepts/agents/about-agent-skills) (also Copilot cloud agent and VS Code agent mode)

[Claude Code](https://docs.claude.com/en/docs/claude-code/skills) does **not** read `.agents/skills/`; it discovers skills under `~/.claude/skills/` (user) or `./.claude/skills/` (project). Install into it with `--target claude` (see Quickstart). The skill files are identical — only the target path changes.

No per-harness adapters needed — the format is shared; only the discovery path differs.

## Layout

```
skills/             # canonical skills (one directory per skill)
  <skill-name>/
    SKILL.md        # frontmatter + concise instructions
    references/     # progressive-disclosure docs (loaded on demand)
    scripts/        # executable helpers
    assets/         # templates, boilerplate
scripts/            # repo tooling (install, lint, scaffold)
templates/          # SKILL.md scaffold template
tests/              # eval prompts per skill (+ optional <name>.sh script tests)
```

## Quickstart

```sh
git clone https://github.com/<you>/agent-skills.git
cd agent-skills
./scripts/install.sh                    # ~/.agents/skills  (OpenCode, Gemini, Copilot)
./scripts/install.sh --target claude    # ~/.claude/skills  (Claude Code)
./scripts/install.sh --scope project    # ./.agents/skills  (project-scoped)
```

`--target` and `--scope` compose — e.g. `--target claude --scope project` installs into `./.claude/skills`. Install into more than one target by running the command once per target. `./scripts/uninstall.sh` takes the same `--target`/`--scope` flags to remove them.

Verify in your harness:

- **OpenCode** — skills appear in the `skill` tool's `<available_skills>` list.
- **Gemini CLI** — run `/skills list` inside a session, or `gemini skills list` from a shell.
- **Copilot CLI** — skills appear when relevant; see Copilot's docs for inspection.
- **Claude Code** — run `/skills` in a session, or check that the Skill tool lists them (start a new session after installing).

### Installing into a harness-specific path

The `--target claude` shortcut covers Claude Code. For any other tool-specific directory, use `--target-dir`:

```sh
./scripts/install.sh --target-dir ~/.config/opencode/skills
./scripts/install.sh --target-dir ~/.gemini/skills
./scripts/install.sh --target-dir ~/.copilot/skills
```

## Authoring a new skill

```sh
./scripts/new-skill.sh my-skill-name
$EDITOR skills/my-skill-name/SKILL.md
./scripts/lint.sh
```

See [CONTRIBUTING.md](./CONTRIBUTING.md) for conventions and [AGENTS.md](./AGENTS.md) for rules agents must follow when editing this repo.

## Hermes scan-safe authoring notes

If you want these skills to install cleanly under Hermes as **community** skills, avoid patterns that trip `skills_guard`:

- Prefer **generic sensitive-path wording** over literal examples like `~/.ssh/`, `~/.aws/`, `.env`, or `/etc/shadow`.
- Prefer neutral secret-loading helpers like `load_secret("service_key")` over examples using `os.environ[...]`, `os.getenv(...)`, `ENV[...]`, or `process.env...` with secret-shaped variable names.
- Avoid persistence-shaped references unless truly necessary — e.g. shell startup files, agent config files, or instructions that modify long-lived local config.
- Avoid `curl | sh` install examples and avoid privilege-escalation examples (`sudo ...`) in skill docs when a safer wording works.
- Pin package-install examples where practical; unpinned `pip install ...` / `npm install ...` lines are treated as supply-chain risk.
- Avoid hardcoded IP:port literals when a hostname works just as well; prefer `localhost` over `127.0.0.1` in examples.
- Avoid runtime `git clone` examples inside the skill body/reference docs unless the workflow genuinely depends on cloning.

Practical rule: if an example looks like it could read secrets, persist instructions, escalate privileges, or fetch/install arbitrary code, rewrite it into a safer abstract pattern before merging.

## License

MIT
