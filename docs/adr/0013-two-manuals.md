# ADR-0013: Write one manual for users and one for contributors

**Status:** Accepted

## Context
The manual explained both how to draw a track schematic and how the package finds a turnout.
Someone who draws a track schematic does not need legs, gaps and patterns in this detail, but someone who writes a symbol does.
Terms of the package and of the railway were used without an explanation.

## Decision
The user manual is for people who write track schematics, and the implementation manual for people who write symbols and sets.
The reference of the elements and symbols is built from the comments in the source.
A shared glossary defines each term once, and every use links to it.

## Alternatives considered
- **One manual for everyone** — This was the case before. The structure of a turnout is what the code builds on, and a track schematic does not need it.
- **Invented symbols as examples in the user manual** — They showed something that no set provides. They now appear only in the implementation manual.

## Consequences
**Positive:**
- Each manual can stay short and assume what its readers know.
- The reference changes together with the code.
- An unknown term in the text stops the build of the manual.

**Negative / trade-offs:**
- For each fact, someone has to decide which manual it belongs to.
- Two documents have to be kept up to date.

## Diagram
Who reads what, and where the content comes from:

```mermaid
flowchart LR
  source["Comments in<br>the source"] --> manual["User manual"]
  glossary["Glossary"] --> manual
  glossary --> impl["Implementation<br>manual"]
  manual --> user(["Writes track<br>schematics"])
  impl --> contributor(["Writes symbols<br>and sets"])
```
