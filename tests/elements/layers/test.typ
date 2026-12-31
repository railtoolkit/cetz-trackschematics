#set page(width: auto, height: auto, margin: 1em)

#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/src/elements.typ" as elements-without-set
#import "/src/layers.typ": base, layer-numbers
#import "/src/symbols/generic/track.typ": track as track-symbol
#import "/tests/util.typ": cetz

#let symbol-set = railtoolkit-trackschematics.symbol-set

// The package draws on layers, which lie over each other whatever the order in which a
// track schematic draws on them. This file draws in the opposite order to the layers, and
// ref.typ draws the same pictures by hand in the order of the layers, from the bottom.

// The base layers lie in the order of the list from the top. The foreground is layer 0 of
// CeTZ, where what is drawn without on-layer lies, and the others lie below it.
#let base-numbers = layer-numbers(base)
#assert.eq(base-numbers.keys(), base)
#assert.eq(base-numbers.foreground, 0)
#assert.eq(base-numbers.values(), base-numbers.values().sorted().rev())
#assert.eq(base-numbers.values().dedup().len(), base.len())

// A set lists layers of its own between the base layers and below them, and with any number
// of them: they lie in the order of the list, and the base layers keep their numbers, so
// that the elements of sets with different lists lie in the same order. The sublayers of a
// layer lie in their order too, from the layer itself down, and none reaches the next layer,
// whatever their number.
#let lists = (
  base,
  ("foreground", "signals", "fittings", "tracks", "background"),
  ("foreground", "fittings", "tracks", "halo", "background"),
  ("foreground", "fittings", "tracks", "background", "shadow"),
  ("foreground", "fittings", "first", "second", "third", "tracks", "background"),
  ("foreground", "a", "fittings", "b", "tracks", "c", "d", "background", "e", "f"),
  ("foreground", "fittings", "tracks") + range(40).map(i => "x" + str(i)) + ("background",),
)
#for names in lists {
  let numbers = layer-numbers(names)
  assert.eq(numbers.keys(), names)
  assert.eq(numbers.values(), numbers.values().sorted().rev(), message: repr(numbers))
  assert.eq(numbers.values().dedup().len(), names.len(), message: repr(numbers))
  for name in base {
    assert.eq(numbers.at(name), base-numbers.at(name), message: repr(numbers))
  }

  for layer in names {
    for count in (1, 2, 7, 50) {
      let below = range(count).map(index => "sub-" + str(index))
      let all = layer-numbers(names, sublayers: ((layer): below))
      let sublayers = below.map(name => all.at(layer + "." + name))

      for name in names {
        assert.eq(all.at(name), numbers.at(name), message: "a sublayer moves " + name)
      }
      assert.eq(sublayers.first(), numbers.at(layer))
      assert.eq(sublayers, sublayers.sorted().rev(), message: repr(sublayers))
      assert.eq(sublayers.dedup().len(), count, message: repr(sublayers))
      let below = numbers.values().filter(number => number < numbers.at(layer))
      assert(below.all(number => number < sublayers.last()), message: repr((sublayers, below)))
    }
  }
}

// All tracks lie on the same layer, whatever their kind, so a later one covers an earlier one
#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  track((0, 0), (east: 3), stroke: blue + 6pt)
  track((1, -1), (north: 2), kind: "secondary", stroke: red + 6pt)
  track((0, .5), (east: 3), stroke: green + 6pt)
})

#pagebreak()

// The end of a track lies over a track that is drawn after it
#let disc = (
  default-styles: (fill: white),
  draw: (end, ..styles) => cetz.draw.circle((0, 0), radius: .3, stroke: none, ..styles),
)

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  track((0, 0), (east: 3), name: "tr-1")
  track-end("tr-1.end", symbol: disc)
  track((3, -1), (north: 2), stroke: red + 6pt)
})

#pagebreak()

// What a track schematic draws by itself is on the foreground, over the package, also
// before the tracks, the turnout and the end. What lies under the track schematic goes on
// the background, also after the tracks.
#let turnout-disc = (
  default-styles: (fill: white),
  draw: (turnout, ..styles) => cetz.draw.circle((0, 0), radius: .3, stroke: none, ..styles),
)

#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  rect((.5, -.5), (1.5, .5), fill: green, stroke: none)
  rect((2.2, -.2), (2.8, .2), fill: green, stroke: none)
  rect((3.1, -.5), (3.6, .5), fill: green, stroke: none)
  track((0, 0), (east: 3), stroke: blue + 6pt, name: "tr-1")
  track-end("tr-1.end", symbol: turnout-disc)
  turnout((1, 0), symbol: turnout-disc, strict: false)
  track((1, 0), (north-east: 1), stroke: blue + 6pt)
  layer("background", rect((2, -.5), (3, .5), fill: yellow, stroke: none))
  track((2.5, -1), (north: 2), stroke: blue + 6pt)
})

