#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/src/elements.typ" as elements-without-set
#import "/src/symbols/extended/turnout.typ": turnout as open-turnout-symbol
#import "/src/symbols/generic/turnout.typ": turnout as triangle
#import "/tests/symbols/sets/bar.typ": turnout as bar
#import "/tests/symbols/sets/dot.typ": turnout as dot
#import "/tests/symbols/sets/dot-set.typ" as dot-set
#import "/tests/symbols/sets/examples.typ": example
#import "/tests/symbols/sets/noting-end.typ": noted-ends, noting-end
#import "/src/symbols/extended/track.typ": track as extended-line
#import "/src/symbols/generic/track-end.typ": track-end as bracket
#import "/src/symbols/generic/track.typ": track as line
#import "/tests/util.typ": cetz, on-base-layers

// A track schematic gets its symbols from the set that it imports the elements from. A set
// has exactly the elements of generic and differs from it only in their symbols.
// extended has a track of its own and the open turnout, and dot-set has the track of
// generic, dot as the turnout and ends of its own. bar and ring, and the track
// schematics that use them, are the code of the examples in the implementation manual.

#let symbol-set = railtoolkit-trackschematics.symbol-set
#let generic = railtoolkit-trackschematics.generic
#let extended = railtoolkit-trackschematics.extended

// The package exports symbol-set and the sets, and nothing else
#assert.eq(dictionary(railtoolkit-trackschematics).keys().sorted(), ("extended", "generic", "symbol-set"))

// Every set has exactly the elements of generic, layer and symbols
#let elements = dictionary(generic).keys().sorted()
#assert.eq(elements, ("layer", "symbols", "track", "track-end", "turnout"))

#for symbols in (generic, extended, dot-set) {
  assert.eq(dictionary(symbols).keys().sorted(), elements, message: repr(symbols))
}

// symbols are those that the elements of the set are bound to: bound again, they give the same
// elements
#for of-set in (generic, extended, dot-set) {
  let bound-again = symbol-set(..on-base-layers(..of-set.symbols))
  for element in ("track", "track-end", "turnout") {
    assert(dictionary(of-set).at(element) == bound-again.at(element), message: element)
  }
}
#assert(extended.symbols.turnout == open-turnout-symbol and extended.symbols.track-end == bracket)

// Each set has the kinds of the symbols that it binds, with main for tracks and buffer-stop
// for ends, and its elements take each of them. The track symbol has styles of their own
// for each kind, in the same order, and each short form of an end stands for a kind of end.
// Another kind stops the compilation with an error, so that is checked by hand.
#for (symbols, track-symbol, end-symbol) in ((generic, line, bracket), (extended, extended-line, bracket)) {
  assert("main" in track-symbol.kinds, message: repr(track-symbol.kinds))
  assert.eq(track-symbol.default-styles.kind.keys(), track-symbol.kinds.keys())
  assert("buffer-stop" in end-symbol.kinds, message: repr(end-symbol.kinds))
  for kind in end-symbol.short-forms.values() {
    assert(kind in end-symbol.kinds, message: kind)
  }

  cetz.canvas({
    for (i, kind) in track-symbol.kinds.keys().enumerate() {
      (symbols.track)((0, -i), (east: 2), kind: kind)
    }
    for kind in end-symbol.kinds.keys() + end-symbol.short-forms.keys() {
      (symbols.track-end)((0, 0), kind: kind)
    }
  })
}

// The kinds of ends and their short forms are those of the symbol that the set binds to
// track-end: here wall, "|" for short. A track and track-end take it in full and by its
// short form, and give it to the symbol in full. A symbol given to an end does not change
// the kinds: the one given here does not have wall. Without a set, an end has only the kind
// buffer-stop.
#{
  let walls = (
    ..noting-end("walls"),
    kinds: (buffer-stop: "buffer stop", wall: "wall"),
    short-forms: ("|": "wall"),
  )
  let (track, track-end) = symbol-set(..on-base-layers(track: line, track-end: walls))

  cetz.canvas({
    import cetz.draw: get-ctx

    track((0, 0), (east: 2), start: "|", end: "wall")
    track-end((0, 0), kind: "|", symbol: noting-end("given"))
    elements-without-set.track-end((2, 0), symbol: noting-end("without set"))

    get-ctx(ctx => {
      assert.eq(noted-ends(ctx, "walls").map(entry => entry.end.kind), ("wall", "wall"))
      assert.eq(noted-ends(ctx, "given").map(entry => entry.end.kind), ("wall",))
      assert.eq(noted-ends(ctx, "without set").map(entry => entry.end.kind), ("buffer-stop",))
    })
  })
}

