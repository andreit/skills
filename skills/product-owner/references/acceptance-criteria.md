# Acceptance criteria

Acceptance criteria (AC) are how the team knows a story is **done**. They describe *behavior*, never implementation. They are the **Confirmation** in Cohn's 3 C's (Card / Conversation / Confirmation).

## Default: Gherkin (`Given / When / Then`)

Gherkin is a behavior-driven syntax that maps cleanly to test cases. It is the safe default for any user-facing story.

```gherkin
Feature: Filter staffing report by date range

  Scenario: Default range shows the current week
    Given I am a district manager viewing the staffing report
    When the page loads
    Then the date range is set to Monday-to-Sunday of the current week
      And the report shows hours allocated within that range

  Scenario: Custom range narrows the report
    Given I am viewing the staffing report
    When I set the date range to "2026-06-01" through "2026-06-07"
    Then the report shows only hours allocated in that window
      And the range pill at the top reads "Jun 1 – Jun 7"

  Scenario: Invalid range is rejected
    Given I am viewing the staffing report
    When I set the end date earlier than the start date
    Then the report does not refresh
      And I see the message "End date must be on or after the start date"
```

**Anatomy of a Gherkin scenario:**

- **Given** — the precondition / context the scenario starts in. Always observable.
- **When** — the user / system action that triggers behavior. Exactly one.
- **Then** — the observable outcome. Can chain with **And**.
- **And** — repeats the previous keyword (`Given/When/Then`).
- **But** — a `Then` with a negative tone (rare; use `And` mostly).

### Scenario outlines (parameterized)

When the same scenario should be tested across many inputs:

```gherkin
Scenario Outline: Currency formatting
  Given my locale is "<locale>"
  When I view a price of 1234.50
  Then it is displayed as "<formatted>"

  Examples:
    | locale  | formatted |
    | en-US   | $1,234.50 |
    | en-GB   | £1,234.50 |
    | fr-FR   | 1 234,50 € |
    | ja-JP   | ¥1,235    |
```

## Always cover three classes of scenario

1. **Happy path** — the most common, intended use.
2. **Sad path** — predictable failures (invalid input, network error, permission denied, empty state).
3. **Edge cases** — boundaries (0, 1, max), Unicode, very large / very small inputs, simultaneity.

A story with only a happy path is incomplete. Engineering will (rightly) push it back.

## Checklist-style AC (for non-behavioral constraints)

Some AC are not user-flow-shaped. For those, use a numbered or bulleted checklist:

```markdown
## Acceptance criteria — non-functional

- [ ] Page meets WCAG 2.2 AA (axe-core 0 violations on the new view).
- [ ] First Contentful Paint p95 < 1.5 s on a mid-tier mobile device, 4G.
- [ ] All filter changes update the URL so the view is shareable.
- [ ] No PII is logged when the date filter is applied.
- [ ] The new endpoint is documented in the OpenAPI spec.
```

You can mix Gherkin and checklist AC in the same story — Gherkin for behavior, checklist for constraints. Be explicit about which is which.

## AC patterns by domain

### Performance

```gherkin
Scenario: Report loads within budget at scale
  Given the database contains 1,000,000 orders
  When a district manager opens the staffing report
  Then the response p95 is below 500 ms
    And no single query exceeds 100 ms
```

(Backed by a load test in CI. The AC drives the test.)

### Accessibility

```markdown
- [ ] All form controls have programmatic labels (axe-core: `label`).
- [ ] Color contrast ≥ 4.5:1 for normal text, ≥ 3:1 for large text.
- [ ] Keyboard navigation reaches every interactive element in DOM order.
- [ ] Focus is visible at 2px ≥ on a non-text background.
- [ ] Screen-reader announces "Filter applied: Jun 1 – Jun 7" after filter change.
```

### Security

```markdown
- [ ] Endpoint requires authenticated session.
- [ ] User can only request reports for stores in their assigned district.
- [ ] Rate-limited at 60 req/min per user.
- [ ] Input is validated server-side; client-side validation is non-authoritative.
- [ ] Date inputs cannot trigger arbitrary SQL (parameterized queries).
```

### Empty / error / loading states

Always specify all three. "What does the user see when there's no data, when it's loading, and when it errors?"

```gherkin
Scenario: Empty state for a new district
  Given the district has no stores yet
  When I open the staffing report
  Then I see the message "No stores in this district yet"
    And I see a primary CTA "Add your first store"

Scenario: Loading state shows skeleton
  Given the report is loading
  Then I see a skeleton placeholder, not a blank page

Scenario: Server error shows recoverable message
  Given the report service returns 500
  Then I see "Couldn't load the report — try again"
    And the "Try again" button refetches without a page reload
```

## AC vs Definition of Done

| | **Acceptance criteria** | **Definition of Done** |
|---|---|---|
| Scope | **Per story** | **Per team / product** |
| Question | "What must this story prove?" | "What must every story prove?" |
| Examples | "Range pill shows selected dates", "Empty state CTA" | "Tests pass", "Code reviewed", "Deployed to staging" |
| Owner | PO writes; team negotiates | Team writes; PO confirms |

A story is **done** when it satisfies its **AC** *and* the team's **DoD**. Both apply. See `definitions.md`.

## Common AC anti-patterns

- ❌ **Imperative / wishful** — "Should be fast" → unmeasurable. Replace with a number.
- ❌ **Implementation in AC** — "Use Redis cache" → not the PO's call. Rewrite as a perf budget.
- ❌ **Negative AC only** — "Should not crash" → useless. State what should happen.
- ❌ **Single happy path** — see above; always cover sad + edge.
- ❌ **One mega-scenario with 20 `And`s** — split into focused scenarios.
- ❌ **AC that duplicates the story sentence** — "Then the user can filter the report" → already in the story; the AC must add detail.

## When to skip Gherkin

Gherkin is overkill for trivially simple stories (e.g. "fix the typo on the login page"). For those, a one-line AC is fine:

> AC: The login button reads "Sign in" instead of "Singn in".

The rule: **the AC must be sharper than the story title.** If it isn't, you don't need it.

## How many AC per story?

Typically **2–7 scenarios**. Fewer and you've probably under-specified; more and the story is too big and should be split (see `splitting.md`).
