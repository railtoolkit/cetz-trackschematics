#import "common.typ": package, setup, example, glossary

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

// The glossary finds the manual that defines a term by a label, so these labels are not those
// of the user manual, such as layers
= Symbols <rules-for-symbols>

How an @element looks is up to its @symbol. A @symbol is a dictionary with these entries, and no others:

/ kinds: Optional, and only for an @element with @kind:pl, which are the @track and the @track-end: its @kind:pl, from the most important to the least, each by its name with a label that error messages show, such as `(main: "main track", secondary: "secondary track")` in the @set `generic`. They include the default @kind of the @element, `"main"` for a @track and `"buffer-stop"` for a @track-end. Without `kinds`, the @symbol has the default @kind only.

/ short-forms: Optional, and only for the @track-end: short names of @kind:pl, each with the @kind of the @symbol that it stands for, such as `("]": "buffer-stop")`. A short name is not the name of a @kind.

/ default-styles: The styles that the @symbol reads, with their default values. A style without a meaningful default is set to `auto` or `none`. A style cannot have the name of a parameter of the @element, such as `strict` of the @turnout, because the @element takes that argument itself.

/ draw: The function that draws the @element. It receives the data of the @element as its first argument and the styles as named arguments.

`symbol-set()` checks the symbols of a @set against these rules (see @sets-of-symbols).

An @element draws with the @symbol that its @set binds to it (see @sets-of-symbols), or with a @symbol given to it with the parameter `symbol`. The @track, the @track-end and the @turnout have @symbol:pl. The @kind:pl of an @element are always those of the @symbol of its @set. A @symbol given with `symbol` draws the @element, but does not change its @kind:pl.

The styles passed to `draw()` are exactly those listed in `default-styles`. An argument of the @element takes precedence over `set-style()` for the @element, for example `set-style(track: ...)`, which takes precedence over the default. Other styles are not passed, so `draw()` can declare its styles as named parameters. As everywhere in CeTZ, a style set to `auto` takes the value set for the whole canvas, for example with `set-style(fill: blue)`. CeTZ also fills an open line that bends, so a @symbol draws a line with `fill: none`. A fill of `auto` without a fill for the whole canvas becomes the color of the stroke of the canvas. A stroke of `auto` for a @turnout stays `auto`, so that its @symbol can take it from the @track:pl of its @leg:pl.

The data is the interface between the package and the @symbol:pl. Future versions may add attributes, while renaming or removing one is a breaking change. A @symbol should therefore read only the attributes it needs.

= Layers <layers-of-a-set>

The chapter "Layers" of the user manual describes the base layers.
A @symbol does not choose the layer that it draws on.
The @set does: in `symbol-set()`, it lists its layers from the top, each with the @element:pl on it and their @symbol:pl.
This is an excerpt from the `set.typ` of the @set `extended`:

```typc
import "/src/sets.typ": symbol-set
// The symbols, each named after its element and the set that it comes from
import "/src/symbols/extended/track.typ": track as track-extended
import "/src/symbols/generic/track-end.typ": track-end as track-end-generic
import "/src/symbols/extended/turnout.typ": turnout as turnout-extended

symbol-set(
  foreground: none, // top layer: nothing from the set
  changes: ( // next lower layer: sublayers with their styles
    temporary: (stroke: blue, fill: blue), // top sublayer
    new: (stroke: red, fill: red), // next lower sublayer
    removed: (stroke: yellow, fill: yellow), // bottom sublayer
  ),
  fittings: ( // next lower layer: elements
    track-end: track-end-generic, // element, symbol imported from the set generic
    turnout: turnout-extended, // element, symbol imported from the set extended
  ),
  tracks: ( // next lower layer: elements
    track: track-extended, // element, symbol imported from the set extended
  ),
  background: none, // bottom layer: nothing from the set
)
```

The value of a layer says what is on it.
@element:pl:cap and sublayers are written the same way, and only their names tell them apart:

/ Elements: The names `track`, `track-end` and `turnout`, each with the @symbol of this @element, as on the layer `fittings`. An @element lies on one layer only.