#pagebreak()

// The layers hold across groups: the end of a track in a group lies over a track that is
// drawn after the group, also when the group is moved
#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  group({
    translate((1, -1))
    track((0, 0), (north: 1), stroke: red + 6pt, end: track-end.with(symbol: disc))
  })
  track((0, 0), (east: 3), stroke: blue + 6pt)
})

#pagebreak()

// A symbol that is written in a track schematic can put a part of what it draws on another
// layer, with the layer of a set. This one draws a wide halo on `layer-name` of generic, so the
// halo of a track lies under the other tracks, also under one that is drawn before it.
#let haloed(layer-name) = (
  default-styles: (stroke: blue + 6pt),
  draw: (track, ..styles) => {
    railtoolkit-trackschematics.generic.layer(
      layer-name,
      cetz.draw.line(..track.points, stroke: yellow + 20pt),
    )
    cetz.draw.line(..track.points, ..styles)
  },
)

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  track((1.5, -1), (north: 2), stroke: red + 6pt)
  track((0, 0), (east: 3), symbol: haloed("background"))
})

#pagebreak()

// An element that gives one drawable, not an array of them, is on the layer too: this track
// lies under the one that is drawn after it
#let bare = (
  default-styles: (:),
  draw: (track, ..styles) => (
    ctx => (
      ctx: ctx,
      drawables: cetz.drawable.line-strip(((0, 0, 0), (3, 0, 0)), stroke: blue + 6pt),
    ),
  ),
)

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  track((0, 0), (east: 3), symbol: bare)
  track((1.5, -1), (north: 2), stroke: red + 6pt)
})

#pagebreak()

// A set with a layer of its own between tracks and background: what the track schematic draws
// there lies over the background and under all tracks, also under a track of generic, which has
// no such layer
#let halo-set = symbol-set(
  foreground: none,
  fittings: none,
  tracks: (track: track-symbol),
  halo: none,
  background: none,
)

#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  track((1.5, -1), (north: 2), stroke: red + 6pt)
  (halo-set.track)((0, 0), (east: 3), stroke: blue + 6pt)
  (halo-set.layer)("halo", {
    line((0, 0), (3, 0), stroke: yellow + 20pt)
    circle((1.5, 0), radius: .5, fill: green, stroke: none)
  })
  layer("background", rect((.5, -1.3), (3.5, 1.3), fill: luma(200), stroke: none))
})

#pagebreak()

// A set with a layer of its own over fittings: the marks on it lie over the end and the turnout
// of generic and over the tracks, although these are drawn after them
#let signal-set = symbol-set(
  foreground: none,
  signals: none,
  fittings: none,
  tracks: none,
  background: none,
)

#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  (signal-set.layer)("signals", {
    circle((0, 0), radius: .1, fill: red, stroke: none)
    circle((3.15, 0), radius: .1, fill: green, stroke: none)
    circle((0, -.22), radius: .1, fill: blue, stroke: none)
  })
  track((0, 0), (east: 3), stroke: 1pt, end: track-end.with(symbol: disc))
  track((-1, 0), (0, 0))
  track((0, 0), (north-east: 1))
  turnout((0, 0), symbol: turnout-disc)
})

#pagebreak()

// layer moves the elements in it with all that they draw. The track in it covers the tracks
// drawn before and after it, with its halo and its end, and lies under an end that is drawn
// after it. A track outside of it is not moved.
#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  track((.5, -1), (north: 2), stroke: red + 6pt)
  layer("fittings", {
    track((0, 0), (east: 3), symbol: haloed("background"), end: track-end.with(symbol: disc))
  })
  track((1.5, -1), (north: 2), stroke: red + 6pt)
  track((3, -1), (north: 2), stroke: red + 6pt)
  track((2.3, 0), (south: 1), stroke: red + 6pt, start: track-end.with(symbol: disc))
})

#pagebreak()

// A turnout is moved where it is placed, and not by a track that completes it: the first
// one lies over all tracks, although its last track is on the background, and the second one
// under them, although its last track is not moved
#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  turnout((1, 0), symbol: turnout-disc, fill: green)
  track((0, 0), (east: 2), stroke: blue + 6pt)
  layer("background", track((1, 0), (north-east: 1), stroke: red + 6pt))

  layer("background", turnout((4, 0), symbol: turnout-disc, fill: green))
  track((3, 0), (east: 2), stroke: blue + 6pt)
  track((4, 0), (north-east: 1), stroke: red + 6pt)
})

#pagebreak()

