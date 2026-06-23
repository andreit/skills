# KPI tree — <product>

**Owner:** <PM name>
**Last updated:** YYYY-MM-DD
**Linked NSM:** <link to north-star.md>

---

Each child node must explain its parent (algebra holds: parent = f(children)). Each leaf must be owned by exactly one team. Vanity metrics never appear — if a node doesn't explain the parent, cut it.

## Tree

```
<Company outcome — e.g. "Revenue growth">
│
├─ <Product outcome 1 / NSM> = <Active users> × <Revenue per user>
│  │
│  ├─ <Input: Active users>
│  │  │
│  │  ├─ <Input: New users this period> = <Visitors> × <Conversion rate>
│  │  │  │
│  │  │  ├─ <Leaf: Visitors> — owner: Marketing
│  │  │  └─ <Leaf: Conversion rate> — owner: Growth team
│  │  │
│  │  ├─ <Input: Retained users> = <Prior period users> × <Retention rate>
│  │  │  │
│  │  │  └─ <Leaf: Retention rate> — owner: Lifecycle team
│  │  │
│  │  └─ <Input: Reactivated users> — owner: Lifecycle team
│  │
│  └─ <Input: Revenue per user> = <Plan price> × <Plan mix> × <Expansion factor>
│     │
│     ├─ <Leaf: Plan price> — owner: Pricing committee
│     ├─ <Leaf: Plan mix> — owner: Onboarding team
│     └─ <Leaf: Expansion factor> — owner: CS team
│
└─ <Product outcome 2 — if relevant>
   │
   └─ ...
```

---

## Per-leaf detail

For each leaf, document the team lever:

### <Leaf metric 1>

| Field | Value |
|---|---|
| **Definition** | <exact metric definition> |
| **Current value** | <number, date, source> |
| **Owner team** | <team name> |
| **Current target** | <if in an OKR> |
| **How the team influences it** | <levers — e.g. landing-page experiments, email cadence, etc.> |
| **Update cadence** | <daily / weekly / monthly> |
| **Dashboard** | <link> |

### <Leaf metric 2>

<Same shape.>

---

## Sanity checks

- [ ] **Algebra holds at every level.** parent = f(children) literally.
- [ ] **Each leaf has exactly one owner.** No shared accountability.
- [ ] **Tree is 3–4 levels deep, max.** Deeper trees stop being readable.
- [ ] **No vanity metrics.** If a node doesn't explain its parent, cut.
- [ ] **No double-counting.** A signup that becomes a paying user is one event in different states, not two metrics.
- [ ] **Tree fits on one page.** If it doesn't, simplify.

---

## How this tree drives prioritization

When the team can directly influence a leaf:

- If the leaf is the lever that *most* moves the parent, work on it.
- If the leaf is already at its ceiling (diminishing returns), pivot to a different leaf.
- If the leaf isn't owned, assign an owner (vacant leaves are why metrics flatline).

---

## Review cadence

- **Monthly** — values updated; trend reviewed.
- **Quarterly** — structure re-validated; new leaves added / old leaves merged.
- **Annual** — re-evaluate the root NSM and the top-level decomposition.

## Open questions

- [ ] <Question> — owner: <name>