/ Sublayers: Any other names, from the top, each with the styles of this sublayer, as on the layer `changes`. A layer with sublayers has no @element:pl. What a @track-schematic draws on the sublayer `changes.new` takes these styles, as if they were set there with `set-style()`: the stroke for lines, the fill for areas. A sublayer without styles has the value `(:)`.

/ None: Nothing from the @set, as on the layer `foreground`. The layer is there for what a @track-schematic draws itself.

Every @set has the four base layers in this order, with `foreground` at the top.
Layers of its own, such as `changes`, can be anywhere below `foreground`.
The name of a layer or sublayer has no dot, because the dot separates the two.

The base layers of all @set:pl lie in the same place, so a @track-schematic can mix @element:pl of several @set:pl.
Each @set places its other layers for itself.

Only a @symbol that is written in a @track-schematic can put a part of what it draws on another layer, with the function `layer()` that the @track-schematic imports.

= Track symbol

A @track @symbol draws how a @track looks, for example as a line. Everything else about the @track stays with the package, whatever the @symbol draws:

- The @position:pl and anchors of the @track, such as `"tr-1.2"` and `"tr-1.end"`, are those of a line through its points.
- Its @track-end:pl, such as a @buffer-stop, are drawn after the @symbol, with a @symbol of their own (see @track-end-symbol).
- The @turnout:pl that the @track completes lie over it (see @layers-of-a-set).
- The @track counts for the size of the canvas, also where the @symbol draws nothing.

The package calls `draw()` once for each @track. The @symbol draws in the frame of the @track, at the points as they are given. The following @symbol draws a @track as a line with a ring at each of its points:

#example(```typc
let marked = (
  default-styles: (stroke: 1pt),
  draw: (track, ..styles) => {
    let points = track.points
    line(..points, ..styles, fill: none)
    for point in points {
      circle(point, radius: .1, ..styles)
    }
  },
)

track(
  (), (east: 2), (north-east: 1), (east: 1),
  name: "tr-1", symbol: marked,
)
track(
  "tr-1.1", (south-east: 1), (east: 2),
  symbol: marked,
)
```)

For the first of these @track:pl, `draw()` receives:

```typc
(name: "tr-1", points: ((0, 0, 0), (2, 0, 0), (3, 1, 0), (4, 1, 0)), kind: "main")
```

/ name: The name of the @track, or `none` if it has no name.

/ points: Its points, in the order given, as coordinates `(x, y, z)`.

/ kind: Its @kind, one of the @kind:pl of its @set, such as `"main"`, the default (see `track()` in the user manual).

The styles in `default-styles` of a @track @symbol are those for every @kind. Under the style `kind`, the @symbol gives a @kind values of its own, such as `kind: (main: (stroke: 2pt), secondary: (stroke: 1pt))` in the @set `generic`, and `set-style()` can set them too (see `track()` in the user manual). The names under `kind` are @kind:pl of the @symbol, and a @kind without values takes the styles for every @kind. For a @track, the values of its @kind replace those for every @kind, a stroke only in the parts that it gives, and the other styles stay as they are. Arguments of the @track still take precedence. The style `kind` itself is not passed to `draw()`.

= Track end symbol <track-end-symbol>

A @track-end @symbol draws how a @track-end looks, for example a @buffer-stop. The package finds the @track that starts or ends at the point of the @track-end, the one drawn last if several do, and calls `draw()` once for each @track-end. The @track-end is the origin, and the @symbol is turned away from its @track: the @track runs towards negative x, and positive x points beyond the @track-end. So a @symbol that is drawn for one direction fits every direction.

The following @symbol draws a @track-end as a bar across the @track, longer on a @main-track:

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

For the @track-end at the last point of `tr-1`, `draw()` receives:

```typc
(
  kind: "buffer-stop",
  anchor: "end",
  track: (name: "tr-1", points: ((-3, 0, 0), (0, 0, 0)), kind: "main"),
)
```

/ kind: The @kind of the @track-end, always in full, for example `"buffer-stop"` also where `"]"` was given (see the parameter `kind` of `track-end()` in the user manual).

/ anchor: Where the @track-end is on its @track: `"start"` or `"end"`.

/ track: Its @track, with the attributes that a @track @symbol receives, but with the points in the frame of the @track-end.

= Turnout symbol

A @turnout @symbol draws a @turnout from the @track:pl that the package detects at it. This chapter introduces the terms used to describe them: the center, the @leg:pl, the @gap:pl, the @short-gap:pl, and the @role:pl. The last section, @draw-function, describes the data that a @turnout @symbol receives.

Except in the last section, the figures show only the @track:pl; the @turnout @symbol:pl are omitted.

== Legs <legs>

A @turnout is positioned at a specific point, called its _center_.
The package examines the @track:pl connected to this point to identify the @turnout's _legs_.

#example(```typc
track((), (east: 4), name: "tr-1")
track(
  "tr-1.2", (north-east: 1), (east: 1),
  name: "tr-2",
)
// The center would be "tr-1.2"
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

