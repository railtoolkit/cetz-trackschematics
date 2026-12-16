#import "common.typ": package, setup, example

#show: setup.with(title: [RailToolKit track schematics, implementation manual])

#align(center)[
  #image("railtoolkit-logo.svg", width: 75%, alt: "RailToolKit")
  #show title: set text(size: 2.2em)
  #title[track schematics]

  #text(size: 1.2em)[Implementation manual]

  For authors of symbols and contributors \
  The manual for drawing track schematics is `manual.pdf`

  #v(1em)

  #show grid.cell.where(x: 0): set text(fill: luma(100))
  #grid(
    columns: 2,
    column-gutter: 1em,
    row-gutter: 0.65em,
    align: (right, left),
    [Version], package.version,
    [Authors], package.authors.join(", "),
    [License], package.license,
    [Repository], link(package.repository),
  )
]

#v(1fr)

#outline(depth: 2)

= Symbols

How an element looks is up to its symbol. A symbol is a dictionary with two entries:

/ default-styles: The styles that the symbol uses, with their default values. A style without a meaningful default is set to `auto` or `none`.

/ draw: The function that draws the element. It receives the data of the element as its first argument and the styles as named arguments.

An element draws with the symbol that its set binds to it (see Sets of symbols), or with a symbol given to it with the parameter `symbol`. The track, the end of a track and the turnout have symbols.

The styles passed to `draw` are exactly those listed in `default-styles`. An argument of the element takes precedence over `set-style` for the element, for example `set-style(track: ...)`, which takes precedence over the default. Other styles are not passed, so `draw` can declare its styles as named parameters. As everywhere in CeTZ, a style set to `auto` takes the value set for the whole canvas, for example with `set-style(fill: blue)`. A fill of `auto` without a fill for the whole canvas becomes the color of the stroke of the canvas.

The data is the interface between the library and the symbols. Future versions may add attributes, while renaming or removing one is a breaking change. A symbol should therefore read only the attributes it needs.

= Track symbol

A track symbol draws how a track looks, for example as a line. Everything else about the track stays with the library, whatever the symbol draws:

- The positions and anchors of the track, such as `"tr-1.2"` and `"tr-1.end"`, are those of a line through its points.
- Its ends, such as a buffer stop, are drawn after the symbol, with a symbol of their own (see Track end symbol).
- The turnouts that the track completes are drawn after it, so they lie on top of it.
- The track counts for the size of the canvas, also where the symbol draws nothing.

The library calls `draw` once for each track. The symbol draws in the frame of the track, at the points as they are given. The following symbol draws a track as a line with a ring at each of its points:

#example(```typc
let marked = (
  default-styles: (stroke: 1pt),
  draw: (track, ..styles) => {
    line(..track.points, ..styles)
    for point in track.points {
      circle(point, radius: .1, ..styles)
    }
  },
)

track((), (east: 2), (north-east: 1), (east: 1), name: "tr-1", symbol: marked)
track("tr-1.1", (south-east: 1), (east: 2), symbol: marked)
```)

For the first of these tracks, `draw` receives:

```typc
(name: "tr-1", points: ((0, 0, 0), (2, 0, 0), (3, 1, 0), (4, 1, 0)), kind: "main")
```

/ name: The name of the track, or `none` if it has no name.

/ points: Its points, in the order given, as coordinates `(x, y, z)`.

/ kind: Its kind: `"main"`, the default, or `"secondary"`.

= Track end symbol

A track end symbol draws how the end of a track looks, for example a buffer stop. The library finds the track that starts or ends at the point of the end, the one drawn last if several do, and calls `draw` once for each end. The end is the origin, and the symbol is turned away from its track: the track runs towards negative x, and positive x points beyond the end. So a symbol that is drawn for one direction fits every direction.

The following symbol draws an end as a bar across the track, longer on a main track:

#example(```typc
let crossbar = (
  default-styles: (stroke: 1pt),
  draw: (end, ..styles) => {
    let main = end.track.kind == "main"
    let half = if main { .3 } else { .15 }
    line((0, -half), (0, half), ..styles)
  },
)

