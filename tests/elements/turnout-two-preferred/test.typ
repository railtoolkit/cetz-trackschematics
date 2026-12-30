#import "/src/utils/turnouts.typ": turnout-draw-data, two-preferred-diverging-legs
#import "/src/utils/error.typ": two-preferred-message

// A turnout has only one normal position, so naming the tracks of both diverging legs of a
// three-way turnout in preferred is an error. two-preferred-diverging-legs finds this
// case, and turnout then stops with an error. That error stops the compilation, so it is
// checked by hand.

// The data of a turnout from its legs as (angle in degrees, track) in the order of
// drawing, turned by `turn` and mirrored at the x-axis if `mirror`. Of a track it needs only
// the name, which preferred looks at.
#let data(legs, preferred, turn: 0, mirror: false) = turnout-draw-data(
  legs.map(((degrees, track)) => ((if mirror { -degrees } else { degrees } + turn) * 1deg, track)),
  legs.map(((_, track)) => (track, (name: track))).to-dict(),
  preferred: preferred,
)

// Every list of names from `names`, the empty one as auto
#let all-preferred(names) = names
  .fold(((),), (all, name) => all + all.map(subset => subset + (name,)))
  .map(subset => if subset == () { auto } else { subset })

#let simple = ((180, "tr-1"), (0, "tr-1"), (45, "tr-2"))
#let symmetric = ((180, "tr-1"), (45, "tr-2"), (315, "tr-3"))
#let three-way = ((180, "tr-1"), (0, "tr-1"), (45, "tr-2"), (315, "tr-3"))
#let slip = ((180, "tr-1"), (0, "tr-1"), (225, "tr-2"), (45, "tr-2"))

// Every pattern with every choice of preferred tracks, in every direction and mirrored.
// Only the three-way turnout with the tracks of both diverging legs named is the error.
// If the through track is named as well, the through leg stays preferred by the rule (see
// turnout-preferred), and that is no error.
#for (legs, names) in (
  (simple, ("tr-1", "tr-2")),
  (symmetric, ("tr-1", "tr-2", "tr-3")),
  (three-way, ("tr-1", "tr-2", "tr-3")),
  (slip, ("tr-1", "tr-2")),
) {
  for preferred in all-preferred(names) {
    for mirror in (false, true) {
      for turn in range(0, 360, step: 45) {
        let found = two-preferred-diverging-legs(data(legs, preferred, turn: turn, mirror: mirror))
        let message = repr((legs, preferred, turn, mirror, found))

        if legs == three-way and preferred == ("tr-2", "tr-3") {
          // The legs of both diverging tracks, 90° apart
          assert.ne(found, none, message: message)
          assert.eq(found.map(leg => leg.track.name).sorted(), ("tr-2", "tr-3"), message: message)
          let between = calc.rem-euclid((found.first().angle - found.last().angle).deg(), 360)
          assert(calc.abs(between - 90) < 1e-6 or calc.abs(between - 270) < 1e-6, message: message)
        } else {
          assert.eq(found, none, message: message)
        }
      }
    }
  }
}

// The message names each track once, also a track that runs from one diverging leg to the
// other
#let found = two-preferred-diverging-legs(data(three-way, ("tr-3", "tr-2")))
#assert(two-preferred-message(found.map(leg => leg.track.name)).contains("(\"tr-2\", \"tr-3\")"))

#let bent = ((180, "tr-1"), (0, "tr-1"), (45, "tr-2"), (315, "tr-2"))
#let found = two-preferred-diverging-legs(data(bent, ("tr-2",)))
#assert.eq(found.map(leg => leg.track.name), ("tr-2", "tr-2"))
#assert(two-preferred-message(found.map(leg => leg.track.name)).contains("(\"tr-2\")"))
