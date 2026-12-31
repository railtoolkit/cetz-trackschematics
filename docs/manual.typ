#import "@preview/tidy:0.4.3"
#import "@preview/cetz:0.5.2"

#import "/src/lib.typ" as railtoolkit-trackschematics
#import "common.typ": package, setup, example, warning, glossary

#show: setup.with(title: [RailToolKit track schematics])

#let docs = tidy.parse-module(
  read("/src/elements.typ"),
  name: "Drawing elements",
  // The glossary links to the elements by these labels, such as element-track()
  label-prefix: "element-",
  require-all-parameters: true,
  scope: (
    cetz: cetz,
    railtoolkit-trackschematics: railtoolkit-trackschematics,
  ),
)

#let t(type) = {
  tidy.styles.default.show-type(type, style-args: (colors: tidy.styles.default.colors))
}

#let t-raw(content) = text(font: "DejaVu Sans Mono", size: 0.8em, content)

#align(center)[
  #image("railtoolkit-logo.svg", width: 75%, alt: "RailToolKit")
  #show title: set text(size: 2.2em)
  #title[track schematics]

  #text(size: 1.2em, package.description)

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

= Coordinates

The package uses the coordinates of CeTZ, so every coordinate of the #link("https://cetz-package.github.io/docs/basics/coordinate-systems/")[CeTZ documentation] works here too.
For @track:pl it adds three forms: a @direction, a @position on a @track, and a @direction up to another @track.

== Directions <directions>

#grid(
  columns: (1fr, 1fr),
  align: (left, center),
  [
    A @direction goes a number of units from the previous point.
    For example #t-raw[(east: 2)] goes two units east, the same as #t-raw[(rel: (2, 0))].
    On a diagonal it goes as many units along each axis: #t-raw[(north-east: 1)] is #t-raw[(rel: (1, 1))].
  ],
  [
    #cetz.canvas({
      import cetz.draw: *
      import railtoolkit-trackschematics.generic: *

      hide(track((0, 0), (1, 0)))

      for dir in ("north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west") {
        line((0, 0), ((dir): 1), mark: (end: ">", fill: black), name: dir)
        content((rel: ((dir): -.15)), [#dir], padding: 0em)
      }
    })
  ],
)

#t-raw[(#t("key"): #t("number"))]

#t("key"): one of the eight @direction:pl: #t-raw[north, north-east, east, south-east, south, south-west, west, north-west]. \

#example(```typc

