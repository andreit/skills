# agent-skills

A personal, shareable library of agentic skills in the [Agent Skills](https://agentskills.io) open standard (`SKILL.md` format).

Compatible with any CLI harness that honors the [`.agents/skills/`](https://agentskills.io) interoperability path, including:

- [OpenCode](https://opencode.ai/docs/skills)
- [Gemini CLI](https://geminicli.com/docs/cli/skills/)
- [GitHub Copilot CLI](https://docs.github.com/en/copilot/concepts/agents/about-agent-skills) (also Copilot cloud agent and VS Code agent mode)

No per-harness adapters needed — the format and discovery path are shared.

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
tests/              # eval prompts per skill
```

## Quickstart

```sh
git clone https://github.com/<you>/agent-skills.git
cd agent-skills
./scripts/install.sh                  # symlinks every skill into ~/.agents/skills
./scripts/install.sh --scope project  # symlinks into ./.agents/skills instead
```

Verify in your harness:

- **OpenCode** — skills appear in the `skill` tool's `<available_skills>` list.
- **Gemini CLI** — run `/skills list` inside a session, or `gemini skills list` from a shell.
- **Copilot CLI** — skills appear when relevant; see Copilot's docs for inspection.

### Installing into a harness-specific path

If you'd rather scope skills to one tool (e.g. only OpenCode), use `--target-dir`:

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
