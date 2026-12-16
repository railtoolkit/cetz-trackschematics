// A second set for the tests, built on generic: its elements, with the dot as the symbol
// of the turnout and with a symbol of its own for the ends, which notes the ends that it
// draws under "dot-set"

#let (track, track-end, turnout) = {
  import "/src/model.typ"
  import "/src/symbols/generic/set.typ" as generic
  import "/src/symbols/generic/track.typ": track as line
  import "/tests/symbols/sets/dot.typ" as symbols
  import "/tests/symbols/sets/noting-end.typ": noting-end

  let end-symbol = noting-end("dot-set")

  (
    ..dictionary(generic),
    track: model.bind(model.track, line, _end-symbol: end-symbol),
    track-end: model.bind(model.track-end, end-symbol),
    turnout: model.bind(model.turnout, symbols.turnout),
  )
}