let bar = track-end.with(symbol: crossbar)
track(
  (), (east: 3),
  name: "tr-1",
  ends: bar,
)
track(
  "tr-1.1", (north-east: 1), (east: 1),
  kind: "secondary",
  end: bar,
)
```)

For the end of `tr-1`, `draw` receives:

```typc
(
  kind: "buffer-stop",
  anchor: "end",
  track: (name: "tr-1", points: ((-3, 0, 0), (0, 0, 0)), kind: "main"),
)
```

/ kind: The kind of the end, always in full, for example `"buffer-stop"` also where `"]"` was given (see the parameter `kind` of `track-end` in the user manual).

/ anchor: Where the end is on its track: `"start"` or `"end"`.

/ track: Its track, with the attributes that a track symbol receives, but with the points in the frame of the end.

= Turnout symbol

A turnout symbol must be compatible with the track geometry detected by the library. This chapter introduces the terminology used to describe it: the center, the legs, the gaps, the short gaps, and the roles. The last section, Draw function, describes the data that a turnout symbol receives.

Except in the last section, the figures show only the track geometry; the turnout symbols are omitted.

== Legs

A turnout is positioned at a specific point, called its _center_.
The library examines the tracks connected to this point to identify the turnout's _legs_.

#example(```typc
track((), (east: 4), name: "tr-1")
track("tr-1.2", (north-east: 1), (east: 1), name: "tr-2")
// The turnout would be placed at "tr-1.2", the center
>>>
>>>set-style(mark: (start: "|", end: ">", fill: purple), stroke: (dash: "dashed", paint: purple), content: (padding: .1))
>>>
>>>circle("tr-1.2", radius: .15, fill: orange, stroke: none)
>>>content((1.75, .05), [center], anchor: "south-east")
>>>
>>>line((1.8, -.25), (.05, -.25), name: "leg-1")
>>>line((2.2, -.25), (3.95, -.25), name: "leg-2")
>>>line((2, .35), (2.9, 1.25), (3.95, 1.25), name: "leg-3")
>>>content("leg-1", [leg 180°], anchor: "north")
>>>content("leg-2", [leg 0°], anchor: "north")
>>>content((2.3, .85), [leg 45°], anchor: "south-east")
>>>
>>>content((0, 0), text(size: 6pt)[tr-1], anchor: "east")
>>>content((4, 1), text(size: 6pt)[tr-2], anchor: "west")
```)

/ Center: The point passed to turnout.

/ Track: A track that ends at, starts at, or runs through the center.

/ Leg: A part of a track extending away from the center in one direction.
  - A track that starts or ends at the center contributes one leg.
  - A track that runs through or bends at the center contributes two legs.
  - Two overlapping tracks contribute two legs.

The direction of a leg is defined by the direction of its first segment at the center. It is expressed as an absolute angle measured counterclockwise from east, in the range [0°, 360°). For example, south-east is 315°, not −45°.

Leg directions are absolute: they do not depend on the other legs or on how the turnout is used.

The legs are ordered counterclockwise around the center by their angles, regardless of the order in which the tracks were drawn.

/ Through leg: A leg with another leg opposite it, 180° away. The two legs make a straight line through the center, also when they belong to two tracks. Any other leg is a _diverging leg_.

== Gaps

#example(```typc
track((), (east: 4), name: "tr-1")
track("tr-1.2", (north-east: 1), (east: 1), name: "tr-2")
>>>
>>>set-style(mark: (start: "|", end: ">", fill: purple), stroke: (dash: "dashed", paint: purple), content: (padding: .1))
>>>
>>>for (start, stop, label) in ((0deg, 45deg, [45°]), (45deg, 180deg, [135°]), (180deg, 360deg, [180°])) {
>>>  arc((2, 0), start: start + 4deg, stop: stop - 4deg, radius: .9, anchor: "origin")
>>>  content((rel: ((start + stop) / 2, 1.2), to: (2, 0)), label)
>>>}
>>>
>>>content((0, 0), text(size: 6pt)[tr-1], anchor: "east")
>>>content((4, 1), text(size: 6pt)[tr-2], anchor: "west")
```)

/ Gap: The angle between two consecutive legs when going around the center. A turnout has as many gaps as legs, and the sum of all gaps is always 360°. A gap of 180° represents a side of the center with no leg.

/ Short gap: The smallest gap of a turnout. A turnout has either one or two short gaps. In this example, the short gap is 45°.

When going around the center, the gaps of a turnout must follow one of these four sequences:
- 45°, 135°, 180°: Simple turnout
- 90°, 135°, 135°: Symmetric turnout
- 45°, 45°, 135°, 135°: Three-way turnout
- 45°, 135°, 45°, 135°: Slip
The order of the gaps matters. For example, a slip and a three-way turnout have the same gap angles (two gaps of 45° and two of 135°), but arranged differently: in a slip, the short gaps alternate with the larger gaps; in a three-way turnout, the two short gaps are adjacent.

The sequence can start at any gap and be read in either direction. This means that turnouts can be rotated or mirrored without changing their gap sequence. The absolute angles of the legs change, but the gaps remain the same.

Two legs pointing in the same direction create a gap of 0°, which is not valid for a turnout. Any other arrangement of leg directions that does not match one of the four sequences above is also invalid.

== Roles

The two legs bounding a short gap have different roles. Legs outside the short gaps have no role.

/ Preferred leg: The leg to which the turnout is normally set.

/ Alternative leg: The other leg bounding the same short gap.

Each short gap has exactly one preferred leg and one alternative leg. A leg that bounds two short gaps has the role alternative if it is the alternative leg of either. Symbols can use these roles to distinguish between the legs.

The roles are determined by applying the following rules in order. The first rule that determines the roles takes precedence:

- If exactly one of the two legs belongs to a track named in the `preferred` parameter of `turnout`, that leg is the preferred leg. `preferred` accepts either a track name or a list of track names. Names that do not match any track have no effect.
- If exactly one of the two legs is a through leg, the other leg is the alternative leg.
- If both legs are through legs, or neither is, the leg belonging to the track drawn later is the alternative leg. If both legs belong to the same track, the leg pointing towards the end of the track is the alternative leg.

If neither or both legs belong to tracks named in `preferred`, the next rule determines their roles.

A turnout is normally set to one leg. So in a three-way turnout, `preferred` can name the track of only one of the two diverging legs, and naming both is an error. A symbol never gets a three-way turnout with both diverging legs preferred.

The order of these rules is part of the specification and can be relied upon by symbol implementations. Track geometry takes precedence over drawing order: a through leg is preferred over a diverging leg, even if the diverging leg belongs to the track drawn first. Only the `preferred` parameter takes precedence over geometry.

The figures illustrate the roles for all four turnout types, with two examples also showing the effect of `preferred`. Preferred legs are shown in blue, alternative legs in green, and legs without a role remain black. Dashed arcs indicate the short gaps.

// A term stays on the page of the figure that follows it
#[
#show terms: set block(sticky: true)

/ Simple turnout: Has one short gap. One of its legs is a through leg, so the diverging leg is the alternative leg.

#example(```typc
track((), (east: 4), name: "tr-1")
track(
  "tr-1.2", (north-east: 1), (east: 1),
  name: "tr-2",
)
>>>set-style(turnout: (fill: white, stroke: none))
turnout("tr-1.2")
>>>
>>>for (a, role, pos, anchor) in ((0deg, "preferred", (3.45, -.1), "north"), (45deg, "alternative", (3.5, 1.1), "south")) {
>>>  let c = if role == "preferred" { blue } else { green }
>>>  line((2, 0), (rel: (a, .9)), stroke: 3pt + c)
>>>  content(pos, text(fill: c, role), anchor: anchor, padding: .05)
>>>}
>>>arc((2, 0), start: 6deg, stop: 39deg, radius: .7, anchor: "origin", stroke: (paint: purple, thickness: 1.5pt, dash: "dashed"))
>>>content((4, 0), text(size: 6pt)[tr-1], anchor: "west", padding: .1)
>>>content((4, 1), text(size: 6pt)[tr-2], anchor: "west", padding: .1)
>>>circle((2, 0), radius: .15, fill: orange, stroke: none)
```)

/ Symmetric turnout: Has one short gap. Both legs are diverging legs, so the leg belonging to the track drawn later is the alternative leg.

#example(```typc
track(
  (), (east: 2), (north-east: 1), (east: 1),
  name: "tr-1",
)
track(
  "tr-1.2", (south-east: 1), (east: 1),
  name: "tr-2",
)
>>>set-style(turnout: (fill: white, stroke: none))
turnout("tr-1.2")
>>>
>>>for (a, role, pos, anchor) in ((45deg, "preferred", (3.5, 1.1), "south"), (315deg, "alternative", (3.5, -1.1), "north")) {
>>>  let c = if role == "preferred" { blue } else { green }
>>>  line((2, 0), (rel: (a, .9)), stroke: 3pt + c)
>>>  content(pos, text(fill: c, role), anchor: anchor, padding: .05)
>>>}
>>>arc((2, 0), start: -39deg, stop: 39deg, radius: .7, anchor: "origin", stroke: (paint: purple, thickness: 1.5pt, dash: "dashed"))
>>>content((4, 1), text(size: 6pt)[tr-1], anchor: "west", padding: .1)
>>>content((4, -1), text(size: 6pt)[tr-2], anchor: "west", padding: .1)
>>>circle((2, 0), radius: .15, fill: orange, stroke: none)
```)

/ Symmetric turnout with `preferred: "tr-2"`: By default, the leg belonging to the track drawn later (`tr-2`) is the alternative leg. The `preferred` parameter overrides this rule and makes the leg of `tr-2` the preferred leg.

#example(```typc
track(
  (), (east: 2), (north-east: 1), (east: 1),
  name: "tr-1",
)
track(
  "tr-1.2", (south-east: 1), (east: 1),
  name: "tr-2",
)
>>>set-style(turnout: (fill: white, stroke: none))
turnout("tr-1.2", preferred: "tr-2")
>>>
>>>for (a, role, pos, anchor) in ((45deg, "alternative", (3.5, 1.1), "south"), (315deg, "preferred", (3.5, -1.1), "north")) {
>>>  let c = if role == "preferred" { blue } else { green }
>>>  line((2, 0), (rel: (a, .9)), stroke: 3pt + c)
>>>  content(pos, text(fill: c, role), anchor: anchor, padding: .05)
>>>}
>>>arc((2, 0), start: -39deg, stop: 39deg, radius: .7, anchor: "origin", stroke: (paint: purple, thickness: 1.5pt, dash: "dashed"))
>>>content((4, 1), text(size: 6pt)[tr-1], anchor: "west", padding: .1)
>>>content((4, -1), text(size: 6pt)[tr-2], anchor: "west", padding: .1)
>>>circle((2, 0), radius: .15, fill: orange, stroke: none)
```)

/ Three-way turnout: Has two short gaps that share one leg. This leg is a through leg, so it is the preferred leg of both short gaps.

#example(```typc
track((), (east: 4), name: "tr-1")
track(
  "tr-1.2", (north-east: 1), (east: 1),
  name: "tr-2",
)
track(
  "tr-1.2", (south-east: 1), (east: 1),
  name: "tr-3",
)
>>>set-style(turnout: (fill: white, stroke: none))
turnout("tr-1.2")
>>>
>>>for (a, role, pos, anchor) in ((0deg, "preferred", (3.45, -.1), "north"), (45deg, "alternative", (3.5, 1.1), "south"), (315deg, "alternative", (3.5, -1.1), "north")) {
>>>  let c = if role == "preferred" { blue } else { green }
>>>  line((2, 0), (rel: (a, .9)), stroke: 3pt + c)
>>>  content(pos, text(fill: c, role), anchor: anchor, padding: .05)
>>>}
>>>arc((2, 0), start: 6deg, stop: 39deg, radius: .7, anchor: "origin", stroke: (paint: purple, thickness: 1.5pt, dash: "dashed"))
>>>arc((2, 0), start: -39deg, stop: -6deg, radius: .7, anchor: "origin", stroke: (paint: purple, thickness: 1.5pt, dash: "dashed"))
>>>content((4, 0), text(size: 6pt)[tr-1], anchor: "west", padding: .1)
>>>content((4, 1), text(size: 6pt)[tr-2], anchor: "west", padding: .1)
>>>content((4, -1), text(size: 6pt)[tr-3], anchor: "west", padding: .1)
>>>circle((2, 0), radius: .15, fill: orange, stroke: none)
```)

/ Three-way turnout with `preferred: "tr-3"`: The leg of `tr-3` is the preferred leg of its short gap, so the through leg is the alternative leg there. In the other short gap, the through leg is still preferred over the diverging leg, but its role is alternative. The legs are thus ranked: the leg of `tr-3`, the through leg, the leg of `tr-2`.

#example(```typc
track((), (east: 4), name: "tr-1")
track(
  "tr-1.2", (north-east: 1), (east: 1),
  name: "tr-2",
)
track(
  "tr-1.2", (south-east: 1), (east: 1),
  name: "tr-3",
)
>>>set-style(turnout: (fill: white, stroke: none))
turnout("tr-1.2", preferred: "tr-3")
>>>
>>>for (a, role, pos, anchor) in ((0deg, "alternative", (3.1, .1), "south-west"), (45deg, "alternative", (3.5, 1.1), "south"), (315deg, "preferred", (3.5, -1.1), "north")) {
>>>  let c = if role == "preferred" { blue } else { green }
>>>  line((2, 0), (rel: (a, .9)), stroke: 3pt + c)
>>>  content(pos, text(fill: c, role), anchor: anchor, padding: .05)
>>>}
>>>arc((2, 0), start: 6deg, stop: 39deg, radius: .7, anchor: "origin", stroke: (paint: purple, thickness: 1.5pt, dash: "dashed"))
>>>arc((2, 0), start: -39deg, stop: -6deg, radius: .7, anchor: "origin", stroke: (paint: purple, thickness: 1.5pt, dash: "dashed"))
>>>content((4, 0), text(size: 6pt)[tr-1], anchor: "west", padding: .1)
>>>content((4, 1), text(size: 6pt)[tr-2], anchor: "west", padding: .1)
>>>content((4, -1), text(size: 6pt)[tr-3], anchor: "west", padding: .1)
>>>circle((2, 0), radius: .15, fill: orange, stroke: none)
```)

/ Slip: Has two short gaps, and every leg belongs to a track that runs straight through the center. In both gaps, the leg of the track drawn later (`tr-2`) is the alternative leg.

#example(```typc
track((), (east: 4), name: "tr-1")
track(
  (0, -1), (east: 1),
  (north-east: 2), (east: 1),
  name: "tr-2",
)
>>>set-style(turnout: (fill: white, stroke: none))
turnout("tr-1.2")
>>>
>>>for (a, role, pos, anchor) in ((180deg, "preferred", (.6, .1), "south"), (0deg, "preferred", (3.45, -.1), "north"), (45deg, "alternative", (2.6, 1.05), "east"), (225deg, "alternative", (1.5, -.85), "west")) {
>>>  let c = if role == "preferred" { blue } else { green }
>>>  line((2, 0), (rel: (a, .9)), stroke: 3pt + c)
>>>  content(pos, text(fill: c, role), anchor: anchor, padding: .05)
>>>}
>>>arc((2, 0), start: 6deg, stop: 39deg, radius: .7, anchor: "origin", stroke: (paint: purple, thickness: 1.5pt, dash: "dashed"))
>>>arc((2, 0), start: 186deg, stop: 219deg, radius: .7, anchor: "origin", stroke: (paint: purple, thickness: 1.5pt, dash: "dashed"))
>>>content((4, 0), text(size: 6pt)[tr-1], anchor: "west", padding: .1)
>>>content((4, 1), text(size: 6pt)[tr-2], anchor: "west", padding: .1)
>>>circle((2, 0), radius: .15, fill: orange, stroke: none)
```)


#example(```typc
track(
  (), (east: 2), (north-east: 1), (east: 1),
  name: "tr-1",
)
track(
  (0, -1), (east: 1),
  (north-east: 1), (east: 2),
  name: "tr-2",
)
>>>set-style(turnout: (fill: white, stroke: none))
turnout("tr-1.2")
>>>
>>>for (a, role, pos, anchor) in ((180deg, "preferred", (.6, .1), "south"), (0deg, "alternative", (3.45, -.1), "north"), (45deg, "preferred", (2.6, 1.05), "east"), (225deg, "alternative", (1.5, -.85), "west")) {
>>>  let c = if role == "preferred" { blue } else { green }
>>>  line((2, 0), (rel: (a, .9)), stroke: 3pt + c)
>>>  content(pos, text(fill: c, role), anchor: anchor, padding: .05)
>>>}
>>>arc((2, 0), start: 6deg, stop: 39deg, radius: .7, anchor: "origin", stroke: (paint: purple, thickness: 1.5pt, dash: "dashed"))
>>>arc((2, 0), start: 186deg, stop: 219deg, radius: .7, anchor: "origin", stroke: (paint: purple, thickness: 1.5pt, dash: "dashed"))
>>>content((4, 1), text(size: 6pt)[tr-1], anchor: "west", padding: .1)
>>>content((4, 0), text(size: 6pt)[tr-2], anchor: "west", padding: .1)
>>>circle((2, 0), radius: .15, fill: orange, stroke: none)
```)

== Draw function

The following turnout symbol draws a bar along the alternative leg of each short gap:

#example(```typc
let bar = (
  default-styles: (stroke: 4pt),
  draw: (turnout, ..styles) => {
    for gap in turnout.short-gaps {
      let angle = gap.alternative.angle
      line((0, 0), (angle, .7), ..styles)
    }
  },
)

