#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/src/types.typ": turnout-type
#import "/tests/util.typ": cetz

// The styles that the draw function of a turnout is given: the default styles of its symbol,
// below what the user has set for the turnout with set-style, below the arguments of the
// turnout. It is given only the styles that its symbol has defaults for, and the defaults of
// another symbol have no effect on it. A fill of auto is the fill of the canvas, or without
// one the color of its stroke. A stroke of auto stays auto.

#let thickness(stroke) = stroke.at("thickness", default: none)
#let paint(stroke) = stroke.at("paint", default: none)

// The symbol of a turnout that gives the styles it is given to `check`, and is drawn as a
// point with the name `mark`
#let symbol(defaults, check, mark: "called") = (
  name: "turnout",
  default-styles: defaults,
  draw: (turnout, ..styles) => {
    check(styles.named())
    cetz.draw.circle((0, 0), radius: .01, name: mark)
  },
)

// The default styles of the triangle: filled like the stroke of the canvas, no stroke
#let triangle = (fill: auto, stroke: none)

// Draws a simple turnout with a symbol with the defaults `defaults`, after setting the styles
// `user` (or none) for the canvas, which has a purple stroke, and checks the styles that the
// symbol is given with `check`. `args` are the arguments of the turnout.
#let check-given(defaults, check, user: none, ..args) = cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  set-style(stroke: purple)

  if user != none {
    set-style(..user)
  }

  track((0, 0), (east: 4), name: "tr")
  track("tr.2", (north-east: 1), (east: 1))
  turnout-type(symbol(defaults, check), "tr.2", ..args)

  get-ctx(ctx => assert("called" in ctx.nodes, message: "the symbol was not drawn"))
})

// Only the defaults: the turnout is filled like the stroke of the canvas and has no stroke
#check-given(triangle, styles => {
  assert.eq(styles.keys().sorted(), ("fill", "stroke"))
  assert.eq(styles.fill, purple)
  assert.eq(styles.stroke, none)
})

// What the user has set for the turnout wins over the defaults, key by key
#check-given(triangle, user: (turnout: (fill: red)), styles => {
  assert.eq(styles.fill, red)
  assert.eq(styles.stroke, none)
})

#check-given(triangle, user: (turnout: (stroke: blue)), styles => {
  assert.eq(styles.fill, purple)
  assert.eq(paint(styles.stroke), blue)
})

#check-given(triangle, user: (turnout: (fill: red, stroke: blue)), styles => {
  assert.eq(styles.fill, red)
  assert.eq(paint(styles.stroke), blue)
})

// What is set for the canvas: a default of auto takes it, any other default wins over it
#check-given(triangle, user: (fill: navy), styles => assert.eq(styles.fill, navy))

#check-given((stroke: none), user: (stroke: blue), styles => {
  assert.eq(styles.keys(), ("stroke",))
  assert.eq(styles.stroke, none)
})

// The arguments of the turnout win over both
#check-given(triangle, user: (turnout: (fill: red, stroke: blue)), fill: green, stroke: 3pt, styles => {
  assert.eq(styles.fill, green)
  assert.eq(thickness(styles.stroke), 3pt)
})

#check-given(triangle, fill: green, styles => {
  assert.eq(styles.fill, green)
  assert.eq(styles.stroke, none)
})

// A fill that is not auto stays, also none: only auto is the color of the stroke of the canvas
#check-given((fill: yellow, stroke: none), styles => assert.eq(styles.fill, yellow))
#check-given((fill: none, stroke: 1pt), styles => assert.eq(styles.fill, none))
#check-given(triangle, user: (turnout: (fill: none)), styles => assert.eq(styles.fill, none))

// A stroke of auto stays auto, given to the turnout, set for it or as the default, so that
// the symbol can take it from the tracks. A stroke given or set over it wins as usual.
#check-given(triangle, stroke: auto, styles => assert.eq(styles.stroke, auto))
#check-given(triangle, user: (turnout: (stroke: auto)), styles => assert.eq(styles.stroke, auto))
#check-given((fill: auto, stroke: auto), styles => assert.eq(styles.stroke, auto))
#check-given(triangle, user: (turnout: (stroke: blue)), stroke: auto, styles => assert.eq(styles.stroke, auto))
#check-given(triangle, user: (turnout: (stroke: auto)), stroke: 3pt, styles => {
  assert.eq(thickness(styles.stroke), 3pt)
})
#check-given((fill: auto, stroke: auto), user: (turnout: (stroke: blue)), styles => {
  assert.eq(paint(styles.stroke), blue)
})

