# Handoff map

This skill *resolves* who the user is. It does not *act* on their behalf.
As soon as the task moves from "who am I?" to "do something as me", hand
control to the appropriate domain skill.

## Mapping

| Task shape (after identity is resolved) | Hand off to |
|---|---|
| List / read / create / review my issues, PRs, repos, releases, workflow runs, notifications, discussions | `github` |
| Read / send my email; browse my Drive; edit my Docs, Sheets, Slides; my Calendar or Tasks | `google-workspace` |
| My Stripe account, my Stripe customers, my Stripe webhooks | `stripe` |
| My Supabase project, my tables, my RLS policies, my Edge Functions | `supabase` |
| My Vercel deployments, my Next.js project on Vercel | `nextjs` |
| Publish under my npm handle | No dedicated skill yet — hand back to the base agent with the resolved identity. |
| Cloud CLI operations as me (AWS / GCP / Azure) | No dedicated skill yet — hand back to the base agent with the resolved identity and a caution that account IDs / role ARNs may be sensitive. |

## Handoff protocol

1. **State what was resolved.** Report the concrete identifiers, not the pronoun. "You're `andreit` on `github.com`, committing as `Andrei Todorov <568461+andreit@users.noreply.github.com>`." This lets the user catch a wrong-account mistake early.
2. **Confirm the target domain skill.** If the task is `github`-shaped, say so and let the harness route.
3. **Do not re-check inside the domain skill.** The `github` skill has its own `detect.sh` for repo-local state (current remote, current branch, associated PR); that's complementary to the account-level identity this skill provides. They shouldn't fight each other.
4. **On identity mismatch, stop and ask.** If `git config user.email` says one account and `gh api user` says another, do *not* pick one silently. Surface both and ask the user which one applies to this task.

## Non-handoffs

If the task turns out to *not* depend on identity at all — the user was just using "I" or "my" as ordinary English ("I think this is a bug", "my code isn't compiling") — do nothing. Report that no identity resolution was needed and let the base agent continue.
