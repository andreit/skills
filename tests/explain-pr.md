# Tests: explain-pr

Prompts the router should use to decide whether to load this skill.

## Should trigger

- "Explain PR 482 before I approve it."
- "Walk me through this PR: https://github.com/acme/api/pull/77"
- "What does this branch change? I don't know this part of the codebase."
- "Help me understand #91, it's in Rust and I don't write Rust."
- "Take me through PR 12 one step at a time, show me the code as we go."
- "Can you break down what this pull request is doing and what I should check?"

## Should NOT trigger

- "Review PR 482 for bugs." (Review, not explanation: code-review tool.)
- "Approve and merge PR 482." (Action on a PR: `github`.)
- "Leave a comment on PR 12 asking about the migration." (Action on a PR: `github`.)
- "Write a description for this PR." (Authoring, not explaining.)
- "Explain what this function does." (No PR or branch diff.)
- "What is a pull request?" (General question.)
