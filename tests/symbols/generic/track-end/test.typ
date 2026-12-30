#set page(width: auto, height: auto, margin: 1em)

#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/tests/util.typ": cetz

// The dead end and the open end of generic. ref.typ draws the same pictures by hand. The
// buffer stops are in the test buffer-stop.

// A dead end is a dot on the point where the track starts or ends, in every direction, and
// an open end has no mark
#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  for (i, direction) in ("east", "north-east", "north", "north-west").enumerate() {
    track((3 * i, 0), ((direction): 1), ends: "dead-end")
    track((3 * i, -2), ((direction): 1), start: "dead-end", end: "open-end")
    track((3 * i, -4), ((direction): 1), ends: "open-end", kind: "secondary")
  }
})

#pagebreak()

// The dot has one color, that of its stroke, whatever the fill of the canvas. A thicker
// stroke makes it larger.
#cetz.canvas({
  import cetz.draw: set-style
  import railtoolkit-trackschematics.generic: *

  set-style(stroke: blue, fill: yellow)
  track((0, 0), (east: 2), ends: "dead-end")
  set-style(track-end: (stroke: red))
  track((0, -1), (east: 2), start: "dead-end", end: track-end.with(kind: "dead-end", stroke: green + 3pt))
})
