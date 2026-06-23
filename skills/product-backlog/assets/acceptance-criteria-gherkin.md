# Acceptance criteria — <story title>

<Default: Gherkin behavior + optional checklist for non-functional constraints. See references/acceptance-criteria.md.>

## Feature

```gherkin
Feature: <feature name, one line>
  As a <persona>
  I want <goal>
  So that <benefit>
```

## Happy path

```gherkin
Scenario: <one-line description>
  Given <precondition>
    And <additional precondition (optional)>
  When <action>
  Then <observable outcome>
    And <additional outcome>
```

## Sad path(s)

```gherkin
Scenario: <invalid input / permission denied / network error>
  Given <precondition>
  When <action>
  Then <observable outcome — typically an error state or rejection>
    And <user can recover by …>
```

## Edge cases

```gherkin
Scenario: <boundary / Unicode / very large or small input / simultaneity>
  Given <precondition>
  When <action>
  Then <observable outcome>
```

## Empty / loading / error states (UI-bearing stories)

```gherkin
Scenario: Empty state
  Given the user has no <items> yet
  When they open <view>
  Then they see <empty-state copy>
    And they see a primary CTA <"create your first item">

Scenario: Loading state
  Given the data is loading
  When the user opens <view>
  Then they see a skeleton placeholder (not a blank page)

Scenario: Recoverable error
  Given the service returns 5xx
  When the user opens <view>
  Then they see "Couldn't load — try again"
    And the "Try again" button refetches without a full page reload
```

## Scenario outline (parameterized — optional)

```gherkin
Scenario Outline: <description>
  Given <context with <input>>
  When <action>
  Then <outcome with <expected>>

  Examples:
    | input | expected |
    | a     | x        |
    | b     | y        |
```

## Non-functional checklist

<Items that aren't naturally Gherkin. Tick at done.>

### Performance

- [ ] <Page / endpoint> p95 < <N> ms under <scenario>.
- [ ] No single query exceeds <N> ms.

### Accessibility

- [ ] All form controls have programmatic labels (axe-core: `label` rule).
- [ ] Color contrast ≥ 4.5:1 for normal text, ≥ 3:1 for large text.
- [ ] Keyboard navigation reaches every interactive element in DOM order.
- [ ] Focus indicator visible (≥ 2px on a non-text background).
- [ ] Screen reader announces <key state change>.

### Security

- [ ] Endpoint requires authenticated session.
- [ ] User can only access data they're authorized for (object-level auth).
- [ ] Input validated server-side; client-side validation non-authoritative.
- [ ] Rate-limited at <N req / min / user>.

### Observability

- [ ] Logs include <event names>.
- [ ] Metrics include <SLI names>.
- [ ] Errors raise to <alerting channel>.

### Compliance / privacy

- [ ] PII fields marked in data model.
- [ ] No PII written to logs.
- [ ] Data retention policy applied.
