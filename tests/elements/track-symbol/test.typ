#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/src/symbols/generic/track.typ": track as line-symbol
#import "/tests/symbols/sets/examples.typ": example
#import "/tests/util.typ": cetz, on-base-layers

// The parameter symbol of a track: the symbol given to it draws the track, with the data
// that "Track symbol" in the implementation manual describes and with the styles that it
// reads. The defaults of the styles belong to the symbol. A style cannot choose the symbol.

#let thickness(stroke) = stroke.at("thickness", default: none)
#let paint(stroke) = stroke.at("paint", default: none)

// The track of a set with the kinds of generic and siding
#let track-with-siding = railtoolkit-trackschematics.symbol-set(..on-base-layers(
  track: (..line-symbol, kinds: (..line-symbol.kinds, siding: "siding")),
)).track

// Appends `entry` to the list `key` in ctx, so a check after the track sees what happened
#let note(key, entry) = cetz.draw.set-ctx(ctx => {
  ctx.insert(key, ctx.at(key, default: ()) + (entry,))
  ctx
})

// A symbol with the defaults `default-styles` that notes the track and the styles it is given
#let noting(default-styles: (:)) = (
  default-styles: default-styles,
  draw: (track, ..styles) => note("given", (track: track, styles: styles.named())),
)

// A symbol given to the track of a set draws it in place of the line, with the name, the
// points in the frame of the track and the kind. Positions and anchors stay those of the
// track, and the elements at its ends are drawn.
#for (name, kind) in (("tr-1", "main"), (none, "secondary")) {
  cetz.canvas({
    import cetz.draw: *
    import railtoolkit-trackschematics.generic: *

    group(name: "g", {
      translate((1, 1))
      track(
        (0, 0), (east: 2), (north-east: 1),
        name: name,
        kind: kind,
        end: point => note("ends", point),
        symbol: noting(),
      )

      // What is noted in a group stays in it
      get-ctx(ctx => {
        let given = ctx.given.map(entry => entry.track)
        assert.eq(given, ((name: name, points: ((0, 0, 0), (2, 0, 0), (3, 1, 0)), kind: kind),))
        assert.eq(ctx.ends, ((3, 1, 0),))
      })
    })

    if name != none {
      get-ctx(ctx => {
        assert.eq(cetz.coordinate.resolve(ctx, "g.tr-1.2").at(1), (3, 1, 0))
        assert.eq(cetz.coordinate.resolve(ctx, "g.tr-1.end").at(1), (4, 2, 0))
      })
    }
  })
}

// The styles that the line of generic is given, which are those for the kind of the track:
// what set-style sets for tracks takes precedence over its defaults, at every depth, the
// values under kind for its kind replace those for every kind, and the arguments of the
// track take precedence over all of them. A kind without values of its own has the styles
// for every kind, which take the stroke of the canvas. What is set for another element does
// not change them. `check` gets the styles of a main track, a secondary track and a siding,
// a kind of a set that has the kinds of generic and siding.
#for (user, args, check) in (
  (none, (:), (main, secondary, siding) => {
    assert.eq(thickness(main.stroke), 2pt)
    assert.eq(thickness(secondary.stroke), 1pt)
  }),
  // The stroke of the canvas: each kind keeps its width, and a kind without values of its
  // own takes all of it
  ((stroke: olive + 3pt), (:), (main, secondary, siding) => {
    assert.eq((paint(main.stroke), thickness(main.stroke)), (olive, 2pt))
    assert.eq((paint(secondary.stroke), thickness(secondary.stroke)), (olive, 1pt))
    assert.eq((paint(siding.stroke), thickness(siding.stroke)), (olive, 3pt))
  }),
  // Some of the keys: the others are added, and every kind takes them
  ((track: (stroke: red)), (:), (main, secondary, siding) => {
    assert.eq((paint(main.stroke), thickness(main.stroke)), (red, 2pt))
    assert.eq((paint(secondary.stroke), thickness(secondary.stroke)), (red, 1pt))
    assert.eq(paint(siding.stroke), red)
  }),
  // A width for every kind changes only a kind without a width of its own
  ((stroke: olive, track: (stroke: 3pt)), (:), (main, secondary, siding) => {
    assert.eq((thickness(main.stroke), thickness(secondary.stroke)), (2pt, 1pt))
    assert.eq((paint(siding.stroke), thickness(siding.stroke)), (olive, 3pt))
  }),
  // All of the keys, with part of their values: the rest of the values is added
  ((track: (stroke: red, kind: (secondary: (stroke: blue)))), (:), (main, secondary, siding) => {
    assert.eq((paint(main.stroke), thickness(main.stroke)), (red, 2pt))
    assert.eq((paint(secondary.stroke), thickness(secondary.stroke)), (blue, 1pt))
  }),
  // A key below another key that is not set at all
  ((track: (kind: (secondary: (stroke: (dash: "dashed"))))), (:), (main, secondary, siding) => {
    assert.eq((secondary.stroke.dash, thickness(secondary.stroke)), ("dashed", 1pt))
    assert.eq(main.stroke.at("dash", default: none), none)
  }),
  // A kind that the defaults do not have takes the rest from the styles for every kind
  ((stroke: 3pt, track: (kind: (siding: (stroke: green)))), (:), (main, secondary, siding) => {
    assert.eq((paint(siding.stroke), thickness(siding.stroke)), (green, 3pt))
    assert.eq(thickness(secondary.stroke), 1pt)
  }),
  // A value of the user wins over the default, also if the default is a different kind of value
  ((track: (kind: (main: (stroke: (thickness: 3pt)), secondary: (stroke: blue + 5pt)))), (:), (main, secondary, siding) => {
    assert.eq((thickness(main.stroke), thickness(secondary.stroke)), (3pt, 5pt))
  }),
  // An argument wins over set-style and over the styles of the kind
  ((track: (stroke: red, kind: (secondary: (stroke: blue)))), (stroke: green + 4pt), (main, secondary, siding) => {
    assert.eq((paint(main.stroke), thickness(main.stroke)), (green, 4pt))
    assert.eq((paint(secondary.stroke), thickness(secondary.stroke)), (green, 4pt))
  }),
  ((:), (stroke: 4pt), (main, secondary, siding) => {
    assert.eq((thickness(main.stroke), thickness(secondary.stroke)), (4pt, 4pt))
  }),
  // What is set for the turnout does not change the track
  ((turnout: (stroke: 5pt)), (:), (main, secondary, siding) => {
    assert.eq((thickness(main.stroke), thickness(secondary.stroke)), (2pt, 1pt))
  }),
) {
  cetz.canvas({
    import cetz.draw: *
    import railtoolkit-trackschematics.generic: *

    if user != none {
      set-style(..user)
    }

    let symbol = noting(default-styles: line-symbol.default-styles)
    for (i, kind) in ("main", "secondary", "siding").enumerate() {
      track-with-siding((0, i), (east: 4), kind: kind, symbol: symbol, ..args)
    }

    get-ctx(ctx => {
      assert.eq(ctx.given.map(entry => entry.track.kind), ("main", "secondary", "siding"))
      for entry in ctx.given {
        assert.eq(entry.styles.keys(), ("stroke",), message: repr((user, args)))
      }
      check(..ctx.given.map(entry => entry.styles))
    })
  })
}

