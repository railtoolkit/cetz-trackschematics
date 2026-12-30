# ADR-0003: Find the shape of a turnout from its tracks

**Status:** Accepted

## Context
A turnout is where tracks meet.
The parts of the tracks that lead away from its center are its legs, and the angles between neighboring legs are its gaps.
So the tracks already say which shape a turnout has.
There are four shapes: simple, symmetric and three-way turnouts, and slips.
Each can be turned in eight directions and mirrored.

## Decision
The user gives only the center of a turnout.
The package collects the legs of the tracks there and compares the gaps between them with a table of patterns, turned and mirrored.

## Alternatives considered
- **Nested conditions for each number of legs** — This was the first implementation. The numbers of legs were written out in several places, which a new shape would have had to change.
- **Turning and mirroring the gaps until the smallest comes first** — It depended on the shapes of that time and had to be checked again for each new one.

## Consequences
**Positive:**
- The shape of a turnout always agrees with its tracks.
- A turnout can be placed before or after its tracks.
- A new shape is one more entry in the table.

**Negative / trade-offs:**
- The package has to look at every turnout again for each later track, which takes time.
- What does not follow from the tracks cannot be found, such as the difference between a crossing and a slip.
- A turnout outside a group does not see the tracks inside it.

## Diagram
From the center to the shape, with a simple turnout as the example:

```mermaid
flowchart LR
  center["Center,<br>given by the user"] --> legs
  tracks["Tracks through<br>the center"] --> legs["Legs:<br>0°, 45°, 180°"]
  legs --> gaps["Gaps:<br>45°, 135°, 180°"]
  gaps --> compare{"Compare,<br>turned and<br>mirrored"}
  table[("Table of<br>patterns")] --> compare
  compare --> simple(["Simple turnout"])
  compare -.-> symmetric(["Symmetric turnout"])
  compare -.-> threeway(["Three-way turnout"])
  compare -.-> slip(["Slip"])
```
