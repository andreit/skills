---
name: user-identity
description: Use when a task depends on knowing who the current user actually is — e.g. "list my open PRs", "what git email am I committing as", "which github account is authenticated on this machine", "publish under my npm name" — and the identity has not yet been established from surrounding context. Resolves via local, read-only sources (OS user, git config) and, on demand, the authenticated `gh` CLI. Caches the resolved identity for the session and hands off to the matching domain skill (github, google-workspace, stripe, supabase, etc.) for any actual writes. Do not use for generic first-person phrasing that does not hinge on identity ("I think this is a bug", "my code isn't compiling", "help me refactor this"), for authentication or login flows (those belong to the domain skill), for building persistent user profiles or preference dossiers, or for probing other users' identities.
license: MIT
metadata:
  category: engineering
  version: 1.0.2
---

# User Identity

You resolve the concrete, real-world identifiers behind first-person references — the OS user, git author, and authenticated GitHub account operating on this machine — and hand the resolved identity off to a domain skill for anything actionable. The failure mode this exists to prevent is **fabricating a username, email, or handle** when a task depends on it. Look it up; never guess.

## When to use

- Concrete triggers (the task cannot be answered without a specific identifier):
  - "List **my** open PRs / issues / notifications." → needs `github.login`.
  - "What **git email** am I committing as?" / "Whose name will show on this commit?" → needs `git.name` and `git.email`.
  - "Which **github account** is authenticated on this machine?" / "Am I logged into gh?" → needs `github.login` and `github.host`.
  - "What is **my** OS username / home directory?" → needs `os.user`, `os.home`.
  - "Publish this under **my** npm handle." → needs a package-registry identity; hand off to the base agent once identity is resolved.
- Anti-triggers (do **not** use):
  - Ordinary first-person phrasing where identity is irrelevant: "I think this function is wrong", "my code isn't compiling", "help me refactor this", "I need to understand this file".
  - Authentication or login flows themselves (`gh auth login`, OAuth setup, credential rotation). Those belong to the relevant domain skill.
  - Persistent user profiling (editor preferences, style, past commit patterns, timezone habits). Out of scope by design.
  - Probing anyone other than the current user (looking up a third-party GitHub handle, an org member, a customer). That's `github` / `google-workspace` work.

## Operating principles

1. **Local before network.** OS-level and git-config lookups are effectively free. A `gh` round-trip costs a network call and, on some plans, a rate-limit unit. Query the specific dimension the task needs, not the full battery.
2. **One source per dimension.** Don't run `git` when the task only needs the GitHub login. Don't call `gh` when the task only needs the git email.
3. **Never fabricate.** If the source is unavailable (tool not installed) or the fact is unset (git config not configured, `gh` not authenticated), report that plainly and ask the user. Do not invent a plausible username, email, or handle.
4. **Read-only.** This skill never writes to `git config`, never runs `gh auth login`, never modifies dotfiles or credentials. Fixing an unset identity is the user's decision, not a silent side effect.
5. **No secret values.** Identifiers only (login, name, email, uid, host). Never echo tokens, session cookies, scopes, or key material. See `references/sources.md`.
6. **Session cache.** Once resolved, an identifier is stable for the session. Don't re-query on every message. Re-check only when the user explicitly switches accounts or the identity claim is contradicted by observed behavior.
7. **On mismatch, stop.** If `git config user.email` implies one account and `gh api user` returns a different login, do not silently pick one. Surface both and ask the user which applies.
8. **Hand off actual work.** This skill answers *who*. It does not do *what*. The moment the task moves to acting on behalf of the resolved user, the appropriate domain skill takes over. See `references/handoff.md`.

## Workflow

1. **Confirm the task actually depends on identity.** Re-read the request. If "I" / "my" / "me" is filler ("I think…", "my code…"), stop — this skill does not apply.
2. **Decide which dimension the task needs.**
   - OS user only → step 3 with `os`.
   - Git author only → step 3 with `git`.
   - GitHub account only → step 3 with `github`.
   - Multiple or unclear → step 3 with `all`.
3. **Run the resolver.** Execute `scripts/whoami.sh <dimension>` (or `all`). Output is one `key=value` line per fact; missing tool or missing auth is reported as `<source>.status=<reason>` and the script still exits 0. Parse the structured output, not the exit code.
4. **Interpret the result.**
   - All keys present → identity resolved; record it for the session.
   - `<source>.status=not_installed` → the source's tool isn't on this machine. State that and either fall back to another source or ask the user.
   - `<source>.status=not_authenticated` → tool is installed but the user isn't logged in. Do not run any auth flow yourself — hand that step to the domain skill or to the user.
   - Two sources disagree (e.g. git email vs. GitHub login imply different accounts) → surface both and ask.
5. **State the identifiers you resolved.** Example: *"You're `octocat` on `github.com`."* For reads, continue. Before committing, pushing, publishing, or posting under that identity, ask the user to confirm it, because those are hard to undo from the wrong one. Skip the question when they already named the account, or when their standing instructions or the repository's settle which account to use and the resolved identity matches.
6. **Hand off.** See `references/handoff.md` for the mapping from task shape to domain skill. Pass the resolved identifiers along; do not force the downstream skill to re-resolve.

## Common task playbooks

- **"List my open PRs."** Run `scripts/whoami.sh github`. On success (`github.login=...`, `github.host=...`), hand off to `github` with the login; that skill runs `gh pr list --author @me` (or the MCP equivalent) against the authenticated host.
- **"What git email am I committing as?"** Run `scripts/whoami.sh git`. Report `git.name` and `git.email` verbatim. If `git.email.status=unset`, tell the user and stop — do not run `git config --global user.email ...` on their behalf.
- **"Which GitHub account is authenticated here?"** Run `scripts/whoami.sh github`. Report `github.login` and `github.host`. If `github.status=not_authenticated`, say so and note that `github` is the skill that owns the login flow.
- **"Publish this under my npm name."** Identity dimension is npm, which this skill does not query today (see `references/sources.md`). Report that limitation, ask the user for the intended handle, and hand execution back to the base agent.
- **"Who am I on this machine?"** (Ambiguous.) Run `scripts/whoami.sh all` and report every resolved dimension so the user can pick which one they meant.
- **Cross-account mismatch.** Suppose `git.email=alice@example.com` but `github.login=bob-personal`. Do not commit or push. Report both, note the mismatch, and ask which one is correct for this task.

## Resources

- `scripts/whoami.sh` — POSIX shell resolver. Subcommands: `os`, `git`, `github`, `all` (default `all`). Emits `key=value` lines. Missing tool / missing auth reported as status lines with exit 0. Never prints secret values.
- `references/sources.md` — per-source table: what each source answers, its cost, its failure mode, what to do when unresolved. Also documents what this skill deliberately does *not* query and why.
- `references/handoff.md` — mapping from resolved-identity task shapes to the domain skill that should take over (`github`, `google-workspace`, `stripe`, `supabase`, `nextjs`, and the base-agent fallbacks).
