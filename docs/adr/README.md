# Architecture decision records

An architecture decision record (ADR) explains one decision about this package: the problem, the choice, the alternatives and the consequences.
It tells later contributors why the code is the way it is.

## Rules

### When to write an ADR

- **Write one for decisions with long-lasting consequences.** In this package, these are for example the data that a symbol gets, the way a set is built, or the names and parameters that every track schematic uses. Not every technical choice needs an ADR.
- **Write it while you decide, not afterwards.** An ADR that is written long after the decision tends to justify the result instead of explaining it.

ADR-0000 to ADR-0013 are an exception.
They were reconstructed in December 2026 from the history of the package.
Where a reason is not on record, they say so.

### Files

- **Keep ADRs in this directory**, next to the code that they describe. Elsewhere they are hard to find and soon out of date.
- **Number the files in sequence**, with four digits and a short title: `0001-separate-model-and-symbols.md`, `0002-positions-are-anchors.md`. A number is never used twice.
- **Name only alternatives that were really considered**, with the reason that was given at the time. If there are none on record, say so. Do not make up any.
- **One file holds one decision** and follows the [template](#template).

### Status

| Status | Meaning |
|---|---|
| Proposed | The decision is under discussion, and the ADR can still change. |
| Accepted | The decision applies. |
| Deprecated | The decision no longer applies, and no other one replaces it. |
| Superseded by ADR-XXXX | The named ADR replaces the decision. |

**Never delete or change an accepted ADR.**
If a decision changes, write a new ADR that supersedes the old one.
In the old ADR, change only the status.

### Diagrams

- **Add a diagram to every ADR.** Without one, the reader has to imagine the whole system. Even a simple picture of before and after helps a lot.
- **Keep the diagram with the ADR**, either as a Mermaid code block in the file or as a draw.io XML file in this directory that the ADR links to.

## Template

```markdown
# ADR-[NUMBER]: [Short title]

**Status:** Proposed | Accepted | Deprecated | Superseded by ADR-XXXX

## Context
[What is the problem or situation requiring a decision?
What forces are at play — technical, team, cost, compliance?]

## Decision
[The chosen option, stated clearly in 1–3 sentences.]

## Alternatives considered
- **[Option A]** — [Why it was rejected]
- **[Option B]** — [Why it was rejected]

## Consequences
**Positive:**
- [Benefit 1]
- [Benefit 2]

**Negative / trade-offs:**
- [Trade-off 1]
- [Trade-off 2]

## Diagram
[Link to or embed the architecture diagram showing the system
after this decision is applied.]
```
