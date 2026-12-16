#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/src/symbols/open-turnout/turnout.typ": turnout as open-turnout-symbol
#import "/src/symbols/generic/turnout.typ": turnout as triangle
#import "/tests/symbols/sets/bar.typ": turnout as bar
#import "/tests/symbols/sets/dot.typ": turnout as dot
#import "/tests/symbols/sets/dot-set.typ" as dot-set
#import "/tests/symbols/sets/examples.typ": example
#import "/tests/symbols/sets/noting-end.typ": noted-ends, noting-end
#import "/src/symbols/generic/track.typ": track as line
#import "/tests/util.typ": cetz

// A track schematic gets its symbols from the set that it imports the elements from. A set
// has exactly the elements of generic and differs from it only in their symbols.
// open-turnout and dot-set are sets built on generic, with the open turnout and with dot
// as the turnout, and dot-set with ends of its own. dot and bar, and the track schematics and the set at the end, are the code of
// the examples in the manual and the implementation manual.

#let model = railtoolkit-trackschematics.model
#let generic = railtoolkit-trackschematics.generic
#let open-turnout = railtoolkit-trackschematics.open-turnout

// The package exports the model and the sets, and nothing else
#assert.eq(dictionary(railtoolkit-trackschematics).keys().sorted(), ("generic", "model", "open-turnout"))

// Every set has exactly the elements of generic. In open-turnout only the turnout differs,
// in dot-set also the track and its ends.
#let elements = dictionary(generic).keys().sorted()
#assert.eq(elements, ("track", "track-end", "turnout"))

#for symbols in (generic, open-turnout, dot-set) {
  assert.eq(dictionary(symbols).keys().sorted(), elements, message: repr(symbols))
}

#for (symbols, same) in ((open-turnout, ("track", "track-end")), (dot-set, ())) {
  for (element, value) in dictionary(symbols) {
    assert.eq(value == dictionary(generic).at(element), element in same, message: element)
  }
}

// The track of a set draws the ends that it is given as a kind with the symbol of the ends of
// that set, as its track-end does, also with a second import line. dot-set notes the ends
// that it draws.
#for (schematic-set, track-set, noted) in (
  (generic, none, 0),
  (open-turnout, none, 0),
  (dot-set, none, 4),
  (generic, dot-set, 2),
  (dot-set, generic, 2),
  (open-turnout, dot-set, 2),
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

// bind binds further symbols to the parameters that they are named after: the track draws
// the ends that it is given as a kind with the symbol bound to _end-symbol, also when
// _end-symbol is auto, and a symbol given to _end-symbol takes its place, as for symbol.
// none stands for no argument.
#for (track, end-symbol, expected) in (
  (model.bind(model.track, line, _end-symbol: noting-end("a")), none, "a"),
  (model.bind(model.track, line, _end-symbol: noting-end("a")), auto, "a"),
  (model.bind(model.track, line, _end-symbol: noting-end("a")), noting-end("b"), "b"),
  (model.bind(model.bind(model.track, line, _end-symbol: noting-end("a")), line, _end-symbol: noting-end("b")), none, "b"),
  (model.bind(generic.track, line, _end-symbol: noting-end("a")), none, "a"),
  (model.bind(dot-set.track, line, _end-symbol: noting-end("a")), none, "a"),
  (model.bind(model.track.with(_end-symbol: noting-end("a")), line), none, "a"),
) {
  cetz.canvas({
    import cetz.draw: get-ctx

    track((0, 0), (east: 2), start: "]", end: "buffer-stop", ..if end-symbol != none { (_end-symbol: end-symbol) })

    get-ctx(ctx => {
      for key in ("a", "b", "dot-set") {
        let kinds = noted-ends(ctx, key).map(entry => entry.end.kind)
        assert.eq(kinds, if key == expected { ("buffer-stop",) * 2 } else { () }, message: key)
      }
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
#check-symbol(open-turnout.turnout, open-turnout-symbol, "open-turnout")
#check-symbol(open-turnout.turnout.with(symbol: auto), open-turnout-symbol, "open-turnout, auto")
#check-symbol(dot-set.turnout, dot, "dot-set")
#check-symbol(dot-set.turnout.with(symbol: auto), dot, "dot-set, auto")

// A symbol given to the turnout of a set takes the place of the symbol of the set, and a
// symbol in the call takes the place of one bound with with
#check-symbol(generic.turnout.with(symbol: dot), dot, "generic with dot")
#check-symbol(dot-set.turnout.with(symbol: triangle), triangle, "dot-set with triangle")
#check-symbol(open-turnout.turnout.with(symbol: triangle), triangle, "open-turnout with triangle")
#check-symbol(dot-set.turnout.with(symbol: bar), bar, "dot-set with bar")
#check-symbol(generic.turnout.with(symbol: dot).with(symbol: bar), bar, "bound twice")

// A symbol bound to the element of another set takes the place of the symbol of that set,
// and the symbol bound last is the one that draws
#check-symbol(model.bind(generic.turnout, dot), dot, "generic bound to dot")
#check-symbol(model.bind(open-turnout.turnout, bar), bar, "open-turnout bound to bar")
#check-symbol(model.bind(model.bind(model.turnout, dot), bar), bar, "bound to dot, then bar")
#check-symbol(model.bind(generic.turnout, dot).with(symbol: bar), bar, "bound to dot, with bar")

// A bound element passes on all other arguments: the coordinate, the name, preferred,
// strict and the styles
#for (point, name, preferred, strict, fill) in (
  ("tr-1.2", "w1", "tr-2", false, red),
  ((2, 0), "w2", ("tr-1", "tr-2"), true, blue),
) {
  cetz.canvas({
    import cetz.draw: get-ctx
    import generic: track
    let turnout = model.bind(model.turnout, dot)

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

// The turnout of the model belongs to no set: given a symbol, it draws with it
#check-symbol(model.turnout.with(symbol: dot), dot, "model with dot")
#check-symbol(model.turnout.with(symbol: bar), bar, "model with bar")

// The same track schematic with the elements of another set changes only the symbol of the
// turnout, also in dot-set, whose track draws the same line as the one of generic, and a
// second import line takes one element from another set
#for (schematic-set, turnout-set, expected) in (
  (generic, none, triangle),
  (open-turnout, none, open-turnout-symbol),
  (dot-set, none, dot),
  (generic, open-turnout, open-turnout-symbol),
  (open-turnout, generic, triangle),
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

// The example of the parameter symbol in the manual, as it is there: a turnout with
// auto, the triangle, and one with dot, which is filled like the stroke of the canvas
#cetz.canvas({
  import cetz.draw: *
  import generic: *

  let schematic = example("/src/model.typ", "dot", prefix: "/// ").schematic
  eval(schematic, mode: "code", scope: (track: track, turnout: turnout, dot: dot))

  get-ctx(ctx => {
    let (first, second) = ctx.trackschematics.turnouts
    assert(first.draw == triangle.draw and second.draw == dot.draw)
    assert.eq(second.styles, (fill: ctx.style.stroke.paint))
  })
})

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

// The example of set.typ in "Writing a set" in the implementation manual, as it is there:
// a set built on the model and generic draws a simple and a three-way turnout with ring
// and its default stroke, without the parameter symbol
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
