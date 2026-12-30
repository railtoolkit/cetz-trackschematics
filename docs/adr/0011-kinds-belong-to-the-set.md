# ADR-0011: Let each set define its own kinds of tracks and track ends

**Status:** Accepted

## Context
Standards distinguish different kinds of tracks.
All sets had the two kinds of `generic`, main and secondary tracks.
A track with any other name as its kind, such as `"secundary"`, was drawn like a main track, so a typo went unnoticed.

## Decision
The symbols of a set list the kinds that the set has, from the most important to the least.
A kind that is not in the list is an error, and the message names the kinds of the set.
Every set has the defaults `main` and `buffer-stop`.

## Alternatives considered
- **One list of kinds for all sets** — This was the case before. A set could not have kinds of its own.
- **Any name as a kind** — Typos are not found.

## Consequences
**Positive:**
- A set can have as many kinds as its style needs.

**Negative / trade-offs:**
- A track schematic does not always work with another set: `kind: "secondary"` is an error in `extended`, which has `line`, `main` and `service`.
- Styles for a kind moved: `main: (stroke: 3pt)` became `kind: (main: (stroke: 3pt))`.

## Diagram
The same track in different sets, with their kinds of tracks from the most important to the least:

```mermaid
flowchart LR
  track["track(...,<br>kind: #quot;secondary#quot;)"] --> generic["generic:<br>main, secondary"]
  track -.-> further["Any further set:<br>main and kinds<br>of its own"]
  track --> extended["extended:<br>line, main, service"]
  generic --> ok(["Drawn as a<br>secondary track"])
  further -.->|"with secondary"| ok
  further -.->|"without it"| error(["Error that names<br>the kinds of the set"])
  extended --> error
```
