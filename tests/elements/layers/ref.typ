#set page(width: auto, height: auto, margin: 1em)

#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/tests/util.typ": cetz

// The pictures of test.typ, drawn by hand in the order of the layers, from the bottom

#cetz.canvas({
  import cetz.draw: *

  line((0, 0), (3, 0), stroke: blue + 6pt)
  line((1, -1), (1, 1), stroke: red + 6pt)
  line((0, .5), (3, .5), stroke: green + 6pt)
})

#pagebreak()

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  track((0, 0), (east: 3), name: "tr-1")
  track((3, -1), (north: 2), stroke: red + 6pt)
  cetz.draw.circle((3, 0), radius: .3, stroke: none, fill: white)
})

#pagebreak()

#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  // Far below the layers of the package, in place of the background
  on-layer(-1000, rect((2, -.5), (3, .5), fill: yellow, stroke: none))
  track((0, 0), (east: 3), stroke: blue + 6pt)
  track((1, 0), (north-east: 1), stroke: blue + 6pt)
  track((2.5, -1), (north: 2), stroke: blue + 6pt)
  circle((1, 0), radius: .3, stroke: none, fill: white)
  circle((3, 0), radius: .3, stroke: none, fill: white)
  rect((.5, -.5), (1.5, .5), fill: green, stroke: none)
  rect((2.2, -.2), (2.8, .2), fill: green, stroke: none)
  rect((3.1, -.5), (3.6, .5), fill: green, stroke: none)
})

#pagebreak()

#cetz.canvas({
  import cetz.draw: *

  line((1, -1), (1, 0), stroke: red + 6pt)
  line((0, 0), (3, 0), stroke: blue + 6pt)
  circle((1, 0), radius: .3, stroke: none, fill: white)
})

#pagebreak()

#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  // Far below the layers of the package, in place of the background
  on-layer(-1000, line((0, 0), (3, 0), stroke: yellow + 20pt))
  track((1.5, -1), (north: 2), stroke: red + 6pt)
  track((0, 0), (east: 3), stroke: blue + 6pt)
})

#pagebreak()

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  track((0, 0), (east: 3), stroke: blue + 6pt)
  track((1.5, -1), (north: 2), stroke: red + 6pt)
})

#pagebreak()

#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  // Far below the layers of the package, in place of the background and the halo
  on-layer(-1000, rect((.5, -1.3), (3.5, 1.3), fill: luma(200), stroke: none))
  on-layer(-999, line((0, 0), (3, 0), stroke: yellow + 20pt))
  on-layer(-998, circle((1.5, 0), radius: .5, fill: green, stroke: none))
  track((1.5, -1), (north: 2), stroke: red + 6pt)
  track((0, 0), (east: 3), stroke: blue + 6pt)
})

#pagebreak()

#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  track((0, 0), (east: 3), stroke: 1pt)
  track((-1, 0), (0, 0))
  track((0, 0), (north-east: 1))
  circle((3, 0), radius: .3, stroke: none, fill: white)
  circle((0, 0), radius: .3, stroke: none, fill: white)
  circle((0, 0), radius: .1, fill: red, stroke: none)
  circle((3.15, 0), radius: .1, fill: green, stroke: none)
  circle((0, -.22), radius: .1, fill: blue, stroke: none)
})

#pagebreak()

#cetz.canvas({
  import cetz.draw: *

  line((.5, -1), (.5, 1), stroke: red + 6pt)
  line((1.5, -1), (1.5, 1), stroke: red + 6pt)
  line((3, -1), (3, 1), stroke: red + 6pt)
  line((2.3, 0), (2.3, -1), stroke: red + 6pt)
  line((0, 0), (3, 0), stroke: yellow + 20pt)
  line((0, 0), (3, 0), stroke: blue + 6pt)
  circle((3, 0), radius: .3, stroke: none, fill: white)
  circle((2.3, 0), radius: .3, stroke: none, fill: white)
})

#pagebreak()

#cetz.canvas({
  import cetz.draw: *

  line((1, 0), (2, 1), stroke: red + 6pt)
  line((0, 0), (2, 0), stroke: blue + 6pt)
  circle((1, 0), radius: .3, stroke: none, fill: green)

  circle((4, 0), radius: .3, stroke: none, fill: green)
  line((3, 0), (5, 0), stroke: blue + 6pt)
  line((4, 0), (5, 1), stroke: red + 6pt)
})

#pagebreak()

#cetz.canvas({
  import cetz.draw: *

  rect((.5, -.5), (1.5, .7), fill: green, stroke: none)
  line((-.5, .2), (1.5, .2), stroke: blue + 6pt)
  rect((0, 0), (1, 1), fill: yellow, stroke: none)
  line((-.5, .5), (1.5, .5), stroke: red + 6pt)
  circle((1.5, .2), radius: .1, fill: black)
  circle((1.5, -.5), radius: .1, fill: black)
})

#pagebreak()

#cetz.canvas({
  import cetz.draw: *

  circle((1, 0), radius: .3, stroke: none, fill: yellow)
  line((0, 0), (3, 0), stroke: blue + 6pt)
  line((1, 0), (2, 1), stroke: blue + 6pt)
  line((.5, -1), (.5, 1), stroke: red + 6pt)
  circle((3, 0), radius: .3, stroke: none, fill: yellow)
  line((3, -1), (3, 1), stroke: red + 6pt)
})

#pagebreak()

#cetz.canvas({
  import cetz.draw: *

  rect((.5, -.5), (3.5, .5), fill: yellow, stroke: none)
  line((0, 0), (3, 0), stroke: blue + 6pt)
  line((1, 0), (2, 1), stroke: blue + 6pt)
  line((1.1, -1), (1.1, 1), stroke: red + 6pt)
  line((2, -1), (2, 1), stroke: red + 6pt)
  line((3, -1), (3, 1), stroke: red + 6pt)
  circle((1, 0), radius: .3, stroke: none, fill: green)
  circle((3, 0), radius: .3, stroke: none, fill: green)
})

#pagebreak()

#cetz.canvas({
  import cetz.draw: *

  line((0, -1), (3, -1), stroke: 6pt)
  line((0, -.5), (3, -.5), stroke: 6pt)
  line((0, 0), (3, 0), stroke: green + 6pt)
  line((0, .5), (3, .5), stroke: red + 6pt)
  line((1, -1.5), (1, 1), stroke: blue + 6pt)
  rect((1.5, -1.5), (2, 1), stroke: none, fill: aqua)
  rect((2.3, -1.5), (2.8, 1), stroke: none, fill: yellow)
  line((.5, -1.5), (.5, 1), stroke: gray + 6pt)
  line((0, 1.5), (3, 1.5))
})

#pagebreak()

#cetz.canvas({
  import cetz.draw: *

  line((0, 0), (2, 0), stroke: 2pt)
  line((3, 0), (5, 0), stroke: gray + 2pt)
  line((6, 0), (8, 0), stroke: gray + 2pt)
  line((1, 0), (2, 1), stroke: 2pt)
  circle((1, 0), radius: .3, stroke: blue + 6pt, fill: aqua)
  circle((4, 0), radius: .3, stroke: gray)
  line((4, 0), (5, 1), stroke: blue + 2pt)
  circle((7, 0), radius: .3, stroke: green + 6pt)
  line((7, 0), (8, 1), stroke: blue + 2pt)
})