/ Center: The point passed to @turnout.

/ Track: A @track that ends at, starts at, or runs through the center.

/ Leg: A part of a @track extending away from the center in one direction.
- A @track that starts or ends at the center contributes one @leg.
- A @track that runs through or bends at the center contributes two @leg:pl.
- Two overlapping @track:pl contribute two @leg:pl.
The direction of a @leg is defined by the direction of its first segment at the center. It is expressed as an angle measured counterclockwise from east, in the range [0°, 360°). For example, south-east is 315°, not −45°.

@leg:cap directions are absolute: they do not depend on the other @leg:pl or on how the @turnout is used.

/ Through leg: A @leg with another @leg opposite it, 180° away. The two @leg:pl make a straight line through the center, also when they belong to two @track:pl. Any other @leg is a _diverging leg_.

== Gaps <gaps>

#example(```typc
track((), (east: 4), name: "tr-1")
track(
  "tr-1.2", (north-east: 1), (east: 1),
  name: "tr-2",
)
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

/ Gap: The angle between two consecutive @leg:pl when going around the center. A @turnout has as many @gap:pl as @leg:pl, and the sum of all @gap:pl is always 360°. A @gap of 180° represents a side of the center with no @leg.

/ Short gap: The smallest @gap of a @turnout. A @turnout has either one or two @short-gap:pl. In this example, the @short-gap is 45°.

When going around the center, the @gap:pl of a @turnout must follow one of these four patterns:
- 45°, 135°, 180°: @simple-turnout:cap
- 90°, 135°, 135°: @symmetric-turnout:cap
- 45°, 45°, 135°, 135°: @three-way-turnout:cap
- 45°, 135°, 45°, 135°: @slip:cap
The order of the @gap:pl matters. For example, a @slip and a @three-way-turnout have the same @gap angles (two @gap:pl of 45° and two of 135°), but arranged differently: in a @slip, the @short-gap:pl alternate with the larger @gap:pl; in a @three-way-turnout, the two @short-gap:pl are adjacent.

A pattern can start at any @gap and be read in either direction. This means that @turnout:pl can be rotated or mirrored without changing their pattern. The absolute angles of the @leg:pl change, but the @gap:pl remain the same.

Two @leg:pl pointing in the same direction create a @gap of 0°, which is not valid for a @turnout. Any other arrangement of @leg directions that does not match one of the four patterns above is also invalid.

== Roles <roles>

The two @leg:pl bounding a @short-gap have different @role:pl. @leg:pl:cap outside the @short-gap:pl have no @role.

/ Preferred leg: The @leg to which the @turnout is set in its normal position.

/ Alternative leg: The other @leg bounding the same @short-gap.

Each @short-gap has exactly one @preferred-leg and one @alternative-leg. A @leg that bounds two @short-gap:pl has the @role alternative if it is the @alternative-leg of either. @symbol:pl:cap can use these @role:pl to distinguish between the @leg:pl.

The @role:pl are determined by applying the following rules in order. The first rule that determines the @role:pl takes precedence:

- If exactly one of the two @leg:pl belongs to a @track named in the `preferred` parameter of `turnout()`, that @leg is the @preferred-leg. `preferred` accepts either a @track name or a list of @track names. Names that do not match any @track have no effect.
- If exactly one of the two @leg:pl is a @through-leg, the other @leg is the @alternative-leg.
- If both @leg:pl are @through-leg:pl, or neither is, the @leg belonging to the @track drawn later is the @alternative-leg. If both @leg:pl belong to the same @track, the @leg pointing towards the `end` of the @track is the @alternative-leg.

