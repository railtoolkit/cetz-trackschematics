# ADR-0000: Draw octilinear track schematics

**Status:** Accepted

## Context
A track schematic shows a railway in a simplified form, so that its connections are easy to follow.
At the least, its elements are tracks, the turnouts that connect them, and track ends, which together describe the topology of the tracks.
Operations, signalling and construction all use such drawings, often to explain something to each other, but there is no international standard for them.
Drawing one by hand can be a lot of work, and a change in one place should need few corrections in others.
The package promises to make this effortless, so it has to be clear what it draws and which part of the work it takes over.

Track schematics limit their lines to a few directions, evenly spread, which makes them uniform and easy to read.
The package has to choose these directions, because the positions on a track and the shapes of turnouts depend on them.

## Decision
The package draws the topology of the tracks and the order in which further elements lie along them, not to scale.
Tracks run in eight directions, in steps of 45°, on a square grid: the track schematics are octilinear.
A user lays out the tracks and adds only what does not follow from them; the package works out the rest.

## Alternatives considered
- **Six directions, in steps of 60° (hexalinear)** — The drawings are more compact, but no two tracks can be at right angles, so there are no vertical tracks. Lines that cross each other are then much harder to show.
- **Twelve directions, in steps of 30° (dodecalinear)** — They distort the railway least, but a half circle, such as a turning loop, needs the most space of the three. The parts of a track also become uneven in length.

## Consequences
**Positive:**
- Tracks can be horizontal, vertical and diagonal, which is enough for complex railways and still compact.
- Most track schematics in the literature are octilinear, so the drawings look familiar.
- A diagonal goes equally far along both axes, so whole numbers are enough to place every track on the grid.
- A user does not have to say which shape a turnout has (see ADR-0003) or in which direction a track end points (see ADR-0007).
- The look can change without describing the railway again (see ADR-0001).
- A program can write a track schematic too, for example as the result of an automatic layout.

**Negative / trade-offs:**
- An octilinear drawing needs more space than a hexalinear one.
- On the grid, parallel diagonal tracks lie closer together than horizontal or vertical ones.
- Drawings without vertical tracks sometimes use other angles, such as 30°. The package does not support them.
- What the package works out is not always what the user means, so the user needs a way to change it (see ADR-0005).

## Diagram
From the description to the drawing:

```mermaid
flowchart LR
  user(["User"]) --> text["Description:<br>the tracks, and what does<br>not follow from them"]
  program(["Program, such as an<br>automatic layout"]) --> text
  subgraph package["Package"]
    direction LR
    works["Works out positions,<br>turnouts and track ends"] --> draws["Draws a symbol<br>for each element"]
  end
  text --> works
  draws --> drawing(["Track<br>schematic"])
```
