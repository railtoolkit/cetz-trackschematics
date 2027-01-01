#import "/tests/util.typ": cetz

#set page(width: auto, height: auto, margin: 5mm)

#cetz.canvas({
  import cetz.draw: *

  for point in ((0, 0), (2, 0), (4, 1)) {
    circle(point, radius: .1, fill: red, stroke: none)
  }
})

#cetz.canvas({
  import cetz.draw: *

  hide(line((0, 0), (4, 1)), bounds: true)
  circle((0, 0), radius: .1, fill: blue, stroke: none)
})
