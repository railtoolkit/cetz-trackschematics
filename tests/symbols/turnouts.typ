#import "/tests/util.typ": cetz

// Turnouts written by hand, for the tests of the turnout symbols: their data as a symbol
// gets it, and pictures of a symbol drawn with it.

// The data of a turnout, from its legs as (angle, role, through) and its short gaps as
// (preferred, alternative), with every angle in degrees, turned by `turn` and mirrored at
// the x-axis if `mirror`. The track of each leg runs from the center along the leg. `kinds`
// gives the angles of the legs by the kind of their tracks, and the other tracks are main
// tracks. As in the data of the package, the legs are ordered by their angle, the two legs
// of a short gap with the one first that comes first counterclockwise, and the short gaps by
// their first leg.
#let data(legs, gaps, turn: 0, mirror: false, kinds: (:)) = {
  let angle(a) = calc.rem-euclid(if mirror { -a } else { a } + turn, 360) * 1deg
  let track(a) = (
    name: none,
    points: ((0, 0, 0), (1.2 * calc.cos(angle(a)), 1.2 * calc.sin(angle(a)), 0)),
    kind: kinds.keys().filter(kind => a in kinds.at(kind)).at(0, default: "main"),
  )
  let legs = legs
    .map(((a, role, through)) => (angle: angle(a), track: track(a), through: through, role: role))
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

// Draws the legs of the turnout, the lines of main tracks over the others, and then the
// symbol `symbol` over them as the package calls it: with all its default styles, below the
// styles given here. `setup` comes first, for the styles of the canvas. A leg has the stroke
// of the kind of its track in `strokes`, by default the stroke that generic gives it; with
// an array of strokes it is drawn once with each, one over the other.
#let picture(
  symbol,
  turnout,
  setup: none,
  strokes: (main: 2pt, secondary: 1pt),
  canvas-background: none,
  ..styles,
) = {
  cetz.canvas(background: canvas-background, {
    import cetz.draw: *
    setup
    // For the same size of every picture
    rect((-1.2, -1.2), (1.2, 1.2), stroke: none)

    for leg in turnout.legs.sorted(key: leg => int(leg.track.kind == "main")) {
      for stroke in (strokes.at(leg.track.kind),).flatten() {
        line(..leg.track.points, stroke: stroke)
      }
    }

    (symbol.draw)(turnout, ..(symbol.default-styles + styles.named()))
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

// Turnouts of every pattern with legs of secondary tracks, each as a turnout of `turnouts`
// and the angles of the legs whose tracks are secondary, or of the kind below the main
// track in a set without secondary tracks
#let secondary-legs = (
  // The simple turnout with a secondary diverging track, with a secondary through track,
  // and with the diverging leg preferred and the through track secondary
  (turnouts.at(0), (45,)),
  (turnouts.at(0), (0, 180)),
  (turnouts.at(1), (0, 180)),
  // The simple turnout whose main track bends into the diverging leg, with a secondary
  // track straight on from it, with the through leg preferred and with the diverging leg
  (turnouts.at(0), (0,)),
  (turnouts.at(1), (0,)),
  // The symmetric turnout with a secondary track for its alternative leg
  (turnouts.at(2), (315,)),
  // The three-way turnout with one secondary diverging track, and with a diverging leg
  // preferred and the through track secondary
  (turnouts.at(3), (315,)),
  (turnouts.at(4), (0, 180)),
  // The slip with one track secondary, whose legs are alternative and then preferred
  (turnouts.at(5), (45, 225)),
  (turnouts.at(6), (45, 225)),
)
