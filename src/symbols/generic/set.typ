// The set generic: the elements of the model with the symbols of generic. A track
// schematic imports them with `import railtoolkit-trackschematics.generic: *`.
//
// Typst exports every name of a module, also the names that it imports. The elements are
// bound in a block, so that only they are exported and the imports stay inside it.

#let (track, buffer-stop, turnout) = {
  import "/src/model.typ"
  import "/src/symbols/generic/turnout.typ" as symbols

  (
    track: model.track,
    buffer-stop: model.buffer-stop,
    turnout: model.bind(model.turnout, symbols.turnout),
  )
}
