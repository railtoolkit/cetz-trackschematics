// A second set for the tests, with the track of generic, the dot as the symbol of the
// turnout, and a symbol of its own for the ends, which notes the ends that it draws under
// "dot-set"

#let (
  track,
  track-end,
  turnout,
  layer,
  symbols,
) = {
  import "/src/sets.typ": symbol-set
  import "/src/symbols/generic/track.typ": track
  import "/tests/symbols/sets/dot.typ": turnout
  import "/tests/symbols/sets/noting-end.typ": noting-end

  symbol-set(
    foreground: none,
    fittings: (track-end: noting-end("dot-set"), turnout: turnout),
    tracks: (track: track),
    background: none,
  )
}
