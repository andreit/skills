# Guided mode

Use only when the user asks for pacing ("step by step", "one step at a time"). A plain "walk me through" gets the normal one-shot output. The content is the same as `output-format.md`; only the pacing changes. The reader moves one step at a time and sees the code for each step.

## Turn 1: the map

- "The short version", "Before / after", and "Background you need".
- The plan: numbered step titles, each with its files and `+added −removed` counts.
- One line on how to move: "Say **next**, **deeper**, or ask about anything. Say **all** to get the rest at once."

Stop there.

## One turn per step

- `Step N / total: <title>`.
- What changed and why, in plain words, as in the normal walkthrough.
- The real diff hunks for this step's files, in `diff` blocks, each headed by `path:line`. Cut unchanged lines down to the 2–3 around each change and write `… N unchanged lines` in their place. If a step's hunks run past about 60 lines, show the most important one and give `path:line` pointers for the rest.
- New terms this step uses, defined in one line each.
- End with the same "next / deeper / ask" line.

## Replies

- **next**: the next step.
- **deeper**: the same step in more detail: read around the change in the file, trace a caller, or explain an idiom. Then offer "next" again.
- **A question**: answer it at the level it was asked, then offer "next".
- **all**: write the remaining steps in the normal format.

## Final turn

After the last step: "Also in this PR", "Skipped" (large PRs), "What to watch", "Words used", and "Questions to ask before approving", as in `output-format.md`.