Naming the @track:pl of both @diverging-leg:pl of a @three-way-turnout is an error (see `preferred` in the user manual), so a @symbol never gets a @three-way-turnout with both @diverging-leg:pl preferred.

@symbol:pl:cap can rely on the order of these rules: a @through-leg is preferred over a @diverging-leg, even if the @diverging-leg belongs to the @track drawn first.

The figures illustrate the @role:pl for all four patterns, with two examples also showing the effect of `preferred`. @preferred-leg:pl:cap are shown in blue, @alternative-leg:pl in green, and @leg:pl without a @role remain black. Dashed arcs indicate the @short-gap:pl.

// A term stays on the page of the figure that follows it
#[
#show terms: set block(sticky: true)

/ Simple turnout: Has one @short-gap. One of its @leg:pl is a @through-leg, so the @diverging-leg is the @alternative-leg.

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

/ Symmetric turnout: Has one @short-gap. Both @leg:pl are @diverging-leg:pl, so the @leg belonging to the @track drawn later is the @alternative-leg.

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

/ Symmetric turnout with `preferred: "tr-2"`: By default, the @leg belonging to the @track drawn later (`tr-2`) is the @alternative-leg. The `preferred` parameter overrides this rule and makes the @leg of `tr-2` the @preferred-leg.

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

/ Three-way turnout: Has two @short-gap:pl that share one @leg. This @leg is a @through-leg, so it is the @preferred-leg of both @short-gap:pl.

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

/ Three-way turnout with `preferred: "tr-3"`: The @leg of `tr-3` is the @preferred-leg of its @short-gap, so the @through-leg is the @alternative-leg there. In the other @short-gap, the @through-leg is still preferred over the @diverging-leg, but its @role is alternative. The @leg:pl are thus ranked: the @leg of `tr-3`, the @through-leg, the @leg of `tr-2`.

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

/ Slip: Has two @short-gap:pl, and every @leg belongs to a @track that runs straight through the center. In both @gap:pl, the @leg of the @track drawn later (`tr-2`) is the @alternative-leg.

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

/ Slip with bending tracks: Both @track:pl bend at the center, so each @leg has an opposite @leg on the other @track. All @leg:pl still count as @through-leg:pl. Therefore, the @leg belonging to the @track drawn later (`tr-2`) is the @alternative-leg in each @short-gap.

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

]

== Draw function <draw-function>

The following @turnout @symbol draws a bar along the @alternative-leg of each @short-gap:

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

The package calls `draw()` with the center of the @turnout as the origin. The @symbol is not rotated: all angles in the data are absolute, as in the previous sections. The @symbol determines its own shape and size.

This happens whenever the @leg:pl match one of the four patterns. If the @turnout is placed before some of its @track:pl, `draw()` may be called more than once: first with the @leg:pl available so far, then again when later @track:pl add @leg:pl. Anything drawn by an earlier call remains on the canvas. The @symbol lies over all @track:pl (see @layers-of-a-set), so it can cover a part of every @leg.

For the @simple-turnout from the section @legs, with `tr-1` running east and `tr-2` branching off to the north-east, `draw()` receives:

```typc
let tr-1 = (name: "tr-1", points: ((-2, 0, 0), (2, 0, 0)), kind: "main")
let tr-2 = (name: "tr-2", points: ((0, 0, 0), (1, 1, 0), (2, 1, 0)), kind: "main")
let (east, north-east, west) = (
  (angle: 0deg, track: tr-1, through: true, role: "preferred"),
  (angle: 45deg, track: tr-2, through: false, role: "alternative"),
  (angle: 180deg, track: tr-1, through: true, role: none),
)
(
  legs: (east, north-east, west),
  short-gaps: (
    (legs: (east, north-east), preferred: east, alternative: north-east),
  ),
)
```

/ legs: All @leg:pl of the @turnout, sorted by angle, regardless of the order in which the @track:pl were drawn.

/ short-gaps: All @short-gap:pl of the @turnout, sorted by the angle of their first @leg.

