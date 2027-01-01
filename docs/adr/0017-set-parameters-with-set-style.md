# ADR-0017: Set parameters with set-style

**Status:** Accepted

## Context
Some things should be set once for a whole track schematic, like the preferences of a program, and not at every element.
For the look, `set-style` does this, but which styles an element has depends on its symbol, and so on the set (see ADR-0009).
Other settings belong to the element itself and should work with every set.
One of them is `strict`: anyone who wants no error for legs that fit no turnout (see ADR-0004) has to write `strict: false` at every turnout.

Typst and CeTZ have no preferences, but both let a user change the default of a parameter for a part of the document.
In Typst, a set rule such as `set text(lang: "de")` does this.
In CeTZ, `set-style` does it for a canvas or a group, and not only for the look, as in `set-style(arc: (update-position: false))`.

## Decision
A setting is the value of a parameter for all elements of one type, and a user gives it with `set-style` under the name of the element, next to its styles.
The package reads it, not the symbol, so it means the same in every set.
The default of such a parameter is `auto`, which takes the value from `set-style` or, without one, the default of the package.
An argument at the element takes precedence, as for styles.

This holds for every parameter that can have the same value for a whole track schematic, and `strict` is the first.
A parameter that describes a single element, such as `name`, `kind` or `preferred`, is only given at the element.

## Alternatives considered
- **A set rule from Typst, as in `set turnout(strict: false)`** — Unfortunately, this does not work, because Typst has set rules only for its own elements, not for the functions of a package. The only options left in CeTZ and Typst are `set-style(turnout: (strict: false))` and `let turnout = turnout.with(strict: false)`.
- **Only `with` from Typst, as in `let turnout = turnout.with(strict: false)`** — It works without a change to the package. But it takes a line for each element, and applies only where that line is written.
- **A function of its own, such as `set-defaults`** — It would keep settings apart from the look and could report a wrong name. But it would be a second way to set something next to `set-style`, and every set would have to export it.

## Consequences
**Positive:**
- One line is enough for a whole track schematic or a group.
- A setting does not change its meaning with the set.
- The order of precedence is the same as for styles.
- `set-style` returns a value, so several track schematics can share their settings, also from a file.

**Negative / trade-offs:**
- `set-style` then sets more than the look.
- A symbol cannot have a style with the name of such a parameter.
- A typo in the name is still not reported (see ADR-0009).
- A setting that belongs to no element has no place yet.
- It is still open which parameters follow, for example `symbol`.

## Diagram
Who reads what a user sets for turnouts:

```mermaid
flowchart LR
  argument["turnout(..., strict: true)"] -->|"strict,<br>takes precedence"| element
  canvas["set-style(turnout: (<br>strict: false, fill: red))"] -->|"strict"| element["Element of the package:<br>the same in every set"]
  canvas -->|"fill"| symbol["Symbol:<br>depends on the set"]
```
