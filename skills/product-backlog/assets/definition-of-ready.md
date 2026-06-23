# Definition of Ready — <team / product>

**Version:** v1.0
**Owner:** <team>
**Last updated:** YYYY-MM-DD
**Re-review:** every retrospective

A story is **ready** when the team can commit to delivering it in a sprint with high confidence.

## Story shape

- [ ] Follows the canonical template: As a <persona>, I want <goal>, so that <benefit>.
- [ ] Title is verb + object, 5–8 words.
- [ ] Persona is named (not "a user") and matches the team's persona library.

## INVEST

- [ ] **I**ndependent — can ship without other stories (or dependencies explicitly listed).
- [ ] **N**egotiable — room left for design / implementation discussion.
- [ ] **V**aluable — delivers visible user / business value.
- [ ] **E**stimable — devs have enough context to size it.
- [ ] **S**mall — fits in one sprint comfortably.
- [ ] **T**estable — AC pass / fail unambiguously.

## Acceptance criteria

- [ ] At least one happy-path AC.
- [ ] At least one sad-path / error / empty-state AC.
- [ ] At least one edge case AC.
- [ ] AC describe behavior, not implementation.

## Dependencies and decisions

- [ ] Dependencies on other stories / systems / vendors listed.
- [ ] Blocking dependencies escalated and being worked.
- [ ] No tasks blocked by a missing decision (escalated before sprint planning).

## Design and references

- [ ] Designs (or design intent) linked — or explicitly marked "no design needed".
- [ ] Persona reference linked.
- [ ] Related stories / epics / PRDs linked.

## Open questions

- [ ] All open questions either resolved or have an owner + needed-by date.

## Non-functional coverage

- [ ] Performance constraints stated (or N/A).
- [ ] Accessibility constraints stated (or N/A).
- [ ] Security / privacy considerations stated (or N/A).
- [ ] Compliance considerations stated (or N/A).

## Team alignment

- [ ] Refined with the team at least once.
- [ ] Within the team's "too big" threshold (often ≤ 8 SP or ≤ L). If not, split.
- [ ] PO available to answer questions during the sprint.

---

## Team-specific extensions

<Add only items that have prevented a real failure in the last 6 months. Cap the list — a 40-item DoR is bureaucracy.>

- [ ] <e.g. "Compliance review completed" — for regulated products.>
- [ ] <e.g. "Beta customer identified" — for B2B with deep customer escalations.>
- [ ] <e.g. "Eval set defined" — for ML / data work.>
- [ ] <e.g. "BOM updated" — for hardware / firmware work.>

---

## How this evolves

- Review in every retrospective.
- Add an item only when a missing one caused a real sprint failure.
- Remove items that haven't caught anything in 6 months.
- Date-stamp and re-version on every change.