Each @leg has four attributes:
- `angle`: the direction of the @leg, in the range [0°, 360°).
- `track`: its @track, with the attributes that a @track @symbol receives, but with the points in the frame of the @turnout.
- `through`: whether the @leg is a @through-leg.
- `role`: `"preferred"`, `"alternative"`, or `none` if the @leg does not bound a @short-gap.

Each @short-gap has three attributes:
- `legs`: its two @leg:pl, in counterclockwise order.
- `preferred`: its @preferred-leg.
- `alternative`: its @alternative-leg.

The @leg:pl of a @short-gap are the same dictionaries as in `legs`. A @leg that bounds two @short-gap:pl, such as the @through-leg of a @three-way-turnout, appears in both.

A @turnout @symbol should iterate over the @short-gap:pl instead of assuming a fixed number of them.

= Sets of symbols <sets-of-symbols>

A @set of @symbol:pl gives the @element:pl a common look, for example that of a standard. The @set is chosen with the line that imports the @element:pl (see the chapter "Symbols" of the user manual).

== Structure

Each @set is a folder in `src/symbols/`, named after the @set. It contains:

/ Symbol files: One file per @symbol, for example `turnout.typ`, with its documentation for tidy. A drawing helper that only this @symbol needs is defined in the same file. A @symbol file may export such helpers, so that they can be tested on their own.

/ set.typ: The @element:pl of the @set, with its @symbol:pl bound to them, `layer()`, which draws on its layers (see @layers-of-a-set), and `symbols`, its @symbol:pl by @element. Nothing else. Its documentation lists these layers.

`lib.typ` exports `symbol-set()` and each @set under its name, one line per @set. The user manual shows the documentation of the @symbol files and of the `set.typ` of each @set listed in `symbol-sets` in `manual.typ`.

Every @set exports `track()`, `track-end()`, `turnout()` and `layer()`, so that a @track-schematic compiles with any @set that has the @kind:pl that it uses. It also exports `symbols`, from which another @set can take some, such as `generic.symbols.track-end` (see @sets-outside-the-package). An @element without a @symbol of its own takes the @symbol of the @set `generic`.

A @track-schematic imports `set.typ` with `*`, so it must export nothing else. Typst exports every name of a module, including the names that it imports, and these could hide names of CeTZ in the @track-schematic. `set.typ` therefore binds the @element:pl in a block, so that its imports stay inside. The block returns the @element:pl, `layer()` and `symbols` by name. This is the @set `generic`:

// The binding, without the comments at the top of the file
#let set-source = read("/src/symbols/generic/set.typ")
#raw(set-source.slice(set-source.position("#let (")), lang: "typ", block: true)

`symbol-set()` takes the layers of the @set with its @symbol:pl (see @layers-of-a-set), and returns the @element:pl, `layer()` and these @symbol:pl as `symbols`. It checks the layers, and each @symbol against the rules of the chapter @rules-for-symbols, and stops with an error that names the layer or the @element. `set.typ` imports each @symbol, named after its @element, with the name of the @set that it comes from added: `track: track-generic` gives the @element `track` the @symbol `track` of the @set `generic`. An @element draws with this @symbol unless another is given in its parameter `symbol`, and a @track draws the @track-end:pl given to it as a @kind with the @symbol bound to `track-end`. Each @element gets the @symbol:pl and the layers of its @set in its parameter `_set`, which the user manual leaves out. The @element:pl in `elements.typ` belong to no @set, so without a @symbol they stop with an error.

== Imports

Every file has one role, and the role says which files it may import.
This keeps the @element:pl and the @symbol:pl apart, and only the `set.typ` of a @set brings them together.

- A @symbol file imports only `cetz` (from `utils/cetz.typ`), @symbol:pl of other @set:pl, and helpers from `utils/`. It never imports the @element:pl, the files that put them onto the canvas, or `utils/turnouts.typ`, the logic of the @turnout: everything a @symbol needs to know about its @element comes with the data that `draw()` is given.
- `set.typ` imports `symbol-set()` from `sets.typ`, and the files of the @symbol:pl that it binds, also those of other @set:pl. It gets the @element:pl from `symbol-set()`.
- `elements.typ` imports no @set and no @symbol, so the @element:pl do not depend on any look.