// The track of a set draws the ends that it is given as a kind with the symbol of the ends of
// that set, as its track-end does, also with a second import line. dot-set notes the ends
// that it draws.
#for (schematic-set, track-set, noted) in (
  (generic, none, 0),
  (extended, none, 0),
  (dot-set, none, 4),
  (generic, dot-set, 2),
  (dot-set, generic, 2),
  (extended, dot-set, 2),
) {
  cetz.canvas({
    import cetz.draw: get-ctx
    import schematic-set: *
    import (if track-set == none { schematic-set } else { track-set }): track

    track((0, 0), (east: 2), ends: "]")
    track((0, 1), (east: 2))
    track-end((0, 1))
    track-end((2, 1))

    get-ctx(ctx => {
      let kinds = noted-ends(ctx, "dot-set").map(entry => entry.end.kind)
      assert.eq(kinds, ("buffer-stop",) * noted, message: repr((schematic-set, track-set)))
    })
  })
}

// symbol-set returns the elements that it is given symbols for, each with all of these
// symbols: an element draws with its own, and a track draws the ends that it is given as a
// kind with the symbol for track-end, as the track-end of the same set does. With them come
// layer and symbols. symbol-set leaves out the elements that it is given no symbol for. An
// element that does not exist, and an end given as a kind to a track without a symbol for
// track-end, stop the compilation with an error, so they are checked by hand.
#for symbols in (
  (track: line, track-end: noting-end("a")),
  (turnout: dot, track-end: noting-end("a"), track: line),
) {
  let elements = symbol-set(..on-base-layers(..symbols))
  assert.eq(elements.keys().sorted(), ("layer", "symbols", ..symbols.keys()).sorted())
  assert.eq(elements.symbols, symbols)

  cetz.canvas({
    import cetz.draw: get-ctx

    (elements.track)((0, 0), (east: 2), start: "]", end: "buffer-stop")
    (elements.track-end)((0, 0))

    get-ctx(ctx => {
      assert.eq(noted-ends(ctx, "a").map(entry => entry.end.kind), ("buffer-stop",) * 3)
    })
  })
}

// A track without a symbol for track-end draws, if it is given no end as a kind
#cetz.canvas((symbol-set(..on-base-layers(track: line)).track)((0, 0), (east: 2)))

// symbol-set takes symbols at the limits of the rules for the symbols of a set (see "Symbols"
// in the implementation manual), and the elements draw with them: a symbol without the entries
// kinds and short-forms, which has the default kind only, several short forms for one kind,
// and styles under kind for only some of the kinds. A symbol that breaks a rule stops the
// compilation with an error, so that is checked by hand.
#{
  let (track: bare-track) = symbol-set(..on-base-layers(track: (default-styles: (stroke: auto), draw: line.draw)))
  let (track: some-track) = symbol-set(..on-base-layers(
    track: (..line, default-styles: (stroke: auto, kind: (secondary: (stroke: 1pt)))),
  ))
  let (track, track-end) = symbol-set(..on-base-layers(
    track: line,
    track-end: (..noting-end("forms"), short-forms: ("]": "buffer-stop", "[": "buffer-stop")),
  ))
  let (track: bare-end-track) = symbol-set(..on-base-layers(
    track: line,
    track-end: (default-styles: (:), draw: noting-end("bare").draw),
  ))

  cetz.canvas({
    import cetz.draw: get-ctx

    bare-track((0, 0), (east: 2))
    some-track((0, -1), (east: 2), kind: "secondary")
    some-track((0, -2), (east: 2))
    track((0, -3), (east: 2), start: "]", end: "[")
    bare-end-track((0, -4), (east: 2), ends: "buffer-stop")

    get-ctx(ctx => {
      assert.eq(noted-ends(ctx, "forms").map(entry => entry.end.kind), ("buffer-stop",) * 2)
      assert.eq(noted-ends(ctx, "bare").map(entry => entry.end.kind), ("buffer-stop",) * 2)
    })
  })
}

// Draws a simple turnout with `turnout` and checks that it has the symbol `expected`
#let check-symbol(turnout, expected, message) = cetz.canvas({
  import cetz.draw: *
  import generic: track

  track((0, 0), (east: 4), name: "tr-1")
  track("tr-1.2", (north-east: 1), (east: 1))
  turnout("tr-1.2")

  get-ctx(ctx => {
    let turnouts = ctx.trackschematics.turnouts
    assert.eq(turnouts.len(), 1, message: message)
    assert(turnouts.first().draw == expected.draw, message: message)
  })
})

// The turnout of a set draws with the symbol of the set, also for symbol: auto
#check-symbol(generic.turnout, triangle, "generic")
#check-symbol(generic.turnout.with(symbol: auto), triangle, "generic, auto")
#check-symbol(extended.turnout, open-turnout-symbol, "extended")
#check-symbol(extended.turnout.with(symbol: auto), open-turnout-symbol, "extended, auto")
#check-symbol(dot-set.turnout, dot, "dot-set")
#check-symbol(dot-set.turnout.with(symbol: auto), dot, "dot-set, auto")

