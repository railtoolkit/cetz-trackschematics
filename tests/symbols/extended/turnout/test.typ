#import "/src/symbols/extended/turnout.typ": turnout as open-turnout
#import "/tests/symbols/turnouts.typ": data, picture as picture-of, secondary-legs, turnouts
#import "/tests/util.typ": cetz

#set page(width: auto, height: auto, margin: 1em)
#set grid(align: center + horizon, gutter: 1em)

// The open turnout, drawn with turnout data written by hand. The preferred legs run on.
// Every alternative leg is covered near the center and starts with a small gap beside a
// line through the center (see branch-line), runs parallel to it for a short distance and
// then turns into the leg. The legs are drawn as lines before the symbol, as the tracks
// of a turnout are, so that the symbol covers a part of them, with the strokes that the
// track of extended gives each kind: a main track of a line with a second line over it.

#let line-strokes = (2pt, (paint: white, thickness: 1pt, dash: (array: (4pt, 4pt), phase: 4pt)))
#let picture = picture-of.with(open-turnout, strokes: (line: line-strokes, main: 2pt, service: 1pt))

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
    setup: cetz.draw.set-style(track: (stroke: blue, kind: (main: (stroke: 3pt), service: (stroke: green + 1pt)))),
    strokes: (main: blue + 3pt, service: green + 1pt),
  ),
  // The stroke of the turnout
  picture(data(..simple), strokes: (main: red + 3pt), stroke: red + 3pt),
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

// Turnouts with legs of the three kinds of extended, each as a turnout of `turnouts` and
// the angles of the legs by the kind of their tracks. The tracks of the other legs are of the
// kind main.
#let three-kinds = (
  // The simple turnout on a line, with another main track and with a service track
  // diverging, and with the diverging leg preferred
  (turnouts.at(0), (line: (0, 180))),
  (turnouts.at(0), (line: (0, 180), service: (45,))),
  (turnouts.at(1), (line: (0, 180))),
  // The line bends into the diverging leg, and another main track goes straight on
  (turnouts.at(0), (line: (180, 45))),
  // The symmetric turnout with a service track for its alternative leg
  (turnouts.at(2), (line: (180, 45), service: (315,))),
  // The three-way turnout on a line, with another main track and a service track
  // diverging, and with a diverging leg preferred
  (turnouts.at(3), (line: (0, 180), service: (315,))),
  (turnouts.at(4), (line: (0, 180), service: (315,))),
  // The slip of a line and a service track
  (turnouts.at(5), (line: (0, 180), service: (45, 225))),
)

// Legs of service tracks, and then legs of the three kinds. A line has the stroke of the
// track of its alternative leg, and the cover over an alternative leg is a little wider than
// its track and keeps every leg that is shown whole at the width of its own track. Each
// turnout is shown as it is, and turned by 135° and mirrored.
#grid(
  columns: secondary-legs.len(),
  ..for (mirror, turn) in ((false, 0), (true, 135)) {
    secondary-legs.map(((turnout, service)) => picture(
      data(..turnout, turn: turn, mirror: mirror, kinds: (service: service)),
    ))
  },
)

#grid(
  columns: three-kinds.len(),
  ..for (mirror, turn) in ((false, 0), (true, 135)) {
    three-kinds.map(((turnout, kinds)) => picture(data(..turnout, turn: turn, mirror: mirror, kinds: kinds)))
  },
)

#grid(
  columns: 5,
  // The styles set for tracks, here those of a service track
  picture(
    data(..simple, kinds: (service: (45,))),
    setup: cetz.draw.set-style(track: (stroke: blue, kind: (main: (stroke: 3pt), service: (stroke: green + 1pt)))),
    strokes: (main: blue + 3pt, service: green + 1pt),
  ),
  // A kind without styles of its own, such as a secondary track of generic, has the styles
  // for every kind: the stroke of the canvas, 1pt wide
  picture(data(..simple, kinds: (secondary: (45,))), strokes: (main: 2pt, secondary: 1pt)),
  // The stroke of the turnout, also for a service track
  picture(data(..simple, kinds: (service: (45,))), strokes: (main: red + 3pt, service: red + 3pt), stroke: red + 3pt),
  // and for a main track of a line, in place of both its lines
  picture(data(..simple, kinds: (line: (45,))), strokes: (main: red + 3pt, line: red + 3pt), stroke: red + 3pt),
  // The stroke none: no lines, only the cover, which keeps the legs that are shown whole
  picture(data(..simple, kinds: (service: (45,))), stroke: none),
)
