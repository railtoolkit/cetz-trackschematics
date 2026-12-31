#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/src/symbols/generic/track-end.typ": track-end as bracket
#import "/src/symbols/generic/track.typ": track as line
#import "/tests/symbols/sets/examples.typ": example
#import "/tests/symbols/sets/noting-end.typ": noted-ends, noting-end
#import "/tests/util.typ": cetz, on-base-layers

// The symbol of an end of a track: it draws each end that track-end or a track with a kind of
// end gives it, with the data that "Track end symbol" in the implementation
// manual describes and with the styles that it reads. The defaults of the styles belong to
// the symbol.

#let thickness(stroke) = stroke.at("thickness", default: none)

// The track of a set whose ends are drawn by `symbol`
#let track-with-ends(symbol) = railtoolkit-trackschematics.symbol-set(
  ..on-base-layers(track: line, track-end: symbol),
).track
#let paint(stroke) = stroke.at("paint", default: none)

// The points of the track below in the frame of its start and of its end. The start looks
// south, the end north-east.
#let (r1, r2) = (calc.round(calc.sqrt(2), digits: 6), calc.round(2 * calc.sqrt(2), digits: 6))
#let at-start = ((0, 0, 0), (-2, 0, 0), (-3, 1, 0))
#let at-end = ((-r2, -r1, 0), (-r1, 0, 0), (0, 0, 0))

// An end at the start and at the end of a track, drawn by the track and by track-end, inside
// a group with a frame of its own: each symbol is given the kind, the anchor, and the track
// with its name, its kind and its points in the frame of the end. The track and track-end
// take the kinds of ends by their short forms and in full, and the symbol is given them in
// full.
#for (name, kind, start, end) in (
  ("tr-1", "main", "]", "]--"),
  (none, "secondary", "buffer-stop", "sliding-buffer-stop"),
) {
  cetz.canvas({
    import cetz.draw: *
    import railtoolkit-trackschematics.generic: *

    group(name: "g", {
      translate((1, 1))
      let track = track-with-ends(noting-end("track"))
      track((0, 0), (north: 2), (north-east: 1), name: name, kind: kind, start: start, end: end)
      track-end((0, 0), kind: start, symbol: noting-end("element"))
      track-end((1, 3), kind: end, symbol: noting-end("element"))
    })

    get-ctx(ctx => {
      let track = (name: name, kind: kind)
      let expected = (
        (kind: "buffer-stop", anchor: "start", track: (..track, points: at-start)),
        (kind: "sliding-buffer-stop", anchor: "end", track: (..track, points: at-end)),
      )
      assert.eq(noted-ends(ctx, "track").map(entry => entry.end), expected)
      assert.eq(noted-ends(ctx, "element").map(entry => entry.end), expected)
    })
  })
}

// An end in another frame finds its track among the tracks drawn before it, and is given
// the points of that track in its own frame, whatever the frame of the canvas
#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  track((0, 0), (east: 4), name: "a")
  track((0, 1), (east: 1), name: "b", kind: "secondary")
  group({
    rotate(90deg)
    track-end((1, 0), symbol: noting-end("ends"))
  })
  track-end("a.end", symbol: noting-end("ends"))

  get-ctx(ctx => {
    let ends = noted-ends(ctx, "ends").map(entry => entry.end)
    assert.eq(ends.map(end => (end.anchor, end.track.name, end.track.kind)), (("start", "b", "secondary"), ("end", "a", "main")))
    assert.eq(ends.map(end => end.track.points), (((0, 0, 0), (-1, 0, 0)), ((-4, 0, 0), (0, 0, 0))))
  })
})

// The styles that the bracket of generic is given: its defaults, below what set-style sets
// for track-end, below the arguments of track-end, and the same for every end. A track
// passes no styles to its ends, also not the ones of its own symbol, and what is set for
// another element does not change them.
#for (user, args, check) in (
  (none, (:), s => assert.eq(thickness(s.stroke), 1.25pt)),
  ((track-end: (stroke: red)), (:), s => {
    assert.eq((paint(s.stroke), thickness(s.stroke)), (red, 1.25pt))
  }),
  ((track-end: (stroke: 3pt)), (:), s => assert.eq(thickness(s.stroke), 3pt)),
  ((track-end: (stroke: red)), (stroke: green), s => {
    assert.eq((paint(s.stroke), thickness(s.stroke)), (green, 1.25pt))
  }),
  ((track: (stroke: 3pt), turnout: (stroke: 5pt)), (:), s => {
    assert.eq(thickness(s.stroke), 1.25pt)
  }),
) {
  cetz.canvas({
    import cetz.draw: *
    import railtoolkit-trackschematics.generic: *

    if user != none {
      set-style(..user)
    }

    // Four ends for each track: one that the track draws, one without arguments, and two
    // with them
    let symbol = noting-end("ends", default-styles: bracket.default-styles)
    for i in range(2) {
      track-with-ends(symbol)((0, i), (east: 4), end: "]", stroke: blue)
      track-end((0, i), symbol: symbol)
      track-end((0, i), symbol: symbol, ..args)
      track-end((4, i), symbol: symbol, ..args)
    }

    get-ctx(ctx => {
      let styles = noted-ends(ctx, "ends").map(entry => entry.styles)
      let message = repr((user, args))
      assert.eq(styles.len(), 8, message: message)
      assert.eq(styles.slice(0, 4), styles.slice(4), message: message)
      assert.eq(styles.at(0), styles.at(1), message: message)
      assert.eq(styles.at(2), styles.at(3), message: message)
      assert.eq(styles.at(0).keys(), ("stroke",), message: message)
      check(styles.at(2))
      if args == (:) {
        assert.eq(styles.at(0), styles.at(2), message: message)
      }
    })
  })
}

