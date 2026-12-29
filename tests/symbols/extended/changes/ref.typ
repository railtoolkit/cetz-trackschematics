#set page(width: auto, height: auto, margin: 1em)

#import "/tests/util.typ": cetz

// The pictures of test.typ, drawn by hand in the order of the layers, from the bottom

#cetz.canvas({
  import cetz.draw: *

  for y in (-2, -1, 0) {
    line((0, y), (4, y), stroke: red + 5pt)
  }
  for y in (-2, -1, 0) {
    line((1, y), (3, y), stroke: yellow + 5pt)
  }
  line((3, -2.5), (0, .5), stroke: green + 5pt)
  line((2, -3), (2, 1), stroke: blue + 5pt)
  circle((2, 0), radius: .2, stroke: none, fill: gray)
})

#pagebreak()

#for _ in range(2) {
  cetz.canvas({
    import cetz.draw: *

    line((0, 0), (3, 0), stroke: red + 5pt)
    line((1, 0), (2, 1), (3, 1), stroke: red + 5pt)
    circle((3, 1), radius: .35, stroke: none, fill: green)
    circle((1, 0), radius: .35, stroke: none, fill: green)
    line((0, 0), (2, 0), stroke: blue + 5pt)
    line((1, 0), (2, 1), (4, 1), stroke: blue + 5pt)
    circle((1, 0), radius: .35, stroke: none, fill: yellow)
  })
}
