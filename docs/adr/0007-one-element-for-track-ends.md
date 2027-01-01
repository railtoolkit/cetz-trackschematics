# ADR-0007: Use one element with kinds for all track ends

**Status:** Accepted

## Context
A track schematic shows where tracks end (see ADR-0000), for example at a buffer stop.
There are different kinds of track ends, such as the buffer stop and the sliding buffer stop, and each set should be able to draw them in its own way (see ADR-0006).
At first, the only track end was the element `buffer-stop`, which drew itself and looked the same in every set.
The place and the direction of a track end follow from the track, so the package has to find them automatically, as it finds the shape of a turnout (see ADR-0003).

## Decision
Track ends are therefore part of the track: it takes a kind for its start and its end, such as `"buffer-stop"`, and the package finds the place and the direction.
One element, `track-end`, replaces `buffer-stop` and draws every kind with the symbol of the set, also when it is placed by itself where a track starts or ends.
Where several tracks end at one point, the track end belongs to the track that was drawn last.

## Alternatives considered
- **An element and a symbol for each kind** — Every new kind would add a name to every set.
- **`buffer-stop` next to `track-end`** — Two names for the same thing would confuse readers of the manual.

## Consequences
**Positive:**
- A track end always agrees with its track, also when the track changes.
- Tracks, track ends and turnouts work alike: one element, one symbol for each set.
- A new kind of track end changes only the symbols.

**Negative / trade-offs:**
- Track schematics that used `buffer-stop` had to change, also in `set-style`.
- One symbol draws all kinds of track ends, so it has to distinguish between them.

## Diagram
From the track to the drawing of a track end:

```mermaid
flowchart LR
  track["Track:<br>gives the kind of its<br>start and its end"] --> element["Element track-end:<br>finds the place<br>and the direction"]
  element --> symbol["Symbol of the set:<br>draws the kind"]
  symbol --> buffer(["Buffer stop"])
  symbol --> sliding(["Sliding<br>buffer stop"])
  symbol --> more(["..."])
```
