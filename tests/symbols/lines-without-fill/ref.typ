#set page(width: auto, height: auto, margin: 1em)

#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/tests/util.typ": cetz

// The pictures of test.typ, without a fill of the canvas
#let picture(set-of-symbols) = cetz.canvas({
  import set-of-symbols: *
  cetz.draw.set-style(turnout: (fill: black))

  track((0, 0), (east: 2), (north-east: 1), (east: 2), (south-east: 1), start: "]", end: "]--")
  track((1, 0), (south-east: 1), (east: 2))
  turnout((1, 0))
})

#picture(railtoolkit-trackschematics.generic)

#picture(railtoolkit-trackschematics.extended)
