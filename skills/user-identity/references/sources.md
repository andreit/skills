# Identity sources

One row per source. Only sources that this skill's `scripts/whoami.sh` knows
how to query today. Anything else is out of scope — hand off to a domain
skill or ask the user.

| Source | Answers | Cost | Failure mode | If unresolved |
|---|---|---|---|---|
| **OS user** | `os.user`, `os.home`, `os.uid` — who is logged into the machine right now | Local, sub-millisecond | `os.user.status=unresolved` (rare — sandbox with no `whoami`), `os.home.status=unset` (no `HOME` var), `os.uid.status=not_installed` (no `id` binary) | Ask the user which local account they're operating as, or accept that the OS layer is unknown. |
| **Git author** | `git.name`, `git.email` — the identity every commit made from this machine will be attributed to | Local, sub-millisecond | `git.status=not_installed` (no `git` on PATH), `git.name.status=unset` / `git.email.status=unset` (git installed but neither global nor repo-local config sets it) | Ask the user for the name and email they want on commits. Do not fabricate. |
| **GitHub** | `github.login`, `github.host` — the account the `gh` CLI is currently authenticated as, and the host it targets (`github.com`, a GHES hostname, or a `*.ghe.com` residency host) | Network — one round-trip to `api.github.com` (or the enterprise host) via `gh api user` | `github.status=not_installed` (no `gh`), `github.status=not_authenticated` (installed but no active login), `github.login.status=unresolved` (auth OK but the API call failed — usually a network or rate-limit issue) | Hand the login step to the `github` skill; do not attempt an auth flow from this skill. |

## Design rules

1. **Local before network.** OS and git are always cheap. GitHub costs a round-trip and, on some plans, counts against rate limits. Run only the source the current task needs.
2. **One source per dimension.** If the task needs a GitHub handle, don't also query git and OS. If it needs a git email, don't call `gh`.
3. **Status lines, not exit codes.** Every source that fails prints a `<source>.status=<reason>` line and the script still exits 0 for the batch. The caller reads structured output; it never has to interpret exit codes for individual dimensions.
4. **No secret values, ever.** The script prints identifiers (login, name, email, uid) that the user themselves would recognize. It never prints tokens, session cookies, keys, or scopes. If you need a token to *do* something with it, that belongs in the relevant domain skill, not here.
5. **Session-scoped cache.** Once resolved, the answer holds for the session unless the user explicitly switches accounts, `gh auth switch`es, or edits `git config`. Don't re-query on every message.
6. **Do not "helpfully" auto-fix.** If `git config user.email` is unset, this skill reports it unset and hands the fix to the user or to a git-focused workflow. It does not silently set config values.

## What this skill deliberately does *not* query

The following are all legitimate identity dimensions, but they're either scan-safety sensitive, cost real money, or are better answered by a domain skill that owns the fuller workflow:

- **Cloud CLIs** (AWS, GCP, Azure). Their `whoami`-equivalent commands are network round-trips that can be billed, they surface account IDs and role ARNs that some users treat as sensitive, and any real cloud task will pull in the domain skill anyway.
- **Package registries** (`npm whoami`, `pnpm whoami`, `cargo login` state). Useful for publish workflows, but the publish workflow itself owns the check.
- **SSH agent** (`ssh-add -l`). Useful for "which key am I about to authenticate with", but again, the SSH-based workflow (deploy, git push over ssh, remote login) is where that check belongs.
- **Editor / shell / dotfile preferences.** That's user *profiling*, not user *identity*. Out of scope.

If a future need justifies adding one of these, extend `scripts/whoami.sh` with a new subcommand and add a row to the table above.
