# ADR-0015: Let sublayers have styles

**Status:** Accepted

## Context
In a stage of construction work, the color says what is removed, what is new and what is temporary.
Everything that is new needs the same color, whether it is a track, a turnout, a line or an area.
A layer said only what lies over what (see ADR-0014), so the user had to give the color to each drawing.

## Decision
In `bind`, a layer without elements can list sublayers with their styles, such as `changes.new` in `extended`.
Whatever is drawn on such a sublayer takes these styles, as if they were set there with `set-style`.
Styles that the user gives there take precedence.

## Alternatives considered
- **`set-style` around the drawings of each change** — This was the first version. The color is a property of the change, so it belongs to the sublayer.

## Consequences
**Positive:**
- The user names the change, and the set knows its color.
- Elements of the package and drawings of CeTZ get the same color.
- A set can use sublayers with styles for other purposes too.

**Negative / trade-offs:**
- CeTZ also fills an open line that bends. A user who draws one on such a sublayer has to add `fill: none`, and symbols have to draw their lines this way.
- Text keeps its own color, because CeTZ does not apply these styles to it.
- A turnout has to remember the styles of its place, because a track on another layer can complete it (see ADR-0003).

## Diagram
What the name of a sublayer decides, with `changes` in `extended` as the example:

```mermaid
flowchart LR
  call["layer(#quot;changes.new#quot;, ...)"] --> changes
  subgraph changes["Sublayers of changes"]
    direction TB
    temporary["temporary: blue"] --- new["new: red"] --- removed["removed: yellow"]
  end
  changes -->|"place"| over(["Lies over<br>changes.removed"])
  changes -->|"styles"| own{"Does the drawing have<br>a color of its own?"}
  own -->|"no"| red(["Drawn in red"])
  own -->|"yes"| other(["Keeps its color"])
```