The test `roles` checks the imports of every file.

= Writing a set

A @set for a standard that no @set covers yet is added to the package in five steps. The @set `extended` is an example of each of them:

+ A folder `src/symbols/<set>/` with one file per @symbol of its own, each with its documentation for tidy: what the @symbol shows, for example after which standard, and its styles with their defaults.
+ `set.typ` in that folder, built as described below.
+ A line in `lib.typ` that exports the @set under its name.
+ A test in `tests/symbols/<set>/` for each @symbol, which calls its `draw()` with data written by hand, and the @set in the test `symbols/sets`, which checks the @element:pl that each @set exports.
+ A line in `symbol-sets` in `manual.typ` with the @set and its @symbol files, so that the user manual shows them.

== set.typ

The `set.typ` of a new @set is built like the one of the @set `generic` (see @sets-of-symbols): it lists every @element with its @symbol on a layer in one call of `symbol-set()`. For an @element that looks as in the @set `generic`, it imports the @symbol file of that @set, as the @set `extended` does for the @track-end:pl.

A @set with @kind:pl of its own lists them in `kinds` of its @symbol (see @rules-for-symbols) and in the documentation of that @symbol, which the user manual shows. Its @track @symbol has values under the style `kind` for each @kind, in the same order, as in the @set `extended`.

A @set with layers of its own has a line for each of them in `symbol-set()` (see @layers-of-a-set).

The documentation at the top of `set.typ` lists all layers of the @set, from the top, with what lies on them, as in the @set `extended`, which also shows what its layer `changes` is for. An empty line follows it, because tidy takes it for the documentation of the code below otherwise.

== Sets outside the package <sets-outside-the-package>

A @set does not have to be part of the package, it can also be in a file of your own.
It is built with `symbol-set()` too, and the @track-schematic:pl import that file with `*`.

It takes the @symbol:pl that look the same from another @set, such as `generic.symbols.track-end`, and only has to define the others.
This one draws the @turnout as a ring and takes the other @symbol:pl from the @set `generic`:

#example(dir: ttb, ```typc
// The set
let (track, track-end, turnout, layer, symbols) = {
  import railtoolkit-trackschematics: symbol-set, generic

  let ring = (
    default-styles: (stroke: 1pt),
    draw: (turnout, ..styles) => {
      cetz.draw.circle((0, 0), radius: .2, ..styles)
    },
  )

  symbol-set(
    foreground: none,
    fittings: (
      track-end: generic.symbols.track-end,
      turnout: ring,
    ),
    tracks: (track: generic.symbols.track),
    background: none,
  )
}

// A track schematic drawn with it
track((), (east: 4), name: "tr-1", end: "]")
track("tr-1.1", (north-east: 1), (east: 2))
turnout("tr-1.1")

track((5, 0), (east: 4), name: "tr-2")
track("tr-2.1", (north-east: 1), (east: 2))
track("tr-2.1", (south-east: 1), (east: 2))
turnout("tr-2.1")
```)

In a file of its own, the @set also has to import CeTZ and the package.
It needs the version of CeTZ that the package uses, which is in `src/utils/cetz.typ`.

A @set outside the package can rely on the following. Renaming or removing any of it is a breaking change of the package:

- `symbol-set()`, and `symbols` of the @set:pl of the package
- the names of the base layers (see @layers-of-a-set)
- the entries of a @symbol (see @rules-for-symbols)
- the data that a @symbol receives (see the chapters on the @symbol:pl of the @track, the @track-end and the @turnout)

Everything else is private and can change at any time, such as the helpers in `utils/`.

The folder `docs/examples` shows the step from a @set of the package to one of your own. The example `basic` is drawn with the @set `generic`. The example `my-set` is the same @track-schematic, drawn with the @set in `set-loading-ramp.typ`, which extends the @set `generic` by a @kind of @track-end, and by a road on a layer of its own.

= Glossary

The terms of the package and of the railway that this manual uses, by topic, with the place that defines them and the pages on which they occur.
Where the package uses a term of the railway differently, the entry says how, in a sentence that starts with _In this package_.
Terms of CeTZ, such as styles and anchors, are those of its documentation.

#glossary()