// A symbol given to the turnout of a set takes the place of the symbol of the set, and a
// symbol in the call takes the place of one bound with with
#check-symbol(generic.turnout.with(symbol: dot), dot, "generic with dot")
#check-symbol(dot-set.turnout.with(symbol: triangle), triangle, "dot-set with triangle")
#check-symbol(extended.turnout.with(symbol: triangle), triangle, "extended with triangle")
#check-symbol(dot-set.turnout.with(symbol: bar), bar, "dot-set with bar")
#check-symbol(generic.turnout.with(symbol: dot).with(symbol: bar), bar, "bound twice")

// A turnout that symbol-set gives a symbol draws with it, and a symbol given to it takes its
// place
#check-symbol(symbol-set(..on-base-layers(turnout: dot)).turnout, dot, "bound to dot")
#check-symbol(symbol-set(..on-base-layers(turnout: dot)).turnout.with(symbol: bar), bar, "bound to dot, with bar")

// A bound element passes on all other arguments: the coordinate, the name, preferred,
// strict and the styles
#for (point, name, preferred, strict, fill) in (
  ("tr-1.2", "w1", "tr-2", false, red),
  ((2, 0), "w2", ("tr-1", "tr-2"), true, blue),
) {
  cetz.canvas({
    import cetz.draw: get-ctx
    import generic: track
    let turnout = symbol-set(..on-base-layers(turnout: dot)).turnout

    track((0, 0), (east: 4), name: "tr-1")
    track("tr-1.2", (north-east: 1), (east: 1), name: "tr-2")
    turnout(point, name: name, preferred: preferred, strict: strict, fill: fill)

    get-ctx(ctx => {
      let turnout = ctx.trackschematics.turnouts.first()
      assert(turnout.draw == dot.draw, message: name)
      assert.eq(
        (turnout.center-raw, turnout.name, turnout.preferred, turnout.strict, turnout.styles),
        (point, name, (preferred,).flatten(), strict, (fill: fill)),
      )
    })
  })
}

// The turnout in elements.typ belongs to no set: given a symbol, it draws with it
#check-symbol(elements-without-set.turnout.with(symbol: dot), dot, "without set, with dot")
#check-symbol(elements-without-set.turnout.with(symbol: bar), bar, "without set, with bar")

// The same track schematic with the elements of another set changes only the symbol of the
// turnout, also in dot-set, whose track draws the same line as the one of generic, and a
// second import line takes one element from another set
#for (schematic-set, turnout-set, expected) in (
  (generic, none, triangle),
  (extended, none, open-turnout-symbol),
  (dot-set, none, dot),
  (generic, extended, open-turnout-symbol),
  (extended, generic, triangle),
  (generic, dot-set, dot),
  (dot-set, generic, triangle),
) {
  cetz.canvas({
    import cetz.draw: *
    import schematic-set: *
    import (if turnout-set == none { schematic-set } else { turnout-set }): turnout

    track((0, 0), (east: 4), name: "tr-1")
    track("tr-1.2", (north-east: 1), (east: 1), name: "tr-2")
    turnout("tr-1.2")

    get-ctx(ctx => {
      let message = repr((schematic-set, turnout-set))
      assert.eq(ctx.trackschematics.tracks.keys(), ("tr-1", "tr-2"), message: message)
      assert(ctx.trackschematics.turnouts.first().draw == expected.draw, message: message)
    })
  })
}

// The example of "Draw function" in the implementation manual, as it is there: bar with
// its default stroke, and with a red one given to the turnout, on a simple and a three-way
// turnout
#cetz.canvas({
  import cetz.draw: *
  import generic: *

  let schematic = example("/docs/implementation.typ", "bar").schematic
  eval(schematic, mode: "code", scope: (track: track, turnout: turnout, bar: bar))

  get-ctx(ctx => {
    let (first, second) = ctx.trackschematics.turnouts
    assert(first.draw == bar.draw and second.draw == bar.draw)
    assert.eq((first.styles.keys(), second.styles.keys()), (("stroke",), ("stroke",)))
    assert.eq(first.styles.stroke.thickness, 4pt)
    assert.eq((second.styles.stroke.thickness, second.styles.stroke.paint), (4pt, red))
    assert.eq((first.legs.len(), second.legs.len()), (3, 4))
  })
})

// The example of "Sets outside the package" in the implementation manual, as it is there, with
// nothing but the package: its turnout draws a simple and a three-way turnout with ring and
// its default stroke, without the parameter symbol
#cetz.canvas({
  import cetz.draw: *
  import generic: *

  let (definition, schematic) = example("/docs/implementation.typ", "ring")
  let ring = eval(definition + "\nring", mode: "code", scope: (cetz: cetz))
  eval(schematic, mode: "code", scope: (railtoolkit-trackschematics: railtoolkit-trackschematics, ring: ring))

  get-ctx(ctx => {
    let (first, second) = ctx.trackschematics.turnouts
    assert(first.draw == ring.draw and second.draw == ring.draw)
    assert.eq((first.styles.keys(), second.styles.keys()), (("stroke",), ("stroke",)))
    assert.eq((first.styles.stroke.thickness, second.styles.stroke.thickness), (1pt, 1pt))
    assert.eq((first.legs.len(), second.legs.len()), (3, 4))
  })
})
