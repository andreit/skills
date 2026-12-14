# Output format

Use these sections in this order. Omit a section only where noted.

## The short version

Two or three sentences: the problem, the change, the outcome. No jargon.

## Before / after

The core behaviour change at a glance: 4–10 lines of simplified pseudo-code in a `diff` block, not a literal hunk. Mark removed lines `-` and added lines `+`, and keep a few unchanged lines for context. Put a short note (10 words at most) and the walkthrough step that builds it on each changed line:

```diff
  delay = retry.delay(count)
- return min(limit, delay)                   # every client waits the same
+ if jitter: delay = random() * delay        # spreads retries out (step 1)
  return min(limit, delay)                   # cap now applies after jitter
+ defaults.jitter = undefined                # off unless you opt in (step 2)
```

Omit it when the PR changes no behaviour (docs only, dependency bumps, formatting). A line no step builds gets a note but no step number.

## Background you need

Only the concepts this PR relies on, one or two sentences each. Cover this codebase's ideas and any framework or language idioms the reader may not know. Skip general programming. Add an everyday analogy only when it makes the idea land faster. Skip anything the walkthrough doesn't use.

## Walkthrough

One numbered step per idea, 3–7 steps. For each:

- **A title naming the purpose**, not the file ("Store the retry count", not "Update models.py").
- What changed, in plain words, then why it was needed.
- Where: `path:line` references so the reader can follow along.
- A tiny before/after snippet only when words aren't enough.

Put drive-by changes (formatting, renames, dependency bumps) in one final "Also in this PR" line.

## What to watch

- Behaviour changes users or callers will notice.
- Migrations, data changes, and anything hard to undo.
- Config, environment, or deploy-order changes.
- Anything the code does that the description doesn't mention, or the reverse.
- Failing or pending CI checks from the `checks` section.

Write "Nothing notable" if empty. Don't pad it.

## Words used

A short glossary of terms introduced above. Omit if there are none.

## Questions to ask before approving

Up to five. Each is factual and specific, names where it comes from (`path:line` or the description), and says what answer would settle it. Examples of the right kind:

- The description says retries are capped at 3, but `worker.py:88` loops until success. Which is intended?
- The migration in `0042_add_index.sql` has no down step. Is rollback handled elsewhere?
- `config.yaml:12` changes the default timeout from 30s to 5s, and the description doesn't mention it. Was that intentional?

Not the right kind: style preferences, "consider adding tests", "could be cleaner". Omit the section if there's nothing to ask.

## Writing rules

- Define every term on first use. A term that needs a paragraph belongs in Background.
- Short sentences. No filler, no praise, no emoji.
- Gaps are `[unclear: what would resolve it]`, never guesses.
