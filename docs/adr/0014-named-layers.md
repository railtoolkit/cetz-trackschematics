# ADR-0014: Draw elements on named layers

**Status:** Accepted

## Context
The order of the calls decided what lay over what.
A track that was drawn after a turnout covered it, and a colored background had to be drawn first.
Drawing each turnout right after the track that completes it helped only with the tracks of that turnout.
Maps and CAD drawings solve this with layers.

## Decision
Elements lie on named layers, from the top: `foreground`, `fittings` for turnouts and track ends, `tracks`, and `background`.
A set assigns its elements to these layers in `bind` and can add layers of its own, such as `changes` in `extended` (see ADR-0015).
With `layer(name, drawing)`, a track schematic puts something on another layer.

## Alternatives considered
- **One layer for each element** — Layers should follow the content, as in maps and CAD drawings.
- **A sublayer for each kind of track** — Tracks of different kinds are not drawn over each other, so it would solve no problem.
- **Numbers or constants for the layers** — They were in the first version. With names, a set can add a layer without fixed numbers, and a wrong name is reported.
- **A fixed list of layers for all sets** — This was also in the first version. A set could not add a layer of its own.
- **`on-layer` of CeTZ around each element** — It made a benchmark 6 % slower, the solution of the package about 3 %.

## Consequences
**Positive:**
- The order of the calls matters only within a layer.
- What a user draws without naming a layer lies on top, because `foreground` is the default layer of CeTZ.
- The base layers are the same in every set, so elements of several sets can be combined.
- A track, track end or turnout can be moved to another layer.

**Negative / trade-offs:**
- A background that is drawn first now covers the tracks, unless it is put on `background`.
- Importing a set with `*` also imports the name `layer`.
- `on-layer` of CeTZ does not move an element of the package, and there is no error message.
- Signals, platforms and labels have no layer of their own yet.

## Diagram
The layers of the set `extended`, from the top:

```mermaid
flowchart TB
  foreground["foreground<br>drawings of the user"]
  fittings["fittings<br>turnouts and track ends"]
  changes["changes<br>only in extended"]
  tracks["tracks<br>tracks of all kinds"]
  background["background<br>what lies under the track schematic"]
  foreground --- changes --- fittings --- tracks --- background
```
