// The set generic: the elements of the model with the symbols of generic. A track
// schematic imports them with `import railtoolkit-trackschematics.generic: *`.
//
// Typst exports every name of a module, also the names that it imports. The elements are
// bound in a block, so that only they are exported and the imports stay inside it.

#let (track, track-end, turnout) = {
  import "/src/model.typ"
  import "/src/symbols/generic/track.typ": track as track-symbol
  import "/src/symbols/generic/track-end.typ": track-end as track-end-symbol
  import "/src/symbols/generic/turnout.typ": turnout as turnout-symbol

  (
    track: model.bind(model.track, track-symbol, _end-symbol: track-end-symbol),
    track-end: model.bind(model.track-end, track-end-symbol),
    turnout: model.bind(model.turnout, turnout-symbol),
  )
}
