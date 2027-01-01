# ADR-0008: Give a symbol its whole element as data

**Status:** Accepted

## Context
A symbol has to know what it draws.
The function that drew a turnout was called once for each short gap, the smallest angle between two legs, with two points of the turnout symbol, a triangle.
It did not know the other legs or the tracks, so only a triangle could be drawn with it.

## Decision
The function of a symbol is called once for each element, with one dictionary that describes the whole element, and with the styles.
A leg or a track end carries its whole track, with name, points and kind, such as main track.
This data is a public interface: attributes can be added, but renaming or removing one is a breaking change.

## Alternatives considered
- **One call for each short gap, with ready-made points** — The symbol does not see the element as a whole, and the points fit only one shape.
- **Only the names of the tracks** — A symbol could not draw a leg like its track, for example with the same stroke.
- **A separate list of tracks by name** — A track without a name has no key in it.

## Consequences
**Positive:**
- Symbols of any shape can be drawn from the same data.
- A new attribute does not break existing symbols.
- The data can be tested by itself.

**Negative / trade-offs:**
- The names of the attributes are hard to change once there are symbols outside the package.

## Diagram
The data that the symbols of a turnout, a track end and a track get:

```mermaid
classDiagram
  direction LR
  class Turnout {
    legs
    short-gaps
  }
  class ShortGap["Short gap"] {
    legs
    preferred
    alternative
  }
  class Leg {
    angle
    role
    through
    track
  }
  class TrackEnd["Track end"] {
    kind
    anchor
    track
  }
  class Track {
    name
    points
    kind
  }
  Turnout --> ShortGap
  Turnout --> Leg
  ShortGap --> Leg
  Leg --> Track
  TrackEnd --> Track
```
