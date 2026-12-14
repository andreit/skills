# Large PRs

A PR is large when it changes more than about 800 lines or 25 files. Don't try to explain every line.

1. **Say so up front.** Open with one line: how big it is and that the explanation covers the core change, the "spine".
2. **Get the overview without the diff.** Run `scripts/gather.sh --no-diff <pr>` and work from the `files` table and commits.
3. **Set aside the noise.** Rows with role `generated` are almost always noise; `tests` and `docs` rows come last. Skip, and list later:
   - lock files and dependency manifests that only change versions
   - generated code, build output, vendored code
   - snapshot and fixture files
   - pure renames, moves, and formatting-only changes (a commit message saying so, or equal added and removed counts with no logic change)
4. **Find the spine.** The files the rest depends on: schema and migrations, types and interfaces, public APIs, then the core logic that uses them. Commit messages often show the order the author built it in.
5. **Read just those diffs.** For a PR: `gh pr diff <pr>` and read the spine files' sections. For a local branch: `git diff <base>...HEAD -- <path>`.
6. **Explain the spine** using the normal output format.
7. **End with a "Skipped" list** after the walkthrough: each skipped file or group, and why (generated, lock file, formatting). Offer to explain any of them.
