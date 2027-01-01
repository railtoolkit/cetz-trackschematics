#set page(width: auto, height: auto, margin: 1em)

#import "/tests/util.typ": cetz

// A dot, turned like the track, which changes how the pixels at its edge are smoothed
#let dot(point, angle: 0deg, color: black, thickness: 1.25pt) = cetz.draw.group({
  cetz.draw.translate(point)
  cetz.draw.rotate(angle)
  cetz.draw.circle((0, 0), radius: .05, stroke: color + thickness, fill: color)
})

#cetz.canvas({
  import cetz.draw: line

  for (i, (x, y)) in ((1, 0), (1, 1), (0, 1), (-1, 1)).enumerate() {
    let dot = dot.with(angle: i * 45deg)
    line((3 * i, 0), (3 * i + x, y), stroke: 2pt)
    dot((3 * i, 0))
    dot((3 * i + x, y))
    line((3 * i, -2), (3 * i + x, y - 2), stroke: 2pt)
    dot((3 * i, -2))
    line((3 * i, -4), (3 * i + x, y - 4), stroke: 1pt)
  }
})

#pagebreak()

#cetz.canvas({
  import cetz.draw: line

  line((0, 0), (2, 0), stroke: blue + 2pt)
  dot((0, 0), color: blue)
  dot((2, 0), color: blue)
  line((0, -1), (2, -1), stroke: blue + 2pt)
  dot((0, -1), color: red)
  dot((2, -1), color: green, thickness: 3pt)
})
