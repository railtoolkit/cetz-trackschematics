// A second set for the tests, built like generic: its elements, with the dot as the
// symbol of the turnout

#let (track, buffer-stop, turnout) = {
  import "/src/model.typ"
  import "/tests/symbols/sets/dot.typ" as symbols

  let turnout(..args) = {
    let named = args.named()

    if named.at("symbol", default: auto) == auto {
      named.insert("symbol", symbols.turnout)
    }

    model.turnout(..args.pos(), ..named)
  }

  (model.track, model.buffer-stop, turnout)
}
