#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/tests/util.typ": cetz

// Where a turnout takes strict from: its argument, else what set-style sets for turnouts,
// else true. A value that is not auto, true or false stops the compilation with an error, so
// that is checked by hand.

// The value of strict that the turnouts in the canvas have, in the order in which they are
// placed
#let check-strict(..expected) = cetz.draw.get-ctx(ctx => {
  assert.eq(ctx.trackschematics.turnouts.map(turnout => turnout.strict), expected.pos())
})

// Two tracks that meet at a right angle: no turnout fits them
#let right-angle(x) = {
  import railtoolkit-trackschematics.generic: *
  track((x, 0), (east: 2))
  track((x + 1, 0), (north: 1))
}

// The arguments of the turnout, what is set with set-style before it, and the value that it has.
// The legs fit a turnout, so none of them is an error.
#for (arguments, user, expected) in (
  // The default
  ((:), (:), true),
  ((:), (turnout: (fill: red)), true),
  // Set for turnouts
  ((:), (turnout: (strict: false)), false),
  ((:), (turnout: (strict: true)), true),
  ((:), (turnout: (strict: auto)), true),
  // An argument takes precedence, and auto is like no argument
  ((strict: false), (:), false),
  ((strict: false), (turnout: (strict: true)), false),
  ((strict: true), (turnout: (strict: false)), true),
  ((strict: auto), (turnout: (strict: false)), false),
  // It is a check of turnouts, not a style of the whole canvas or of other elements
  ((:), (strict: false), true),
  ((:), (track: (strict: false)), true),
) {
  cetz.canvas({
    import railtoolkit-trackschematics.generic: *

    cetz.draw.set-style(..user)
    track((0, 0), (east: 2))
    track((1, 0), (north-east: 1))
    turnout((1, 0), ..arguments)
    check-strict(expected)
  })
}

// Without strict, turnouts that fit nothing are left out, and the others are drawn. The
// symbol is not given strict, since it is no style.
#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  let dot(name) = (
    default-styles: (fill: black),
    draw: (turnout, ..styles) => {
      assert.eq(styles.named(), (fill: red))
      circle((0, 0), radius: .1, name: name)
    },
  )

  set-style(turnout: (strict: false, fill: red))

  right-angle(0)
  turnout((1, 0), symbol: dot("left-out"))

  track((3, 0), (east: 2))
  track((4, 0), (north-east: 1))
  turnout((4, 0), symbol: dot("drawn"))

  get-ctx(ctx => {
    assert("left-out" not in ctx.nodes)
    assert("drawn" in ctx.nodes)
  })
})

// Like a style, it applies to the turnouts after it, up to the next set-style or the end of
// the group. A turnout keeps the value that it is placed with, also for tracks drawn later.
#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  turnout((0, 5))
  group({
    set-style(turnout: (strict: false))
    right-angle(0)
    turnout((1, 0))
    check-strict(true, false)
  })

  turnout((3, 5))
  set-style(turnout: (strict: false))
  turnout((6, 0))
  set-style(turnout: (strict: auto))
  turnout((9, 5))
  right-angle(5)

  get-ctx(ctx => {
    let values = ctx.trackschematics.turnouts.map(turnout => (turnout.center.first(), turnout.strict))
    assert.eq(values, ((0.0, true), (3.0, true), (6.0, false), (9.0, true)))
  })
})
