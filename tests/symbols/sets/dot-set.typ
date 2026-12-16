// A second set for the tests, built on generic: its elements, with the dot as the symbol
// of the turnout

#let (track, buffer-stop, turnout) = {
  import "/src/model.typ"
  import "/src/symbols/generic/set.typ" as generic
  import "/tests/symbols/sets/dot.typ" as symbols

  (..dictionary(generic), turnout: model.bind(model.turnout, symbols.turnout))
}
