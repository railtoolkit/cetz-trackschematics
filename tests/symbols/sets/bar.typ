#import "/tests/util.typ": cetz
#import "/tests/symbols/sets/examples.typ": example

// The symbol bar of the implementation manual, a bar along the alternative leg of each
// short gap, from the example in "Draw function" in docs/implementation.typ
#let turnout = eval(
  example("/docs/implementation.typ", "bar").definition + "\nbar",
  mode: "code",
  scope: (line: cetz.draw.line),
)
