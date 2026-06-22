# Definition of Ready vs Definition of Done

Two team-level checklists. Both apply to every story. They are distinct, and confusing them is one of the most common Agile mistakes.

| | **Definition of Ready (DoR)** | **Definition of Done (DoD)** |
|---|---|---|
| Question | "Is this story ready to enter a sprint?" | "Is this story actually finished?" |
| When applied | Before sprint planning | Before marking the story complete |
| Owner | PO drafts; team signs off | Team owns; PO confirms |
| Scope | Per story | Team / product-wide |
| Failure mode | Sprint commitment on under-baked work | Hidden tech debt / quality regressions |

A story that fails DoR shouldn't be pulled into a sprint. A story that fails DoD isn't done, even if it "works on my machine."

## Default Definition of Ready

A story is **ready** when the team can commit to delivering it in a sprint with high confidence.

```markdown
## Definition of Ready

- [ ] Story follows the canonical template: As a <persona>, I want <goal>, so that <benefit>.
- [ ] Passes INVEST (Independent, Negotiable, Valuable, Estimable, Small, Testable).
- [ ] Has at least one acceptance criterion, covering the happy path.
- [ ] Has acceptance criteria for at least one sad-path / error / empty state.
- [ ] Persona is named (not "a user") and referenced if a persona library exists.
- [ ] Dependencies on other stories / systems / decisions are listed.
- [ ] Designs (or design intent) are linked or explicitly marked "no design needed".
- [ ] Open questions either resolved or marked with an owner and needed-by date.
- [ ] Story has been refined with the team at least once.
- [ ] Story fits within the team's "too big" threshold (often 8 story points or L).
- [ ] Non-functional requirements (perf / a11y / security) are either covered or N/A.
- [ ] No tasks blocked by a missing decision (escalate before sprint planning).
```

### Customizing DoR per team

- **Regulated product** — add "Compliance review completed" and "Security threat model updated."
- **Hardware / firmware** — add "BOM updated" and "Test fixtures available."
- **Data / ML** — add "Training data available" and "Eval set defined."
- **B2B with deep customer escalations** — add "Beta customer identified and consenting."
- **Brand-new team** — start with a *short* DoR (5 items); add as you learn what bites you.

A 40-item DoR is bureaucracy. Aim for the smallest list that prevents the team's actual past failures.

## Default Definition of Done

A story is **done** when the increment is **shippable** — Scrum Guide 2020.

```markdown
## Definition of Done

### Code
- [ ] Code merged to main / trunk.
- [ ] Reviewed by at least one other engineer.
- [ ] Follows team coding standards / passes linters and formatters.
- [ ] No `TODO` / `FIXME` introduced without a tracked follow-up issue.

### Tests
- [ ] Unit tests for new logic; existing tests still pass.
- [ ] Integration / contract tests cover new endpoints / interfaces.
- [ ] Test coverage does not decrease.
- [ ] Manual exploratory test on a deploy preview.

### Quality
- [ ] All AC verified to pass.
- [ ] No new critical / high accessibility violations (axe-core or equivalent).
- [ ] No new high / critical security findings.
- [ ] Performance budgets met (p95 latency, bundle size, etc.).

### Observability
- [ ] New code paths emit logs / metrics / traces matching the team's standard.
- [ ] Dashboards updated if the change introduces a new SLI.
- [ ] Error rates baseline-checked post-deploy.

### Documentation
- [ ] User-facing changes documented in changelog / release notes.
- [ ] API / SDK changes documented in reference docs.
- [ ] Internal runbook updated if the change affects on-call.
- [ ] Help-center / support article updated if user-visible.

### Delivery
- [ ] Deployed to production (or behind a feature flag with rollout plan).
- [ ] Stakeholders / customers notified per release plan.
- [ ] Monitoring confirms expected behavior in production.
- [ ] Analytics / instrumentation firing as designed.
```

## Customizing DoD per team / product

- **Regulated product (SOX, HIPAA, FedRAMP, PCI-DSS):** add audit-log requirements, change-management ticket, sign-offs.
- **Mobile:** add App Store / Play Store screenshots + review-team approval.
- **Open-source:** add CHANGELOG entry, version bump (semver), migration guide.
- **Enterprise B2B:** add release notes for CSMs, customer comms drafted.

## DoD vs AC

| | **Acceptance criteria (AC)** | **Definition of Done (DoD)** |
|---|---|---|
| Granularity | Per story | Per team / product |
| Authors | PO writes | Team writes |
| Variability | Each story has different AC | Same DoD applies to every story |
| Example | "Empty state shows 'Add your first store' CTA" | "Tests pass; deployed; observability hooks present" |

**Both must pass for a story to be done.** A story whose AC pass but whose code wasn't reviewed is not done. A story that was code-reviewed and deployed but whose AC fail is also not done.

## How the DoR and DoD evolve

- Review the DoR and DoD in **every retrospective**.
- When a story slips because of something that *should* have been caught, ask: "Was this a DoR miss or a DoD miss?" Then add a checklist item to the relevant document.
- **Remove items** that have never caught anything. A 40-item DoD is a smell.
- Date-stamp the document and re-version it (`v1.3`, `Last updated: YYYY-MM-DD`).
- New team members should be onboarded to the current DoR / DoD on day one.

## Org-wide vs team-specific

Per the Scrum Guide 2020:

> If the Definition of Done for an increment is part of the standards of the organization, all Scrum Teams must follow it as a minimum. If it is not an organizational standard, the Scrum Team must create a Definition of Done appropriate for the product.

In practice: orgs define a **minimum** DoD (security, compliance, observability); teams **extend** it for their product. The two layers should compose, not contradict.

## Common anti-patterns

- ❌ **Confusing AC and DoD.** Putting "code reviewed" in story AC, or putting feature-specific behavior in DoD.
- ❌ **DoR as a gate the PO weaponizes.** DoR is a shared bar, not a PO veto. Negotiate, don't dictate.
- ❌ **"Done done" / "really done" / "done-ish".** If the team needs adjectives for done, the DoD is broken. Fix it.
- ❌ **DoD that nobody verifies.** Add automated checks for everything in the DoD that can be automated.
- ❌ **DoR with 30 items.** Items that have never prevented a bad story are noise. Cut.
- ❌ **Per-story DoDs.** That's just AC. The DoD applies to all stories.
