#set page(width: auto, height: auto, margin: 1em)

#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/tests/util.typ": cetz

// The layer changes of extended: what is on its sublayers lies over the tracks, their ends
// and the turnouts, also if these are drawn later. ref.typ draws the same pictures
// by hand in the order of the layers, from the bottom.

#let disc = (
  default-styles: (fill: green),
  draw: (element, ..styles) => cetz.draw.circle((0, 0), radius: .35, stroke: none, ..styles),
)

// Changes drawn before the existing tracks, and from the top sublayer to the bottom one: what
// is temporary lies over what is new, and that over what is removed. A drawing on the
// foreground lies over them all.
#cetz.canvas({
  import railtoolkit-trackschematics.extended: *

  cetz.draw.circle((2, 0), radius: .2, stroke: none, fill: gray)
  layer("changes.temporary", track((2, -3), (north: 4), stroke: blue + 5pt))
  layer("changes.new", track((3, -2.5), (north-west: 3), stroke: green + 5pt))
  layer("changes.removed", for y in (0, -1, -2) {
    track((1, y), (east: 2), stroke: yellow + 5pt)
  })
  for y in (0, -1, -2) {
    track((0, y), (east: 4), stroke: red + 5pt)
  }
})

#pagebreak()

// Two states with a turnout at the same place. Each one is drawn from the tracks of its own
// group, and the later state covers the turnout and the end of the earlier one, whichever
// comes first in the code.
#let existing(track, track-end, turnout) = cetz.draw.group({
  track((0, 0), (east: 3), stroke: red + 5pt)
  track((1, 0), (north-east: 1), (east: 1), stroke: red + 5pt, end: track-end.with(symbol: disc))
  turnout((1, 0), symbol: disc)
})
#let changed(track, turnout) = cetz.draw.group({
  track((0, 0), (east: 2), stroke: blue + 5pt)
  track((1, 0), (north-east: 1), (east: 2), stroke: blue + 5pt)
  turnout((1, 0), symbol: disc, fill: yellow)
})

#for changes-first in (false, true) {
  cetz.canvas({
    import railtoolkit-trackschematics.extended: *

    if changes-first { layer("changes.new", changed(track, turnout)) }
    existing(track, track-end, turnout)
    if not changes-first { layer("changes.new", changed(track, turnout)) }
  })
}