// A symbol without a stroke is given none
#check-given((fill: yellow), stroke: auto, styles => assert.eq(styles.keys(), ("fill",)))

// Only the styles of the symbol: not those that are set for the turnout or given to it, and not
// those that the canvas has. A style of a stroke is no style of its own, see below.
#check-given(triangle, user: (turnout: (dash: "dashed", radius: 2)), size: 2, styles => {
  assert.eq(styles.keys().sorted(), ("fill", "stroke"))
})

// Another symbol, with other styles: its defaults, and the styles that it has no default for
// are left out
#check-given((fill: yellow, width: 3pt), user: (turnout: (stroke: blue)), styles => {
  assert.eq(styles.keys().sorted(), ("fill", "width"))
  assert.eq(styles.width, 3pt)
})

// A style that only the symbol has comes from the defaults, the user and the arguments like the
// others do
#let accent = (fill: yellow, accent: blue)

#check-given(accent, styles => assert.eq(styles.accent, blue))
#check-given(accent, user: (turnout: (accent: red)), styles => assert.eq(styles.accent, red))
#check-given(accent, user: (turnout: (accent: red)), accent: green, styles => assert.eq(styles.accent, green))

// A stroke that is set in part keeps the rest of the default: a color of the user leaves the
// thickness of the symbol, and an argument can then change the thickness
#let outline = (stroke: 1pt + black)

#check-given(outline, styles => {
  assert.eq(paint(styles.stroke), black)
  assert.eq(thickness(styles.stroke), 1pt)
})

#check-given(outline, user: (turnout: (stroke: red)), styles => {
  assert.eq(paint(styles.stroke), red)
  assert.eq(thickness(styles.stroke), 1pt)
})

#check-given(outline, user: (turnout: (stroke: red)), stroke: 3pt, styles => {
  assert.eq(paint(styles.stroke), red)
  assert.eq(thickness(styles.stroke), 3pt)
})

// A style of a stroke, like dash, set for the turnout or given to it goes into its stroke, as
// everywhere in CeTZ, and is not a style of its own. A symbol without a stroke has no use for it.
#check-given(outline, dash: "dashed", styles => {
  assert.eq(styles.keys(), ("stroke",))
  assert.eq(styles.stroke.dash, "dashed")
})

#check-given(outline, user: (turnout: (dash: "dotted")), styles => assert.eq(styles.stroke.dash, "dotted"))
#check-given(triangle, dash: "dashed", styles => assert.eq(styles.stroke, none))

// The element turnout gives its named arguments to the triangle as styles, and the triangle
// is given only fill and stroke, so a style like size is ignored
#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  track((0, 0), (east: 4), name: "tr")
  track("tr.2", (north-east: 1), (east: 1))
  turnout("tr.2", fill: green, stroke: 2pt, size: 2)

  get-ctx(ctx => {
    let styles = ctx.trackschematics.turnouts.first().styles
    assert.eq(styles.keys().sorted(), ("fill", "stroke"))
    assert.eq(styles.fill, green)
    assert.eq(thickness(styles.stroke), 2pt)
  })
})

// The defaults of a symbol are those of the symbol that is drawn: after a turnout whose symbol
// has the style extra, another has the defaults of its own and nothing of extra, whichever is
// drawn first. Nothing of the defaults is left in the styles of the canvas.
#for order in ((0, 1), (1, 0)) {
  let defaults = ((fill: red, extra: 1), (fill: green, width: 2pt))

  cetz.canvas({
    import cetz.draw: *
    import railtoolkit-trackschematics.generic: *

    for (index, which) in order.enumerate() {
      let name = "tr-" + str(index)
      let check(styles) = assert.eq(styles, defaults.at(which), message: repr(order))

      track((0, index * 3), (east: 4), name: name)
      track(name + ".2", (north-east: 1), (east: 1))
      turnout-type(symbol(defaults.at(which), check, mark: "called-" + str(index)), name + ".2")
    }

    get-ctx(ctx => {
      assert.eq(ctx.nodes.keys().filter(key => key.starts-with("called-")).sorted(), ("called-0", "called-1"))
      assert("turnout" not in ctx.style, message: "the defaults are in the styles of the canvas")
    })
  })
}