track((), (east: 4), name: "tr-1")
track("tr-1.1", (north-east: 1), (east: 2))
turnout("tr-1.1", symbol: bar)

track((5, 0), (east: 4), name: "tr-2")
track("tr-2.1", (north-east: 1), (east: 2))
track("tr-2.1", (south-east: 1), (east: 2))
turnout("tr-2.1", symbol: bar, stroke: red)
```)

The library calls `draw` with the center of the turnout as the origin. The symbol is not rotated: all angles in the data are absolute, as in the previous sections. The symbol determines its own shape and size.

This happens whenever the legs match one of the four gap sequences. If the turnout is placed before some of its tracks, `draw` may be called more than once: first with the legs available so far, then again when later tracks add legs. Anything drawn by an earlier call remains on the canvas. Each call comes after the track that added the last legs, so the symbol lies on top of all tracks of its turnout and can cover a part of every leg.

For the simple turnout from the section Legs, with `tr-1` running east and `tr-2` branching off to the north-east, `draw` receives:

```typc
let (east, north-east, west) = (
  (angle: 0deg, track: "tr-1", through: true, role: "preferred"),
  (angle: 45deg, track: "tr-2", through: false, role: "alternative"),
  (angle: 180deg, track: "tr-1", through: true, role: none),
)
(
  legs: (east, north-east, west),
  short-gaps: (
    (legs: (east, north-east), preferred: east, alternative: north-east),
  ),
)
```

/ legs: All legs of the turnout, sorted by angle.

/ short-gaps: All short gaps of the turnout, sorted by the angle of their first leg.

Each leg has four attributes:
- `angle`: the direction of the leg, in the range [0°, 360°).
- `track`: the name of its track, or `none` if the track has no name.
- `through`: whether the leg is a through leg.
- `role`: `"preferred"`, `"alternative"`, or `none` if the leg does not bound a short gap.

Each short gap has three attributes:
- `legs`: its two legs, in counterclockwise order.
- `preferred`: its preferred leg.
- `alternative`: its alternative leg.

The legs of a short gap are the same dictionaries as in `legs`. A leg that bounds two short gaps, such as the through leg of a three-way turnout, appears in both.

A turnout symbol should iterate over the short gaps instead of assuming a fixed number of them.

= Sets of symbols

A set of symbols gives the elements a common look, for example that of a standard. The set is chosen with the line that imports the elements:

```typc
import railtoolkit-trackschematics.generic: *
```

A second import line can take single elements from another set, because a later import takes precedence over an earlier one.

== Structure

Each set is a folder in `src/symbols/`, named after the set. It contains:

/ Symbol files: One file per symbol, for example `turnout.typ`, with its documentation for tidy. A drawing helper that only this symbol needs is defined in the same file. A symbol file may export such helpers, so that they can be tested on their own.

/ set.typ: The elements of the set, with its symbols bound to them, and nothing else.

`lib.typ` exports the model as `model` and each set under its name, one line per set. The user manual shows the documentation of the symbol files of each set listed in `symbol-sets` in `manual.typ`.

Every set exports the elements `track`, `track-end` and `turnout`, so that a track schematic written for one set also compiles with another. For an element without a symbol of its own, a set passes on the element of `generic`.

A track schematic imports `set.typ` with `*`, so it must export nothing else. Typst exports every name of a module, including the names that it imports, and these could hide names of CeTZ in the track schematic. `set.typ` therefore binds the elements in a block, so that its imports stay inside. The block returns the elements by name. This is the set `generic`:

// The binding, without the header comment of the file
#let set-source = read("/src/symbols/generic/set.typ")
#raw(set-source.slice(set-source.position("#let (")), lang: "typ", block: true)

`model.bind` gives an element the symbol of the set: here the track draws with the line, the end of a track with the bracket, and the turnout with the triangle when `symbol` is not given or is `auto`, and a symbol given to the element takes its place. A further symbol is bound in the same way to the parameter that it is named after: here `_end-symbol` gives the track the bracket for its ends. A parameter whose name starts with `_` is only for sets, and the user manual leaves it out. The elements of `model` belong to no set, so they need a symbol: without one they stop with an error.

== Imports

The imports keep the model and the symbols apart, and only `set.typ` brings them together.

- A symbol file imports only `cetz` (from `utils/init.typ`), symbols of other sets, and helpers from `utils/` that work without the context of the canvas. It never imports `model.typ`, `types.typ` or `utils/turnouts.typ`, the logic of the turnout: everything a symbol needs to know about its element comes with the data that `draw` is given.
- `set.typ` imports `model.typ`, the symbols of its set, and other sets.
- `model.typ` imports no set and no symbol, so the model does not depend on any look.

= Writing a set

A set for a standard that no set covers yet is added to the package in five steps. The set `open-turnout` is an example of each of them:

+ A folder `src/symbols/<set>/` with one file per symbol of its own, each with its documentation for tidy: what the symbol shows, for example after which standard, and its styles with their defaults.
+ `set.typ` in that folder, built as described below.
+ A line in `lib.typ` that exports the set under its name.
+ A test in `tests/symbols/<set>/` for each symbol, which calls its `draw` with data written by hand, and the set in the test `symbols/sets`, which checks the elements that each set exports.
+ A line in `symbol-sets` in `manual.typ` with the set and its symbol files, so that the user manual shows them.

== set.typ

The `set.typ` of a new set is built like the one of `generic` (see Sets of symbols): it binds each symbol of the set to its element with `model.bind`. The other elements come from `generic`, so that they look as in `generic`. The block therefore starts with all elements of `generic`, `..dictionary(generic)`, and then names only the elements that the set draws differently. A set with a symbol of its own for the ends binds it to `track-end`, and also to `track` with `_end-symbol`, because a track draws the ends given to it as a kind, such as `ends: "buffer-stop"`, with that symbol.

The following example builds a set with the symbol `ring` for the turnout and draws with it. In place of the first import and the definition of `ring`, the block in `set.typ` imports `/src/model.typ`, `/src/symbols/generic/set.typ` as `generic`, and the symbol files of the set.

#example(dir: ttb, ```typc
// The set
let (track, track-end, turnout) = {
  import railtoolkit-trackschematics: model, generic

  let ring = (
    default-styles: (stroke: 1pt),
    draw: (turnout, ..styles) => {
      cetz.draw.circle((0, 0), radius: .2, ..styles)
    },
  )

  // The elements of generic, with ring
  (..dictionary(generic), turnout: model.bind(model.turnout, ring))
}

// A track schematic drawn with the set
track((), (east: 4), name: "tr-1")
track("tr-1.1", (north-east: 1), (east: 2))
turnout("tr-1.1")

track((5, 0), (east: 4), name: "tr-2")
track("tr-2.1", (north-east: 1), (east: 2))
track("tr-2.1", (south-east: 1), (east: 2))
turnout("tr-2.1")
```)
