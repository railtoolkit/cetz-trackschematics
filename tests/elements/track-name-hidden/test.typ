#import "/tests/util.typ": cetz
#import "/src/types.typ": track-type

#set page(width: auto, height: auto, margin: 5mm)

// The line that carries the name of a track shows nothing, also with a stroke, a fill and
// marks set for the whole canvas, and it counts for the size of the canvas like the track:
// what shows is what the draw function draws, compared with ref.typ, which draws the same
// with CeTZ alone.

#let type-def(look) = (name: "track", default-styles: (stroke: 1pt), draw: (track, ..styles) => look(track))

// A draw function that draws nothing, with dots at anchors of the track
#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: red, fill: blue, mark: (end: ">"))
  track-type(type-def(track => none), ((0, 0), (3, 0), (4, 1)), name: "tr-1", kind: "main")
  for anchor in ("tr-1.start", "tr-1.2", "tr-1.end") {
    circle(anchor, radius: .1, fill: red, stroke: none)
  }
})

// A draw function that draws a dot at the first point only, on a canvas as large as the
// track
#cetz.canvas({
  import cetz.draw: *

  track-type(
    type-def(track => circle(track.points.first(), radius: .1, fill: blue, stroke: none)),
    ((0, 0), (3, 0), (4, 1)),
    name: "tr-1",
    kind: "main",
  )
})