// A symbol is given only the styles that it has defaults for, and its own defaults: those of
// a symbol drawn before have no effect on it
#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  set-style(track-end: (accent: red))
  track((0, 0), (east: 4))
  track-end((0, 0), symbol: noting-end("ends", default-styles: (accent: blue, width: 1)))
  track-end((4, 0), symbol: noting-end("ends", default-styles: (width: 2)), stroke: red, accent: green)
  track-end((0, 0), symbol: noting-end("ends", default-styles: (accent: blue, width: 3)))

  get-ctx(ctx => {
    let given = noted-ends(ctx, "ends").map(entry => entry.styles)
    assert.eq(given, ((accent: red, width: 1), (width: 2), (accent: red, width: 3)))
  })
})

// ends gives both ends of a track the same value, and start and end give one of them
// another, also none. Without any of them, a track has no ends.
#for (args, expected) in (
  ((:), ()),
  ((ends: "]"), (("start", "buffer-stop"), ("end", "buffer-stop"))),
  ((ends: "]", start: auto, end: auto), (("start", "buffer-stop"), ("end", "buffer-stop"))),
  ((ends: "]", end: "]--"), (("start", "buffer-stop"), ("end", "sliding-buffer-stop"))),
  ((ends: "]--", start: none), (("end", "sliding-buffer-stop"),)),
  ((start: "]--"), (("start", "sliding-buffer-stop"),)),
  ((end: "]"), (("end", "buffer-stop"),)),
  ((start: "dead-end", end: "open-end"), (("start", "dead-end"), ("end", "open-end"))),
) {
  cetz.canvas({
    import cetz.draw: *
    import railtoolkit-trackschematics.generic: *

    track-with-ends(noting-end("ends"))((0, 0), (east: 4), ..args)

    get-ctx(ctx => {
      let ends = noted-ends(ctx, "ends").map(entry => (entry.end.anchor, entry.end.kind))
      assert.eq(ends, expected, message: repr(args))
    })
  })
}

// An element given to ends, start or end is called with the first or the last point of the
// track in place of an end
#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  let element(point) = set-ctx(ctx => {
    ctx.shared-state.insert("points", ctx.shared-state.at("points", default: ()) + (point,))
    ctx
  })

  track((0, 0), (east: 4), ends: element)
  track-with-ends(noting-end("ends"))((0, 1), (east: 4), ends: "]", start: element)
  track((0, 2), (east: 4), end: element)

  get-ctx(ctx => {
    assert.eq(noted-ends(ctx, "ends").map(entry => entry.end.anchor), ("end",))
    assert.eq(ctx.shared-state.points, ((0, 0, 0), (4, 0, 0), (0, 1, 0), (4, 2, 0)))
  })
})

// The example of "Track end symbol" in the implementation manual, as it is there: crossbar
// draws a longer bar on the ends of the main track than on the end of the secondary one, and
// draw is given for the end of tr-1 the data that the manual shows
#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  let (definition, schematic) = example("/docs/implementation.typ", "crossbar")
  let line(..args) = {
    set-ctx(ctx => {
      ctx.shared-state.insert("lines", ctx.shared-state.at("lines", default: ()) + (args.pos(),))
      ctx
    })
    cetz.draw.line(..args)
  }
  let crossbar = eval(definition + "\ncrossbar", mode: "code", scope: (line: line))
  let noting = noting-end("ends", default-styles: crossbar.default-styles)
  let noted = (
    default-styles: crossbar.default-styles,
    draw: (end, ..styles) => {
      (noting.draw)(end, ..styles)
      (crossbar.draw)(end, ..styles)
    },
  )
  eval(schematic, mode: "code", scope: (track: track, track-end: track-end, crossbar: noted))

  get-ctx(ctx => {
    let ends = noted-ends(ctx, "ends").map(entry => entry.end)
    assert.eq(ends.at(1), (
      kind: "buffer-stop",
      anchor: "end",
      track: (name: "tr-1", points: ((-3, 0, 0), (0, 0, 0)), kind: "main"),
    ))
    assert.eq(ctx.shared-state.lines, (((0, -.3), (0, .3)),) * 2 + (((0, -.15), (0, .15)),))
  })
})
