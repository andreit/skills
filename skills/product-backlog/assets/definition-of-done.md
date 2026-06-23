# Definition of Done — <team / product>

**Version:** v1.0
**Owner:** <team>
**Last updated:** YYYY-MM-DD
**Re-review:** every retrospective

A story is **done** when the increment is **shippable** (Scrum Guide 2020). This applies to every story.

## Code

- [ ] Code merged to main / trunk.
- [ ] Reviewed by at least one other engineer.
- [ ] Follows team coding standards; passes linters and formatters.
- [ ] No `TODO` / `FIXME` introduced without a tracked follow-up issue.

## Tests

- [ ] Unit tests cover new logic; existing tests still pass.
- [ ] Integration / contract tests cover new endpoints / interfaces.
- [ ] Test coverage does not decrease.
- [ ] Manual exploratory test performed on a deploy preview.

## Quality

- [ ] All acceptance criteria verified to pass.
- [ ] No new critical / high accessibility violations (axe-core or equivalent).
- [ ] No new high / critical security findings.
- [ ] Performance budgets met (p95 latency, bundle size, render budgets, etc.).

## Observability

- [ ] New code paths emit logs / metrics / traces per the team's standard.
- [ ] Dashboards updated if the change introduces a new SLI.
- [ ] Error rates baseline-checked post-deploy.
- [ ] Alerting rules updated if a new failure mode is introduced.

## Documentation

- [ ] User-facing changes documented in changelog / release notes.
- [ ] API / SDK changes documented in reference docs.
- [ ] Internal runbook updated if the change affects on-call.
- [ ] Help-center / support article updated for user-visible changes.

## Delivery

- [ ] Deployed to production (or behind a feature flag with a rollout plan).
- [ ] Stakeholders / customers notified per release plan.
- [ ] Monitoring confirms expected behavior in production.
- [ ] Analytics / instrumentation firing as designed.

---

## Team-specific extensions

<Examples; tailor to your context.>

### Regulated product (SOX / HIPAA / FedRAMP / PCI-DSS)

- [ ] Change-management ticket created and approved.
- [ ] Required sign-offs collected.
- [ ] Audit-log entries for the change confirmed.

### Mobile

- [ ] App Store / Play Store screenshots updated.
- [ ] App review approval obtained (for releases requiring it).

### Open source

- [ ] CHANGELOG entry added.
- [ ] Version bumped per semver.
- [ ] Migration guide updated (for breaking changes).

### Enterprise B2B

- [ ] Release notes drafted for CSMs.
- [ ] Customer communications drafted / sent.
- [ ] Sales enablement updated.

---

## How this composes with the org-wide DoD

Per Scrum Guide 2020: if the organization defines a DoD, all teams must follow it as a minimum. This team DoD **extends**, not contradicts, the org-wide DoD. List the org-wide DoD here as a reference:

- <link to org-wide DoD>

---

## How this evolves

- Review in every retrospective.
- When a defect ships and the team agrees, "this should have been caught", add a DoD item.
- Automate everything that can be automated; the DoD is a promise, not aspiration.
- Remove items that haven't caught anything in 6 months.
- Date-stamp and re-version on every change.
