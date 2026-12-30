# ADR-0002: Positions on a track are anchors of the track

**Status:** Accepted

## Context
A track schematic places turnouts, track ends and further tracks on tracks that are already drawn.
References should be preferred over absolute coordinates, so a user needs a short way to name a position on a track.
The package should integrate seamlessly with CeTZ, so this syntax should stay as close as possible to that of CeTZ.
A position counts the steps of the grid, also on a diagonal, where a step is longer than 1.
It has to work for tracks in groups and in transformed drawings as well.

## Decision
Every position on a named track is an anchor of the track, written like any anchor in CeTZ: `"tr-1.2"` is the second step along `tr-1`.
This short form takes whole numbers only, because a dot separates the parts of a name.
Any other number needs the long form `(name: "tr-1", anchor: 1.5)`.

## Alternatives considered
- **A coordinate resolver of the package** — It knew tracks only by their plain name. For a track in a group, CeTZ read the position as a length, which is another point on a diagonal.
- **Decimals in the short form** — They were possible for a short time. In `"tr-1.1.5"` the dot has two meanings.

## Consequences
**Positive:**
- Names, groups and transformations work as everywhere in CeTZ.
- Any drawing of CeTZ can be placed on a position, not only the elements of the package.

**Negative / trade-offs:**
- The number counts steps of the grid, while in CeTZ it is a length along the line. On a diagonal, these are two different points.
- A position between two steps takes more to write.
- In a scaled group, a position counts in the grid of the track, not in the grid of the place that refers to it.
- Steps are only meaningful for tracks along the axes and the diagonals.

## Diagram
How a position becomes a point:

```mermaid
flowchart LR
  short["#quot;tr-1.2#quot;"] --> find["CeTZ finds the track tr-1"]
  long["(name: #quot;tr-1#quot;, anchor: 1.5)"] --> find
  find --> number{"Is the anchor<br>a number?"}
  number -->|"yes"| steps["The package counts<br>steps along the track"]
  number -->|"no, such as start"| line["CeTZ finds the anchor<br>on the line"]
  steps --> point(["Point"])
  line --> point
```