track(
  (),
  (east: 7),
  (north-east: 1),
  (north: 1),
  (north-west: 1),
  (west: 1),
  (south-west: 3)
)
>>>
>>>set-style(mark: (end: ">"), fill: purple, stroke: (dash: "dashed", paint: purple), content: (padding: .25))
>>>
>>>line((0,-.25), (east: 7), name: "e")
>>>line((rel: (.25, .1)), (north-east: 1), name: "ne")
>>>line((rel: (0, .25)), (north: 1), name: "n")
>>>line((rel: (-.1, .1)), (north-west: 1), name: "nw")
>>>line((rel: (-.25, 0)), (west: 1), name: "w")
>>>line((rel: (-.25, -.1)), (south-west: 3), name: "sw")
>>>
>>>content("e", [(east: 7)], anchor: "north")
>>>content("ne", [(north-east: 1)], anchor: "north-west")
>>>content("n", [(north: 1)], anchor: "west")
>>>content("nw", [(north-west: 1)], anchor: "south-west")
>>>content("w", [(west: 1)], anchor: "south")
>>>content("sw", [(south-west: 3)], anchor: "south-east")
```)

== Positions on a track <positions-on-a-track>

A @position is a point on a @track, given by the name of the @track and a number.
It places an @element on the @track, such as a @turnout or a circle of CeTZ.

#t-raw[#t("str").#t("int")] or #t-raw[(name: #t("str"), anchor: #t("number"))]

It is written like an anchor of CeTZ, but the number counts the steps of the grid along the @track, also on a diagonal, and not the length.
@position:cap 1 of a @track from (1, 1) to (2, 2) is its @track-end at (2, 2), and not the point at a length of 1 along the line.

The short form takes a whole number, because a dot separates the parts of a name.
A @position with decimals needs the long form, for example #t-raw[(name: "tr-1", anchor: 1.5)].

The anchors #t-raw[start] and #t-raw[end] of a @track work too.

A @track in a group is reached with the name of the group in front, like every element of CeTZ:
#t-raw["group.tr-1.2"] or #t-raw[(name: "group", anchor: ("tr-1", 1.5))].


#example(```typc
>>> set-style(circle: (radius: .15, stroke: none))
track(
  (), (east: 3),
  (north-east: 2), (east: 3),
  name: "tr-1",
)
circle("tr-1.start", fill: red)
circle("tr-1.1", fill: purple)
// The long form
circle(
  (name: "tr-1", anchor: 4),
  fill: orange
)
circle("tr-1.end", fill: green)
>>>
>>>set-style(mark: (start: "o", end: ">"), stroke: (dash: "dashed"), content: (padding: .5em))
>>>line((rel: (0,0) , to: "tr-1.start"), (rel: (0,0) , to: "tr-1.1"), mark: (fill: purple), stroke: purple, name: "purple")
>>>line((rel: (0,-.2) , to: "tr-1.start"), (east:3), (rel: (.2,-.1) , to: "tr-1.4"), mark: (fill: orange), stroke: orange, name: "orange")
>>>line((rel: (0,.2) , to: "tr-1.start"), (east:3), (north-east: 2), (rel: (0,.2) , to: "tr-1.end"), mark: (fill: green), stroke: green, name: "green")
>>>
>>>content("tr-1.start", [start], anchor: "south")
>>>content("purple.end", [1], anchor: "north")
>>>content("orange.end", [4], anchor: "north")
>>>content("green.end", [end], anchor: "south")
```)

#example(```typc
>>> set-style(circle: (radius: .15, stroke: none))
// A track in a group that is moved up
group(name: "station", {
  translate((0, 1))
  track(
    (0, 0), (east: 2),
    (north-east: 2), (east: 2),
    name: "tr-1",
  )
})
circle("station.tr-1.3", fill: purple)
// Decimals need the long form
circle(
  (name: "station", anchor: ("tr-1", 3.5)),
  fill: orange,
)
```)

== Up to another track

A @direction with the name of a @track in place of the number goes from the previous point in that @direction until it meets the @track.

#t-raw[(#t("key"): #t("str"))]

#t("key"): one of the eight @direction:pl: #t-raw[north, north-east, east, south-east, south, south-west, west, north-west]. \
#t("str"): the name of a @track.

#example(```typc
track((), (east: 7), name: "tr-1")
track(
  (0, 1), (east: 1), (south-east: "tr-1"),
)
>>>
>>>set-style(mark: (end: ("|", ">"), start: "|"), fill: purple, stroke: (dash: "dashed", paint: purple), content: (padding: .25))
>>>
>>>line((rel: (.1, .1), to: (1,1)), (south-east: 1))
>>>line((), (south-east: 1), stroke: gray, mark: none)
```)

// An example in the documentation of an element does not break across pages either
#let style = dictionary(tidy.styles.default)
= Drawing elements <drawing-elements>

#tidy.show-module(
  docs,
  first-heading-level: 1,
  show-module-name: false,
  show-outline: false,
  // A parameter that starts with _ is only for sets (see "Sets of symbols" in the
  // implementation manual)
  omit-private-parameters: true,
  style: (
    ..style,
    show-example: (..args) => block(breakable: false, (style.show-example)(..args)),
  ),
)

= Layers <layers>

A @track-schematic is a stack of layers, like transparent sheets lying on top of each other.
What is on a higher layer covers what is on a lower one, even if you draw it first.
The order in which you draw matters only within a layer, where the later drawing covers the earlier one.
The package chooses the layer for each @track, @track-end and @turnout.
By default, everything else that you draw goes on the top layer, the foreground.
From top to bottom, the base layers are:

/ foreground: Your own drawings, such as labels and extra symbols. The package draws nothing on it.

/ fittings: The @turnout:pl and the @track-end:pl, which are placed over the @track:pl.

/ tracks: The @track:pl of all @kind:pl.

/ background: What lies under the @track-schematic, such as a colored area. The package draws nothing on it.

A @set can have more layers that extend the base layers.
For example, the @set `extended` has the layer `changes` for what is new, removed or temporary during construction work.

To draw on a specific layer, put the drawing into the `layer()` function with the name of the layer, such as `"background"`.
The line that imports the @element:pl also imports `layer()`.

#warning[
  The function `on-layer()` of CeTZ does not move a @track, @track-end or @turnout.
  It moves only drawings that have no layer yet, but the package has already put these on their layers.
  They stay where they are, without an error message, so use `layer()` to move them.
]

#example(```typc
// On the foreground, so over the tracks
content(
  (2, 0),
  box(fill: white, inset: 3pt)[Station],
)
track((0, 0), (east: 4))
track((0, -1), (east: 4), kind: "secondary")
// On the background, so under the tracks
layer("background", rect(
  (0, -1.5), (4, .5),
  fill: yellow.lighten(80%), stroke: none,
))
```)

You can also put a @track, @track-end or @turnout into `layer()`, to move it to another layer.
A @track takes its @track-end:pl with it, but not its @turnout:pl.
For an example, see the @set `extended` on #ref(<example-of-changes>, form: "page").

= Settings <settings>

What applies to a whole @track-schematic can be set once with `set-style()`, instead of at every @element.
Under the name of an @element, it takes the styles of its @symbol, which depend on the @set (see the chapter @symbols).
For a @turnout, it also takes the parameter `strict`, which works in the same way with every @set.

A setting applies to everything that you draw after it in the same canvas or group.
An argument of an @element takes precedence over it.

#example(```typc
set-style(
  track: (stroke: blue),
  turnout: (fill: blue, strict: false),
)

