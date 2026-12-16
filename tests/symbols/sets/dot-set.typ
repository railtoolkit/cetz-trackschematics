// A second set for the tests, built like generic: its elements, with the dot as the
// symbol of the turnout

#let (track, buffer-stop, turnout) = {
  import "/src/model.typ"
  import "/tests/symbols/sets/dot.typ" as symbols

  (
    track: model.track,
    buffer-stop: model.buffer-stop,
    turnout: model.bind(model.turnout, symbols.turnout),
  )
}
