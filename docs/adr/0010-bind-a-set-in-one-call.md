# ADR-0010: Bind all symbols of a set in one call

**Status:** Accepted

## Context
A set connects each element of the model with a symbol.
The elements depend on each other: a track draws its track ends with the symbol that the set has for them.
A mistake in a symbol showed only when a track schematic used it, and the error then blamed the track.

## Decision
A set passes the symbols of all its elements to `bind` in one call and gets the finished elements back.
`bind` checks the symbols, so a mistake is reported where the set is defined.

## Alternatives considered
- **A wrapper for each element in every set** — Every set would repeat the same lines.
- **One call for each element** — The track needed a parameter of its own for the symbol of its ends, and each further value of a set would have needed another one.

## Consequences
**Positive:**
- The file of a set reads like a list of what it draws.
- All sets follow the same rules, and errors name the element whose symbol is wrong.

**Negative / trade-offs:**
- An element that is already bound cannot be bound again to another symbol. A single element can still take one with its parameter `symbol`.

## Diagram
How a set is put together:

```mermaid
flowchart LR
  s1["Symbol for<br>track"] --> bind
  s2["Symbol for<br>track-end"] --> bind
  s3["Symbol for<br>turnout"] --> bind
  model["Elements of<br>the model"] --> bind["bind"]
  bind --> check{"Symbols<br>correct?"}
  check -->|"yes"| set(["Finished elements<br>of the set"])
  check -->|"no"| error(["Error where the<br>set is defined"])
```
