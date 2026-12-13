#import "/tests/util.typ": cetz
#import "/tests/symbols/sets/examples.typ": example

// The symbol dot of the manual, a dot at the center, from the example at the parameter
// symbol of turnout in src/model.typ
#let turnout = eval(
  example("/src/model.typ", "dot", prefix: "/// ").definition + "\ndot",
  mode: "code",
  scope: (circle: cetz.draw.circle),
)
