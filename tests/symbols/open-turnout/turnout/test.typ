#import "/src/symbols/open-turnout/turnout.typ": turnout as open-turnout
#import "/tests/util.typ": cetz

#set page(width: auto, height: auto, margin: 1em)
#set grid(align: center + horizon, gutter: 1em)

// The open turnout, drawn with turnout data written by hand. The preferred legs run on.
// Every alternative leg is covered near the center and starts with a small gap beside a
// line through the center (see branch-line), runs parallel to it for a short distance and
// then turns into the leg. The legs are drawn as lines before the symbol, as the tracks
// of a turnout are, so that the symbol covers a part of them.

// The data of a turnout, from its legs as (angle, role, through) and its short gaps as
// (preferred, alternative), with every angle in degrees, turned by `turn` and mirrored at
// the x-axis if `mirror`. As in the data of the package, the legs are ordered by their
// angle, the two legs of a short gap with the one first that comes first
// counterclockwise, and the short gaps by their first leg.
#let data(legs, gaps, turn: 0, mirror: false) = {
  let angle(a) = calc.rem-euclid(if mirror { -a } else { a } + turn, 360) * 1deg
  let legs = legs
    .map(((a, role, through)) => (angle: angle(a), track: none, through: through, role: role))
    .sorted(key: leg => leg.angle)
  let leg-at(a) = legs.find(leg => leg.angle == angle(a))

  (
    legs: legs,
    short-gaps: gaps.map(((preferred, alternative)) => {
      let (preferred, alternative) = (leg-at(preferred), leg-at(alternative))
      // A short gap is less than 180°, so its first leg is the one from which the other is
      // less than 180° counterclockwise
      let alternative-first = calc.rem-euclid((preferred.angle - alternative.angle).deg(), 360) < 180
      (
        legs: if alternative-first { (alternative, preferred) } else { (preferred, alternative) },
        preferred: preferred,
        alternative: alternative,
      )
    }).sorted(key: gap => gap.legs.first().angle),
  )
}

// Draws the legs of the turnout from the center, and then the symbol over them as the
// package calls it: with all its default styles, below the styles given here. `setup`
// comes first, for the styles of the canvas. The legs have the stroke `leg-stroke`, by
// default the one of main tracks, which the lines of the symbol take too.
#let picture(turnout, setup: none, leg-stroke: 2pt, canvas-background: none, ..styles) = {
  cetz.canvas(background: canvas-background, {
    import cetz.draw: *
    setup
    // For the same size of every picture
    rect((-1.2, -1.2), (1.2, 1.2), stroke: none)

    for leg in turnout.legs {
      line((0, 0), (leg.angle, 1.2), stroke: leg-stroke)
    }

    (open-turnout.draw)(turnout, ..(open-turnout.default-styles + styles.named()))
  })
}

// A turnout of every pattern, as legs (angle, role, through) and short gaps (preferred,
// alternative), each with the roles that the package gives without `preferred` and, where
// one exists, with the ones that `preferred` gives when it names another track
#let turnouts = (
  // The simple turnout, with the through leg preferred and with the diverging leg
  (((0, "preferred", true), (45, "alternative", false), (180, none, true)), ((0, 45),)),
  (((0, "alternative", true), (45, "preferred", false), (180, none, true)), ((45, 0),)),
  // The symmetric turnout, whose alternative leg branches off the line on from its third leg
  (((45, "preferred", false), (180, none, false), (315, "alternative", false)), ((45, 315),)),
  // The three-way turnout, with the through leg preferred and with a diverging leg
  (
    ((0, "preferred", true), (45, "alternative", false), (180, none, true), (315, "alternative", false)),
    ((0, 45), (0, 315)),
  ),
  (
    ((0, "alternative", true), (45, "preferred", false), (180, none, true), (315, "alternative", false)),
    ((45, 0), (0, 315)),
  ),
  // The slip, with the one track preferred and with the other
  (
    ((0, "preferred", true), (45, "alternative", true), (180, "preferred", true), (225, "alternative", true)),
    ((0, 45), (180, 225)),
  ),
  (
    ((0, "alternative", true), (45, "preferred", true), (180, "alternative", true), (225, "preferred", true)),
    ((45, 0), (225, 180)),
  ),
)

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
  // Without a stroke of the turnout, the lines have the stroke of main tracks, not the one
  // of other tracks
  picture(
    data(..simple),
    setup: cetz.draw.set-style(track: (stroke: green + 1pt, main: (stroke: blue + 3pt))),
    leg-stroke: blue + 3pt,
  ),
  // The stroke of the turnout
  picture(data(..simple), leg-stroke: red + 3pt, stroke: red + 3pt),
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
