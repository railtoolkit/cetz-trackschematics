#set page(width: auto, height: auto, margin: 1em)

#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/tests/util.typ": cetz

// CeTZ fills an open line that bends with the fill of the canvas. The lines of the symbols are
// tracks, ends and connections, not areas, so they stay without a fill. The turnout has a fill
// of its own, because its triangle does take that of the canvas.
#let picture(set-of-symbols) = cetz.canvas({
  import set-of-symbols: *
  cetz.draw.set-style(fill: red, turnout: (fill: black))

  track((0, 0), (east: 2), (north-east: 1), (east: 2), (south-east: 1), start: "]", end: "]--")
  track((1, 0), (south-east: 1), (east: 2))
  turnout((1, 0))
})

#picture(railtoolkit-trackschematics.generic)

#picture(railtoolkit-trackschematics.extended)