// In a layer inside of another one, the inner one counts, and the outer one again after it,
// for drawings and for elements. A layer that holds nothing changes nothing, and a drawing
// on a layer has its name and is the previous coordinate as without it.
#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  layer("background", {
    layer("tracks", {
      rect((0, 0), (1, 1), fill: yellow, stroke: none)
      track((-.5, .5), (east: 2), kind: "secondary", stroke: red + 6pt)
    })
    rect((.5, -.5), (1.5, .7), fill: green, stroke: none, name: "green")
    track((-.5, .2), (east: 2), stroke: blue + 6pt)
  })
  layer("background", none)
  circle((), radius: .1, fill: black)
  circle("green.south-east", radius: .1, fill: black)

  get-ctx(ctx => assert.eq(ctx.trackschematics.layer, none))
})

#pagebreak()

// An element lies on the layer that its set lists it on. This set has its tracks on a layer of
// its own under tracks, its ends on tracks, and its turnouts on the background. So its tracks
// lie under those of generic and over its turnouts.
#let deep-set = symbol-set(
  foreground: none,
  fittings: none,
  tracks: (track-end: turnout-disc),
  rails: (track: track-symbol),
  background: (turnout: turnout-disc),
)

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *
  let rail = deep-set.track

  track((.5, -1), (north: 2), stroke: red + 6pt)
  rail((0, 0), (east: 3), stroke: blue + 6pt, name: "tr-1")
  (deep-set.track-end)("tr-1.end", fill: yellow)
  rail((1, 0), (north-east: 1), stroke: blue + 6pt)
  (deep-set.turnout)((1, 0), fill: yellow)
  track((3, -1), (north: 2), stroke: red + 6pt)
})

#pagebreak()

// The elements in elements.typ belong to no set. They lie on the base layers as those of
// generic do: the turnout and the end over the red tracks of generic, which are drawn later, and the
// track under them and over the background.
#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: layer, track

  (elements-without-set.turnout)((1, 0), symbol: turnout-disc, fill: green)
  (elements-without-set.track)((0, 0), (east: 3), symbol: track-symbol, stroke: blue + 6pt, name: "tr-1")
  (elements-without-set.track-end)("tr-1.end", symbol: turnout-disc, fill: green)
  (elements-without-set.track)((1, 0), (north-east: 1), symbol: track-symbol, stroke: blue + 6pt)
  track((1.1, -1), (north: 2), stroke: red + 6pt)
  track((2, -1), (north: 2), stroke: red + 6pt)
  track((3, -1), (north: 2), stroke: red + 6pt)
  layer("background", rect((.5, -.5), (3.5, .5), fill: yellow, stroke: none))
})

#pagebreak()

// A set can give a layer sublayers with styles. This one draws the turnout as a circle in the
// styles of the canvas.
#let spot = (default-styles: (:), draw: turnout => cetz.draw.circle((0, 0), radius: .3))
#let styled = symbol-set(
  foreground: none,
  own: (upper: (stroke: blue + 6pt, fill: aqua), lower: (stroke: green + 6pt), plain: (:)),
  fittings: (turnout: spot),
  tracks: (track: track-symbol),
  background: none,
)

// The sublayers lie in their order, over the tracks. What is drawn on one takes its styles, a
// track as well as an area without a stroke, but an argument takes precedence. The styles end
// with the sublayer, also those that are set on it.
#cetz.canvas({
  import cetz.draw: *
  let (track, layer) = styled

  layer("own.upper", {
    line((1, -1.5), (1, 1))
    rect((1.5, -1.5), (2, 1), stroke: none)
    rect((2.3, -1.5), (2.8, 1), stroke: none, fill: yellow)
  })
  layer("own.lower", {
    track((0, 0), (east: 3), stroke: 6pt)
    set-style(stroke: red)
    line((0, .5), (3, .5))
  })
  layer("own.plain", line((0, -.5), (3, -.5), stroke: 6pt))
  layer("own", line((.5, -1.5), (.5, 1), stroke: gray + 6pt))
  track((0, -1), (east: 3), stroke: 6pt)
  line((0, 1.5), (3, 1.5))
})

#pagebreak()

// A turnout has the styles of the place where it is, not of the track that completes it. From
// the left: a turnout on a sublayer that a track outside completes, one outside that a track
// on a sublayer inside of another one completes, in the styles of the canvas at that time, and
// one on a sublayer that a track on another sublayer completes.
#cetz.canvas({
  let (track, turnout, layer) = styled

  turnout((4, 0))
  layer("own.upper", turnout((1, 0)))
  track((0, 0), (east: 2))
  track((1, 0), (north-east: 1))

  cetz.draw.set-style(stroke: gray)
  track((3, 0), (east: 2))
  layer("own.lower", layer("own.upper", track((4, 0), (north-east: 1))))

  layer("own.lower", turnout((7, 0)))
  track((6, 0), (east: 2))
  layer("own.upper", track((7, 0), (north-east: 1)))
})
