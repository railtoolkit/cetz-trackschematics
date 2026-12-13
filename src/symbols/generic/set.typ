// The set generic: the elements of the model with the symbols of generic. A track
// schematic imports them with `import railtoolkit-trackschematics.generic: *`.
//
// Typst exports every name of a module, also the names that it imports. The elements are
// bound in a block, so that only they are exported and the imports stay inside it.

#let (track, buffer-stop, turnout) = {
  import "/src/model.typ"
  import "/src/symbols/generic/turnout.typ" as symbols

  // The turnout draws with the triangle when symbol is auto or not given
  let turnout(..args) = {
    let named = args.named()

    if named.at("symbol", default: auto) == auto {
      named.insert("symbol", symbols.turnout)
    }

    model.turnout(..args.pos(), ..named)
  }

  (model.track, model.buffer-stop, turnout)
}