// A kind has the styles for every kind where it has no values of its own, also where these
// come from the defaults of the symbol
#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  set-style(track: (kind: (secondary: (accent: red), siding: (accent: green))))
  let symbol = noting(default-styles: (stroke: 2pt, accent: blue, kind: (secondary: (stroke: 1pt))))
  for (i, kind) in ("main", "secondary", "siding").enumerate() {
    track-with-siding((0, i), (east: 4), kind: kind, symbol: symbol)
  }

  get-ctx(ctx => {
    let given = ctx.given.map(entry => (thickness(entry.styles.stroke), entry.styles.accent))
    assert.eq(given, ((2pt, blue), (1pt, red), (2pt, green)))
  })
})

// A symbol is given only the styles that it has defaults for, and its own defaults: those of
// a symbol drawn before have no effect on it
#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  set-style(track: (accent: red))
  track((0, 0), (east: 4), symbol: noting(default-styles: (accent: blue, width: 1)))
  track((0, 1), (east: 4), symbol: noting(default-styles: (width: 2)), stroke: red, accent: green)
  track((0, 2), (east: 4), symbol: noting(default-styles: (accent: blue, width: 3)))

  get-ctx(ctx => {
    let given = ctx.given.map(entry => entry.styles)
    assert.eq(given, ((accent: red, width: 1), (width: 2), (accent: red, width: 3)))
  })
})

// A symbol set for the track with set-style is not drawn, neither in place of the line
// nor in place of a symbol that the track is given
#for given in (auto, noting()) {
  cetz.canvas({
    import cetz.draw: *
    import railtoolkit-trackschematics.generic: *

    set-style(track: (symbol: (default-styles: (:), draw: (track, ..styles) => note("styled", track))))
    track((0, 0), (east: 4), symbol: given)

    get-ctx(ctx => {
      assert("styled" not in ctx)
      assert.eq(ctx.at("given", default: ()).len(), if given == auto { 0 } else { 1 })
    })
  })
}

// The example of "Track symbol" in the implementation manual, as it is there: marked draws
// a line through the points of each track and a ring at each point, and draw is given for
// the first track the data that the manual shows
#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  let (definition, schematic) = example("/docs/implementation.typ", "marked")
  let line(..args) = {
    note("lines", args.pos())
    cetz.draw.line(..args)
  }
  let circle(..args) = {
    note("rings", args.pos().first())
    cetz.draw.circle(..args)
  }
  let marked = eval(definition + "\nmarked", mode: "code", scope: (line: line, circle: circle))
  let noted = (
    default-styles: marked.default-styles,
    draw: (track, ..styles) => {
      note("given", track)
      (marked.draw)(track, ..styles)
    },
  )
  eval(schematic, mode: "code", scope: (track: track, marked: noted))

  get-ctx(ctx => {
    let points = ctx.given.map(track => track.points)
    assert.eq(ctx.given.first(), (name: "tr-1", points: ((0, 0, 0), (2, 0, 0), (3, 1, 0), (4, 1, 0)), kind: "main"))
    assert.eq(ctx.lines, points)
    assert.eq(ctx.rings, points.join())
  })
})