track((0, 0), (east: 4), name: "tr-1")
track("tr-1.1", (north-east: 1), (east: 1))
turnout("tr-1.1")
// An argument takes precedence
track((0, -1), (east: 4), stroke: red)
```)

Several @track-schematic:pl can share their settings.
Give the settings a name, for example in a file of your own, and write this name at the start of each canvas:

```typ
#let settings = cetz.draw.set-style(turnout: (strict: false))

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *
  settings

  // The track schematic
})
```

= Symbols <symbols>

A @track-schematic shows what the railway is made of, such as @track:pl, their @track-end:pl and @turnout:pl, where they are and how they connect.
A @symbol says how an @element is drawn and which styles it takes.
The package keeps the two apart, because standards draw the same railway in different ways.

The @symbol:pl come in @set:pl.
The @set is chosen with the line that imports the @element:pl, for example `import railtoolkit-trackschematics.generic: *`.
Another @set in that line changes how the @track-schematic looks, but not what it shows.
The @kind:pl of @track:pl and @track-end:pl can differ from @set to @set: each section of this chapter lists those of its @set.
The examples in this manual import the @set `generic`.
To try another @set, change `generic` in that line, for example to `extended`.

A second import line takes single @element:pl from another @set, because a later import takes precedence over an earlier one:

```typc
import railtoolkit-trackschematics.generic: *
import railtoolkit-trackschematics.extended: turnout
```

A single @element can be drawn with a @symbol of its own, given with its parameter `symbol`.
The @kind:pl of the @element stay those of the @set that it is imported from.
Each @set has its @symbol:pl in `symbols`, such as `railtoolkit-trackschematics.extended.symbols.turnout`.
The chapter "Symbols" of the implementation manual describes how to write a @symbol.

@set:pl:cap for further standards are welcome in the package.
The chapter "Writing a set" of the implementation manual shows how to add one, and how to write one that stays outside the package.

Each section of this chapter shows one @set: its @symbol:pl, the styles they read, and its layers.
An @element that a section leaves out is drawn with the @symbol of the @set `generic`, such as the @track-end:pl of the @set `extended`.

// The sets of symbols, each with the files of its symbols. A new set is one line here.
#let symbol-sets = (
  generic: (
    "/src/symbols/generic/track.typ",
    "/src/symbols/generic/track-end.typ",
    "/src/symbols/generic/turnout.typ",
  ),
  extended: ("/src/symbols/extended/track.typ", "/src/symbols/extended/turnout.typ"),
)

#for (name, files) in symbol-sets {
  heading(level: 2, name)

  let parse(file) = tidy.parse-module(
    read(file),
    name: name,
    scope: (
      cetz: cetz,
      railtoolkit-trackschematics: railtoolkit-trackschematics,
    ),
  )

  // The documentation at the top of set.typ is about the layers of the set. tidy shows only
  // that of functions and variables, so it is shown like that of a variable.
  let layers = parse("/src/symbols/" + name + "/set.typ")
  layers.variables = ((name: "Layers", description: layers.description),)

  for docs in files.map(parse) + (layers,) {
    tidy.show-module(
      docs,
      first-heading-level: 2,
      show-module-name: false,
      show-outline: false,
      style: (
        ..style,
        show-example: (..args) => block(breakable: false, (style.show-example)(..args)),
      ),
    )
  }
}

// tidy reads @name in a doc comment as a link to the documentation of that name, if it
// documents one, such as @track. The manual does not link this way, and some terms of the
// glossary have such names. tidy looks the names up in its state tidy-definitions as it is
// at the end of the document, so emptying it here leaves every @name to the glossary.
#state("tidy-definitions").update((:))

= Glossary

The terms of the package and of the railway that this manual uses, by topic, with the place that defines them and the pages on which they occur.
Where the package uses a term of the railway differently, the entry says how, in a sentence that starts with _In this package_.
Terms of CeTZ, such as styles and anchors, are those of its documentation.

#glossary()
