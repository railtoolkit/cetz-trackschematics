# ADR-0006: Provide symbols in sets that the import line chooses

**Status:** Accepted

## Context
Symbols that belong together form a style, and a track schematic should be drawn in one style.
Choosing a symbol at every element would be tedious and error-prone.
Changing the style should not change the track schematic itself.

## Decision
A set is a module that exports all elements, each with a symbol of that style, and the import line chooses it, such as `import railtoolkit-trackschematics.generic: *`.
The package provides `generic` as the neutral base, which depends on no other set, and any number of further sets can exist beside it, for example for a country or a railway company.
`extended` is such a further set: it shows and tests what a set can do, and a track schematic can use it like any other.

## Alternatives considered
- **A dictionary of symbols** — Typst cannot import names from a dictionary.
- **Keeping `draw`, the name from before there were sets, as a second name for `generic`** — The name says nothing about the look.
- **Sets with only the elements that they draw differently** — A track schematic that imports such a set would miss elements.

## Consequences
**Positive:**
- Another style needs a change in one line.
- A second import line can take single elements from another set.
- Typst itself reports a set or an element that does not exist.
- A further set in the package has to draw only what looks different, and can take the other symbols from `generic`.

**Negative / trade-offs:**
- Every set has to supply every element, so a new element is an addition to all sets.
- A set outside the package cannot use the symbols of `generic`, because the package exports only `bind` and the sets.
- Track schematics that imported `draw` had to change that line.

## Diagram
The import line decides which set a track schematic uses. `generic` is the base, and `extended` shows that further sets can exist beside it:

```mermaid
flowchart LR
  ts["Track schematic"] -->|"import generic: *"| generic
  ts -.->|"or import extended: *"| extended
  ts -.->|"or another set"| more
  subgraph further["Further sets"]
    extended["extended:<br>all elements,<br>with a look of its own"]
    more["..."]
  end
  generic["generic, the base:<br>all elements,<br>with a neutral look"]
  further -.->|"can take symbols from"| generic
  generic --> model["Model"]
  further --> model
```
