# <Story title — verb + object, 5–8 words>

**As a** <persona>, **I want** <goal>, **so that** <benefit>.

## Acceptance criteria

<Default to Gherkin. Cover happy + sad + edge.>

```gherkin
Scenario: <happy path one-liner>
  Given <precondition>
  When <action>
  Then <observable outcome>
    And <additional outcome>

Scenario: <sad path one-liner>
  Given <precondition>
  When <action>
  Then <observable outcome>

Scenario: <edge case one-liner>
  Given <precondition>
  When <action>
  Then <observable outcome>
```

### Non-functional constraints (if any)

- [ ] <e.g. WCAG 2.2 AA on the new view (axe-core: 0 violations).>
- [ ] <e.g. p95 latency < 500 ms for the main endpoint.>

## Notes

- **Persona reference:** <link or 1-line context>
- **Why this matters now:** <1 line>
- **What's negotiable:** <things the team can decide freely>
- **What's fixed:** <hard constraints — compliance, brand, integration contract>

## Dependencies

- <Story / system / decision this story depends on. Mark BLOCKING if unmet.>

## Open questions

- [ ] <Question> — owner: <name> — needed by: <when>

## Links

- Designs: <link>
- Related stories: <link>
- Epic: <link>
- Prior conversation: <link>

## Definition of Ready

<Tick before sprint planning. See references/definitions.md.>

- [ ] Passes INVEST.
- [ ] Persona named.
- [ ] AC cover happy + sad + edge.
- [ ] Dependencies listed.
- [ ] Designs linked or marked "no design needed".
- [ ] Open questions have owners.
- [ ] Refined with team at least once.
