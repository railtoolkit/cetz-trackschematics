// The set open-turnout: the elements of the model with the open turnout, whose
// alternative legs start with a small gap. A track schematic imports them with
// `import railtoolkit-trackschematics.open-turnout: *`. The elements without a symbol of
// their own come from generic. As in generic, the elements are bound in a block, so that
// only they are exported and the imports stay inside it.

#let (track, buffer-stop, turnout) = {
  import "/src/model.typ"
  import "/src/symbols/generic/set.typ" as generic
  import "/src/symbols/open-turnout/turnout.typ" as symbols

  // The elements of generic, but with the open turnout
  (..dictionary(generic), turnout: model.bind(model.turnout, symbols.turnout))
}
