# ADR-0009: Default styles belong to the symbol

**Status:** Accepted

## Context
A symbol has styles, such as its fill and its stroke, and every style needs a default.
With `set-style(turnout: ...)`, a user changes the styles of all turnouts that are drawn after it, as in CeTZ.
At first, a turnout stored its defaults in the same place, so they would also have applied to every later turnout with another symbol.
For example, the triangle has no stroke by default, and a turnout drawn after it with the symbol of `extended`, which consists of lines, would have lost a part of them.
Symbols also read different styles: a fill for all turnouts means something to the triangle, but nothing to the symbol of `extended`.

## Decision
Each symbol lists the styles that it reads, with their default values.
At every call, `set-style` takes precedence over these defaults, and the arguments of the call take precedence over both.
The symbol gets only the styles from its list, and all others are ignored.

## Alternatives considered
- **Defaults in the same place as the styles of the user** — This was the first implementation. The defaults of one symbol reach the others.
- **The defaults of `generic` under those of every other symbol** — Every turnout symbol would depend on what the triangle, the turnout symbol of `generic`, needs.
- **An error for an unknown style** — A style can be meant for the symbol of another set.

## Consequences
**Positive:**
- A symbol is complete by itself, and its list of styles is also its documentation.
- The same styles can stay in a track schematic when the set changes.

**Negative / trade-offs:**
- A typo in the name of a style is not reported.

## Diagram
Where the styles of a symbol come from. Each step takes precedence over the one before it:

```mermaid
flowchart LR
  defaults["Defaults<br>of the symbol"] --> set["set-style"]
  set --> args["Arguments<br>of the call"]
  args --> listed{"Listed by<br>the symbol?"}
  listed -->|"yes"| symbol(["Symbol draws with it"])
  listed -->|"no"| ignored(["Ignored"])
```
