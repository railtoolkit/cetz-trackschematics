# ADR-0004: Report legs that fit no turnout by default

**Status:** Accepted

## Context
If the legs at a turnout fit no pattern, there is nothing to draw.
The turnout was then missing in the picture, and nothing said so.
But a leg can also be missing only for now, because a track that is drawn later adds it.

## Decision
A turnout stops with an error as soon as no later track could complete a pattern.
This is the default, and `strict: false` switches it off.

## Alternatives considered
- **Leave the turnout out without a message** — This was the first behavior. Nothing said that the turnout was missing.
- **Report only on request** — This was the next step, with `strict: false` as the default. Reporting by default helps the user more.
- **Report every turnout that does not fit yet** — Legs at 0°, 45° and 90° fit nothing until a fourth leg comes, so correct track schematics would fail.

## Consequences
**Positive:**
- A mistake shows at once, with the position of the turnout, its angles and the angles that would fit.

**Negative / trade-offs:**
- A turnout whose missing leg never comes is still left out without a message. The same holds for one with fewer than three legs.

## Diagram
What happens at a turnout after each track:

```mermaid
flowchart LR
  start(["A track is drawn"]) --> three{"Three legs<br>or more?"}
  three -->|"no"| wait["Wait for more tracks"]
  three -->|"yes"| fit{"Do the legs<br>fit a pattern?"}
  fit -->|"yes"| draw(["Draw the turnout"])
  fit -->|"no"| later{"Could a later track<br>complete one?"}
  later -->|"yes"| wait
  later -->|"no"| strict{"strict?"}
  strict -->|"true, the default"| error(["Stop with an error"])
  strict -->|"false"| skip(["Leave the turnout out"])
```
