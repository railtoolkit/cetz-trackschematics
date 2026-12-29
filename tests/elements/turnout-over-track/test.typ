#set page(width: auto, height: auto, margin: 1em)

#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/tests/util.typ": cetz

// The symbol of a turnout lies on the layer fittings, over all its tracks, whatever the
// order in which the turnout and its tracks are drawn, and also over a track that adds no
// leg. The symbol is a white disc, so what lies on top shows; ref.typ draws the tracks and
// the disc by hand, the disc last.

#let disc = (
  default-styles: (fill: white),
  draw: (turnout, ..styles) => cetz.draw.circle((0, 0), radius: .3, stroke: none, ..styles),
)

// Placed before its tracks: the second track completes it
#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  turnout((1, 0), symbol: disc)
  track((0, 0), (east: 2))
  track((1, 0), (north-east: 1))
})

#pagebreak()

// A three-way turnout placed before its tracks: drawn after the second track and again
// after the third, which adds a leg
#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  turnout((1, 0), symbol: disc)
  track((0, 0), (east: 2))
  track((1, 0), (north-east: 1))
  track((1, 0), (south-east: 1))
})

#pagebreak()

// The track that completes it is the one that runs through the center
#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  turnout((1, 0), symbol: disc)
  track((1, 0), (north-east: 1))
  track((0, 0), (east: 2))
})

#pagebreak()

// Placed after its tracks, and a later track that adds no leg lies under it, also when the
// turnout was placed before its tracks
#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  track((0, 0), (east: 2), name: "tr-1")
  track("tr-1.1", (north-east: 1))
  turnout("tr-1.1", symbol: disc)
  track((0, .15), (east: 2), stroke: red)

  turnout((4, 0), symbol: disc)
  track((3, 0), (east: 2))
  track((4, 0), (north-east: 1))
  track((3, .15), (east: 2), stroke: red)
})
