# ADR-0012: Divide the source files by role

**Status:** Accepted

## Context
The elements, their look, the work with the canvas and the calculations were mixed in a few files.
It was not clear where new code for a turnout belongs, and the calculations could only be reached through a drawing.
Platforms, signals and further sets are to come.

## Decision
The source is divided into five roles, and each piece of code belongs to one of them:

- **Elements** are what a user writes, with their parameters and the checks of these.
- **Canvas** puts the elements onto the canvas of CeTZ, with their styles and layers, and decides when they are drawn.
- **Calculations** work out positions, turnouts and the data for the symbols, without the canvas.
- **Symbols** draw an element from its data.
- **Sets** put symbols and elements together, on the layers of the set.

A role uses only the roles that its arrows in the diagram lead to: an element knows no symbol and no set, and a symbol knows neither the elements nor how they get onto the canvas.
All error messages are built in one place, while the checks stay in the role that they belong to.

## Alternatives considered
- **`standards/` as the folder of the sets** — `generic` is not a standard.
- **One file for each element of the model** — This waits until platforms and signals arrive.
- **A shared file for drawing helpers** — A helper stays with its symbol until a second symbol needs it.
- **Error messages next to the checks** — The same message could be written twice, and its words could drift apart.

## Consequences
**Positive:**
- It is clear where new code belongs, and imports cannot form a circle.
- Files can be split or renamed, and the roles stay the same.
- A test can check the imports of every file.
- The data that a symbol gets can be tested without a canvas.
- The source of a new set is one folder and one line in `lib.typ`.

**Negative / trade-offs:**
- A change to an element often touches several files.
- To read a message, one has to go from the check to `utils/error.typ`.

## Diagram
The roles with their files, and which role uses which.
Left out are the error messages and the import of CeTZ, which every role can use, and `lib.typ` that only exports:

```mermaid
flowchart TD
  sets["<b>Sets</b><br>put symbols and<br>elements together<br><i>sets.typ,<br>symbols/#lt;set#gt;/set.typ</i>"]
  elements["<b>Elements</b><br>what a user writes<br><i>elements.typ</i>"]
  symbols["<b>Symbols</b><br>draw an element<br>from its data<br><i>symbols/#lt;set#gt;/</i>"]
  canvas["<b>Canvas</b><br>puts elements<br>onto the canvas<br><i>canvas.typ, types.typ,<br>layers.typ</i>"]
  calculations["<b>Calculations</b><br>work without<br>the canvas<br><i>utils/</i>"]
  sets --> elements
  sets --> symbols
  sets --> canvas
  elements --> canvas
  elements --> calculations
  canvas --> calculations
  symbols --> calculations
```
