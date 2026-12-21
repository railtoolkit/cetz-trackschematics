#import "/src/symbols/open-turnout/turnout.typ": turnout as open-turnout
#import "/tests/symbols/turnouts.typ": data, picture as picture-of, secondary-legs, turnouts
#import "/tests/util.typ": cetz

#set page(width: auto, height: auto, margin: 1em)
#set grid(align: center + horizon, gutter: 1em)

// The open turnout, drawn with turnout data written by hand. The preferred legs run on.
// Every alternative leg is covered near the center and starts with a small gap beside a
// line through the center (see branch-line), runs parallel to it for a short distance and
// then turns into the leg. The legs are drawn as lines before the symbol, as the tracks
// of a turnout are, so that the symbol covers a part of them.

#let picture = picture-of.with(open-turnout)

#let simple = turnouts.first()

// Every pattern
#grid(
  columns: turnouts.len(),
  ..turnouts.map(turnout => picture(data(..turnout))),
)

#pagebreak()

// Every pattern in all eight directions, and mirrored: every line is on the 45° grid
#grid(
  columns: 8,
  ..for turnout in turnouts {
    for mirror in (false, true) {
      for turn in range(0, 360, step: 45) {
        (picture(data(..turnout, turn: turn, mirror: mirror)),)
      }
    }
  },
)

#pagebreak()

#grid(
  columns: 6,
  // With the stroke auto, the default, a line has the stroke of the track of its alternative
  // leg, from the styles set for tracks: here a main track
  picture(
    data(..simple),
    setup: cetz.draw.set-style(track: (stroke: blue + 3pt, kind: (secondary: (stroke: green + 1pt)))),
    strokes: (main: blue + 3pt, secondary: green + 1pt),
  ),
  // The stroke of the turnout
  picture(data(..simple), strokes: (main: red + 3pt, secondary: red + 3pt), stroke: red + 3pt),
  // A background given to the turnout covers the part of the alternative leg
  picture(
    data(..simple),
    setup: cetz.draw.rect((-1.2, -1.2), (1.2, 1.2), fill: luma(220), stroke: none),
    background: luma(220),
  ),
  // Without one, the background of the canvas covers it
  picture(data(..simple), canvas-background: luma(220)),
  // also with none
  picture(data(..simple), canvas-background: luma(220), background: none),
  // and white without a background of the canvas
  picture(
    data(..simple),
    setup: cetz.draw.rect((-1.2, -1.2), (1.2, 1.2), fill: luma(220), stroke: none),
  ),
)

#pagebreak()

// Legs of secondary tracks. A line has the stroke of the track of its alternative leg, and
// the cover over an alternative leg is a little wider than its track and keeps every leg
// that is shown whole at the width of its own track. Each turnout is shown as it is, and
// turned by 135° and mirrored.
#grid(
  columns: secondary-legs.len(),
  ..for (mirror, turn) in ((false, 0), (true, 135)) {
    secondary-legs.map(((turnout, secondary)) => picture(
      data(..turnout, turn: turn, mirror: mirror, secondary: secondary),
    ))
  },
)

#grid(
  columns: 4,
  // The styles set for tracks, here those of a secondary track
  picture(
    data(..simple, secondary: (45,)),
    setup: cetz.draw.set-style(track: (stroke: blue + 3pt, kind: (secondary: (stroke: green + 1pt)))),
    strokes: (main: blue + 3pt, secondary: green + 1pt),
  ),
  // A kind without styles of its own, here a siding, looks like a main track
  picture(data(..simple, secondary: (45,), kind: "siding"), strokes: (main: 2pt, siding: 2pt)),
  // The stroke of the turnout, also for a secondary track
  picture(data(..simple, secondary: (45,)), strokes: (main: red + 3pt, secondary: red + 3pt), stroke: red + 3pt),
  // The stroke none: no lines, only the cover, which keeps the legs that are shown whole
  picture(data(..simple, secondary: (45,)), stroke: none),
)
