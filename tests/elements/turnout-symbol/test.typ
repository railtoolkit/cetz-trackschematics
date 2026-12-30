#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/src/symbols/generic/turnout.typ": turnout as triangle
#import "/src/elements.typ": is-symbol
#import "/tests/util.typ": cetz

// The parameter symbol of a turnout: the symbol given to it draws the turnout, with
// the data that "Draw function" in the implementation manual describes and with the styles
// that it reads. A style cannot choose the symbol.

#let draw-nothing(turnout, ..styles) = none

// What a symbol is: other entries are allowed, the two that it needs have to have their type
#assert(is-symbol((default-styles: (:), draw: draw-nothing)))
#assert(is-symbol((default-styles: (fill: auto), draw: draw-nothing.with(), name: "dot")))
#assert(is-symbol(triangle))
#for wrong in (
  none,
  auto,
  draw-nothing,
  (:),
  (draw: draw-nothing),
  (default-styles: (fill: auto)),
  (default-styles: none, draw: draw-nothing),
  (default-styles: (fill: auto), draw: none),
  ((fill: auto), draw-nothing),
) {
  assert(not is-symbol(wrong), message: repr(wrong))
}

// A symbol that marks the canvas when it is drawn, after `check` has looked at what it is
// given
#let marking(name, check: (turnout, styles) => none, default-styles: (:)) = (
  default-styles: default-styles,
  draw: (turnout, ..styles) => {
    check(turnout, styles.named())
    cetz.draw.circle((0, 0), radius: .01, name: name)
  },
)

// The data of the example in "Draw function", for the turnout placed after or before its
// tracks. Before them it has only the legs of tr-1 at first, which are not drawn.
#let tr-1 = (name: "tr-1", points: ((-2, 0, 0), (2, 0, 0)), kind: "main")
#let tr-2 = (name: "tr-2", points: ((0, 0, 0), (1, 1, 0), (2, 1, 0)), kind: "main")
#let (east, north-east, west) = (
  (angle: 0deg, track: tr-1, through: true, role: "preferred"),
  (angle: 45deg, track: tr-2, through: false, role: "alternative"),
  (angle: 180deg, track: tr-1, through: true, role: none),
)
#let documented = (
  legs: (east, north-east, west),
  short-gaps: ((legs: (east, north-east), preferred: east, alternative: north-east),),
)

#for turnout-first in (false, true) {
  let check(turnout, styles) = assert.eq(turnout, documented, message: "turnout first: " + repr(turnout-first))

  cetz.canvas({
    import cetz.draw: *
    import railtoolkit-trackschematics.generic: *

    if turnout-first { turnout((2, 0), symbol: marking("drawn", check: check)) }
    track((0, 0), (east: 4), name: "tr-1")
    track((2, 0), (north-east: 1), (east: 1), name: "tr-2")
    if not turnout-first { turnout((2, 0), symbol: marking("drawn", check: check)) }

    get-ctx(ctx => assert("drawn" in ctx.nodes, message: "not drawn, turnout first: " + repr(turnout-first)))
  })
}

// A style that only the symbol has comes from its default, below what set-style sets
// for the turnout, below the argument. Styles that it does not read are not given, so it can
// take its styles as named parameters.
#for (user, args, expected) in (
  ((:), (:), blue),
  ((accent: red, stroke: 3pt), (:), red),
  ((accent: red), (accent: green, fill: red), green),
) {
  let accented = (
    default-styles: (accent: blue),
    draw: (turnout, accent: none) => {
      assert.eq(accent, expected, message: repr((user, args)))
      cetz.draw.circle((0, 0), radius: .01, name: "drawn")
    },
  )

  cetz.canvas({
    import cetz.draw: *
    import railtoolkit-trackschematics.generic: *

    set-style(turnout: user)
    track((0, 0), (east: 4), name: "tr-1")
    track("tr-1.2", (north-east: 1), (east: 1))
    turnout("tr-1.2", symbol: accented, ..args)

    get-ctx(ctx => assert("drawn" in ctx.nodes, message: repr((user, args))))
  })
}

// A symbol set for the turnout with set-style is not drawn, neither in place of the
// triangle nor in place of a symbol that the turnout is given
#for given in (auto, marking("given")) {
  cetz.canvas({
    import cetz.draw: *
    import railtoolkit-trackschematics.generic: *

    set-style(turnout: (symbol: marking("styled")))
    track((0, 0), (east: 4), name: "tr-1")
    track("tr-1.2", (north-east: 1), (east: 1))
    turnout("tr-1.2", symbol: given)

    get-ctx(ctx => {
      assert("styled" not in ctx.nodes)

      if given == auto {
        assert(ctx.trackschematics.turnouts.first().draw == triangle.draw)
      } else {
        assert("given" in ctx.nodes)
      }
    })
  })
}
