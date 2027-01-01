# ADR-0005: Distinguish preferred and alternative legs

**Status:** Accepted

## Context
A turnout can have a normal position, which it is set to by default.
Some styles of track schematics show this position, so a symbol needs it to draw the turnout.
The tracks from which the package finds the turnout do not say which position it is.

## Decision
The legs of a turnout have roles: the preferred leg is the one to which the turnout is set in its normal position, the other one is the alternative leg.
A three-way turnout has two alternative legs, and a slip has a preferred and an alternative leg on each side.
The parameter `preferred`, which names tracks, decides first, then the geometry, where the leg that runs straight through is preferred, and last the order of drawing, where the first leg is preferred.

## Alternatives considered
- **A parameter `alternative` that names the other legs** — This was the first plan. `preferred` names the leg to which the turnout is set, and for a three-way turnout one track is enough.
- **Both diverging legs of a three-way turnout as preferred** — A turnout has only one normal position, so naming both is an error.

## Consequences
**Positive:**
- Most turnouts need no further information.
- The roles are the same for every symbol.

**Negative / trade-offs:**
- Without `preferred`, the picture can show a normal position that nobody stated.
- If the geometry does not decide, the order in which the tracks are drawn changes the picture.
- A name in `preferred` that no track of the turnout has changes nothing and is not reported.

## Diagram
Which of two legs is preferred:

```mermaid
flowchart LR
  legs(["Two legs to which the<br>turnout can be set"]) --> named{"Does preferred name<br>the track of exactly one?"}
  named -->|"yes"| a(["The leg of the named track"])
  named -->|"no"| through{"Does exactly one run<br>straight through?"}
  through -->|"yes"| b(["The leg that runs through"])
  through -->|"no"| c(["The leg that was drawn first"])
```
