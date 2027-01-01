#import "/src/symbols/generic/turnout.typ": turnout as triangle
#import "/tests/symbols/turnouts.typ": data, picture as picture-of, secondary-legs, turnouts
#import "/tests/util.typ": cetz

#set page(width: auto, height: auto, margin: 1em)
#set grid(align: center + horizon, gutter: 1em)

// The triangle, drawn with turnout data written by hand: a filled triangle in each short
// gap, between the lines of its two legs. It shows all legs alike, whatever their roles and
// tracks. The legs are drawn as lines before the symbol, as the tracks of a turnout are.
// The fill is black, as the package gives it for auto on a canvas with a black stroke.

#let picture = picture-of.with(triangle, fill: black)

#let simple = turnouts.first()

// Legs of secondary tracks. Each turnout is shown as it is, and turned by 135° and mirrored.
#grid(
  columns: secondary-legs.len(),
  ..for (mirror, turn) in ((false, 0), (true, 135)) {
    secondary-legs.map(((turnout, secondary)) => picture(
      data(..turnout, turn: turn, mirror: mirror, kinds: (secondary: secondary)),
    ))
  },
)

#pagebreak()

// The stroke auto, with a white fill: the triangle leaves the lines of the legs uncovered,
// so that they are its sides along the legs, and its side across the short gap is as wide as
// the track of the alternative leg. It reaches to the outer edges of the lines of the legs,
// but stops at the inner edge of the line of a main track if its own track is another one.
// Each turnout is shown as it is, and turned by 135° and mirrored.
#grid(
  columns: secondary-legs.len(),
  ..for (mirror, turn) in ((false, 0), (true, 135)) {
    secondary-legs.map(((turnout, secondary)) => picture(
      data(..turnout, turn: turn, mirror: mirror, kinds: (secondary: secondary)),
      fill: white,
      stroke: auto,
    ))
  },
)

#grid(
  columns: 4,
  // The styles set for tracks, here a wide main track on the preferred leg and a narrow
  // secondary track on the alternative leg, under the main track
  picture(
    data(..simple, kinds: (secondary: (45,))),
    setup: cetz.draw.set-style(track: (stroke: blue, kind: (main: (stroke: 3pt), secondary: (stroke: green + 1pt)))),
    strokes: (main: blue + 3pt, secondary: green + 1pt),
    fill: white,
    stroke: auto,
  ),
  // A kind without styles of its own, here a siding on the alternative leg, has the styles
  // for every kind: the stroke of the canvas, 1pt wide
  picture(
    data(..simple, kinds: (siding: (45,))),
    strokes: (main: 2pt, siding: 1pt),
    fill: white,
    stroke: auto,
  ),
  // Another fill, which reaches to the lines of the legs
  picture(data(..simple, kinds: (secondary: (45,))), fill: red, stroke: auto),
  // A stroke that is not auto strokes the triangle with it, over the lines of the legs
  picture(data(..simple, kinds: (secondary: (45,))), fill: white, stroke: red + 1pt),
)
