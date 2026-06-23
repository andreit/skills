# Backlog — <product / team>

**Owner:** <PO name>
**Last updated:** YYYY-MM-DD
**Prioritization method:** <RICE | MoSCoW | WSJF | Kano | Value-vs-Effort 2×2>

<Optional: link to references/prioritization.md for the rationale of why this method.>

## Ranked items

<Use the columns that match your method. RICE-shaped table shown below. For MoSCoW, replace `Reach / Impact / Confidence / Effort / Score` with a `Priority` column (Must / Should / Could / Won't).>

| Rank | ID | Item | Reach (q) | Impact | Confidence | Effort (pm) | Score | Status | Rationale | Owner |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | <S-101> | <story title> | <n> | <0.25–3> | <%> | <n> | <auto> | Ready / Refined / In progress / Done | <one line: why this rank> | <PO / lead> |
| 2 | <S-102> | <story title> | … | … | … | … | … | … | … | … |
| 3 | <S-103> | <story title> | … | … | … | … | … | … | … | … |

### MoSCoW variant

| Rank | ID | Item | Priority | Status | Rationale | Owner |
|---|---|---|---|---|---|---|
| 1 | <S-101> | <story title> | Must | Ready | <why> | <name> |
| 2 | <S-102> | <story title> | Must | Ready | <why> | <name> |
| 3 | <S-103> | <story title> | Should | Refined | <why> | <name> |
| 4 | <S-104> | <story title> | Could | Backlog | <why> | <name> |
| 5 | <S-105> | <story title> | Won't (this release) | Backlog | <why> | <name> |

## Items removed / deferred

| Item | Why removed | Where it went |
|---|---|---|
| <name> | <reason> | <next release / killed / archived> |

## Open questions blocking ordering

- [ ] <Question> — owner: <name> — needed by: <date>

## Capacity check

- **Team capacity this sprint:** <n SP or n stories>
- **Top-N that fit:** items #1 through #<n>
- **Backlog over capacity:** the rest (this is expected; backlog should always exceed capacity)

## Notes

- Rationale column is **mandatory** — a rank without rationale is unmaintainable.
- For RICE: keep Confidence ≤ 80% for anything novel; mark Reach `[TBD]` rather than guess.
- For MoSCoW: cap Musts at ~60% of capacity; revisit "Won't (this time)" each release.
- This backlog is re-ranked at least every two sprints.
