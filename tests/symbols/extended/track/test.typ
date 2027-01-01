#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/tests/util.typ": cetz

#set page(width: auto, height: auto, margin: 1em)

// The track of extended: a line for each kind, with a bend. Over a main track of a line runs
// a second line, white, half as wide and in dashes, so black and white alternate inside a
// black frame. Its dashes start with a gap, so the line starts black, and they run on
// around the bend.
#cetz.canvas({
  import railtoolkit-trackschematics.extended: *

  for (i, kind) in ("line", "main", "service").enumerate() {
    track((0, -i), (east: 3), (north-east: 1), (east: 2), kind: kind)
  }
})

// The styles: the stroke for every kind strokes the lines of all kinds, a second line for
// every kind runs over the tracks of the other kinds too, and a paint under kind for the
// main track of a line replaces only the paint of its second line. The argument
// inner: none leaves out the second line.
#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.extended: *

  set-style(track: (stroke: blue, inner: red + 0.5pt, kind: (line: (inner: (paint: yellow)))))
  for (i, kind) in ("line", "main", "service").enumerate() {
    track((0, -i), (east: 6), kind: kind)
  }
  track((0, -3), (east: 6), kind: "line", inner: none)
})
