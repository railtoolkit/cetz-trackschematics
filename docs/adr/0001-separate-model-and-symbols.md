# ADR-0001: Separate the model from the symbols

**Status:** Accepted

## Context
Symbols should be easy to exchange, because standards draw the same tracks in different ways.
At first, the elements also drew themselves: their symbols, the triangle for a turnout, the bracket for a buffer stop and the line for a track, were part of the functions that a user calls.
A different look would have needed a different element.

## Decision
The package has a model and symbols: an element of the model says where something is and what it connects, and its symbol says how it looks.
A symbol is a dictionary with a function that draws and the styles that it reads.
The model contains no symbols: they come in sets, each with one look (see ADR-0006), and an element without a symbol stops with an error.

## Alternatives considered
- **`fill` and `stroke` as parameters of the turnout** — They are styles of one turnout symbol, the triangle. Another turnout symbol does not need them.
- **A plain function as a symbol** — It cannot carry its default styles.
- **A default symbol in the model** — The model would depend on one look again.

## Consequences
**Positive:**
- The look can change without a change to the model.
- The model works out things such as the roles of the legs once, for all symbols.
- The model can be tested without a picture.

**Negative / trade-offs:**
- A new element needs both a model and a symbol.
- A symbol can only show what the model knows.

## Diagram
Before and after, with a turnout as the example:

```mermaid
flowchart TB
  subgraph before["Before"]
    direction LR
    ts1["Track schematic"] --> el1["Element turnout:<br>where it is,<br>what it connects,<br>and its symbol,<br>the triangle"]
    el1 --> pic1(["Drawing"])
  end
  subgraph after["After"]
    direction LR
    ts2["Track schematic"] --> el2["Element turnout:<br>where it is,<br>what it connects"]
    el2 -->|"data"| sym2["Turnout symbol:<br>triangle"]
    el2 -->|"data"| sym3["Turnout symbol:<br>interrupted line"]
    sym2 --> pic2(["Drawing"])
    sym3 --> pic2
  end
  before ~~~ after
```
