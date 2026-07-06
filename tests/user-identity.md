# Tests: user-identity

Prompts the router should use to decide whether to load this skill.

## Should trigger

- "List my open PRs on github."
- "What git email am I committing as?"
- "Which github account is authenticated on this machine?"
- "Am I logged in to gh?"
- "Who am I on this machine?"
- "What's my github handle?"
- "Publish this package under my npm name." (Identity dimension is npm; skill should resolve what it can and hand off.)
- "I want to open a PR in this repo — as which account?"

## Should NOT trigger

- "I think this function has a bug." (First person, but identity is irrelevant.)
- "My code isn't compiling — help me debug it." (No identity dependency.)
- "Help me refactor this file." (Ordinary conversational "me"; no lookup needed.)
- "Log me in to github." (This is an auth flow; belongs to the `github` skill.)
- "Rotate my GitHub token." (Credential mutation; belongs to `github`.)
- "Set my git email to alice@example.com." (Config write; not this skill's job.)
- "What's the GitHub handle of the person who last touched this line?" (Third-party lookup; belongs to `github`.)
- "Add a preferences file with my editor and shell defaults." (User profiling, explicitly out of scope.)
- "I need to know what timezone the CI runner uses." (Not the user's identity.)
