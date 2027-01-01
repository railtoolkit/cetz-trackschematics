#import "/tests/util.typ": cetz

// The symbol dot of the tests: a dot at the center of the turnout, filled like the stroke of
// the canvas
#let turnout = (
  default-styles: (fill: auto),
  draw: (turnout, ..styles) => {
    cetz.draw.circle((0, 0), radius: .2, ..styles)
  },
)
