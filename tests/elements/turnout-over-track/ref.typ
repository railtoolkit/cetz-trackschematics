#set page(width: auto, height: auto, margin: 1em)

#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/tests/util.typ": cetz

// The pictures of test.typ, drawn by hand: the disc of a turnout after the track that
// completes it, and again after a track that adds a leg

#let disc(center) = cetz.draw.circle(center, radius: .3, stroke: none, fill: white)

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  track((0, 0), (east: 2))
  track((1, 0), (north-east: 1))
  disc((1, 0))
})

#pagebreak()

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  track((0, 0), (east: 2))
  track((1, 0), (north-east: 1))
  disc((1, 0))
  track((1, 0), (south-east: 1))
  disc((1, 0))
})

#pagebreak()

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  track((1, 0), (north-east: 1))
  track((0, 0), (east: 2))
  disc((1, 0))
})

#pagebreak()

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  track((0, 0), (east: 2))
  track((1, 0), (north-east: 1))
  disc((1, 0))
  track((0, .15), (east: 2), stroke: red)

  track((3, 0), (east: 2))
  track((4, 0), (north-east: 1))
  disc((4, 0))
  track((3, .15), (east: 2), stroke: red)
})
