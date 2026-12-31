# ADR-0016: Support sets outside the package

**Status:** Accepted

## Context
Not every style of drawing belongs in the package.
A set can already be built outside with `symbol-set`, and an import can mix its elements with those of another set.
But such a set cannot reach the symbols of the package (see ADR-0006).
If only its turnout looks different, it still has to draw tracks and track ends itself to be complete.
It is also not written down which names an outside set can rely on.

## Decision
A set outside the package is built like one inside, with `symbol-set`.
The ADRs before this one call this function `bind`.
It was renamed because an outside set relies on the name, and `symbol-set` says what the call returns.
Every set exports its symbols as `symbols`, so that another set can take some of them, such as `generic.symbols.track-end`.
An outside set can rely on `symbol-set` and `symbols`, the names of the base layers, the entries of a symbol and the data that a symbol gets (see ADR-0008).
Everything else, such as the helpers in `utils/`, stays private.

## Alternatives considered
- **Keep the symbols private** — An outside set has to draw tracks and track ends itself, even if only its turnout looks different.
- **A list of the symbols of all sets in the package** — It repeats what each set already says.
- **The element of another set in place of a symbol, such as `generic.track-end`** — A set that adds a kind to a symbol needs the symbol itself.

## Consequences
**Positive:**
- An outside set only has to draw what looks different.
- It is checked in the same way as a set of the package, with the same error messages.
- An outside set can export its symbols too, so that another one can build on it.
- A set can move into the package later, and only its imports change.

**Negative / trade-offs:**
- The symbols of the package become public, so renaming or removing one is a breaking change.
- Importing a set with `*` also imports the name `symbols`.
- A symbol outside has to import CeTZ itself, in the version that the package uses.
- It has to do without the helpers, such as the one that gives the symbol of a turnout the styles of its tracks.

## Diagram
A set in a project that draws only its own turnout:

```mermaid
flowchart LR
  subgraph package["From the package"]
    symbols["generic.symbols:<br>track, track-end"]
  end
  subgraph project["From the project"]
    own["Own symbol:<br>turnout"]
  end
  symbols --> build["symbol-set<br>checks and connects"]
  own --> build
  build --> set["Set of the project"]
  set -->|"import *"| schematic(["Track schematic"])
```
