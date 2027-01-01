#import "/tests/util.typ": cetz
#import "/src/types.typ": track-type

// The package keeps the model of a track: its name with the positions and anchors, and the
// elements at its ends. The draw function only draws how the track looks, given the track
// as (name:, points:, kind:) and the styles.

// Appends `entry` to the list `key` in ctx, so a check after the track sees what happened
#let note(key, entry) = cetz.draw.set-ctx(ctx => {
  ctx.insert(key, ctx.at(key, default: ()) + (entry,))
  ctx
})

// A type-def whose draw function notes the track it is given and then draws `look`
#let type-def(look: track => none) = (
  name: "track",
  default-styles: (stroke: 1pt),
  draw: (track, ..styles) => {
    note("tracks", track)
    note("calls", "draw")
    look(track)
  },
)

// The point at the anchor `anchor`, in the frame of the ctx
#let at(ctx, anchor) = cetz.coordinate.resolve(ctx, anchor).at(1)

// The draw function gets the name, the points in the frame of the track and the kind, once
#cetz.canvas({
  import cetz.draw: *

  track-type(type-def(), ((0, 0), (2, 0), (3, 1)), name: "tr-1", kind: "secondary")
  get-ctx(ctx => assert.eq(ctx.tracks, ((name: "tr-1", points: ((0, 0, 0), (2, 0, 0), (3, 1, 0)), kind: "secondary"),)))
})

// A track without a name, and points given relative to the one before, in a group that is
// moved: the points are those of the frame of the track
#cetz.canvas({
  import cetz.draw: *

  group({
    translate((5, 5))
    track-type(type-def(), ((1, 1), (rel: (0, 2))), kind: "main")
    get-ctx(ctx => assert.eq(ctx.tracks, ((name: none, points: ((1, 1, 0), (1, 3, 0)), kind: "main"),)))
  })
})

// The anchors of the track are those of a line along its points, also when the draw
// function draws something else: here a circle at the start
#cetz.canvas({
  import cetz.draw: *

  let points = ((0, 0), (2, 0), (3, 1))
  line(..points, name: "line")
  track-type(type-def(look: track => circle(track.points.first(), radius: .2)), points, name: "tr-1", kind: "main")

  get-ctx(ctx => {
    let names = (ctx.nodes.at("line").anchors)(())
    assert.eq((ctx.nodes.at("tr-1").anchors)(()), names)
    for name in names {
      assert.eq(at(ctx, "tr-1." + name), at(ctx, "line." + name), message: name)
    }

    // Positions on the track, in the short and in the long form
    assert.eq(at(ctx, "tr-1.1"), (1, 0, 0))
    assert.eq(at(ctx, "tr-1.3"), (3, 1, 0))
    assert.eq(at(ctx, (name: "tr-1", anchor: 1.5)), (1.5, 0, 0))
  })
})

// In a group the anchors and positions are those of the group's track
#cetz.canvas({
  import cetz.draw: *

  group(name: "g", {
    translate((0, 2))
    track-type(type-def(), ((0, 0), (2, 0), (3, 1)), name: "tr-1", kind: "main")
  })

  get-ctx(ctx => {
    assert.eq(at(ctx, "g.tr-1.start"), (0, 2, 0))
    assert.eq(at(ctx, "g.tr-1.end"), (3, 3, 0))
    assert.eq(at(ctx, "g.tr-1.2"), (2, 2, 0))
  })
})

// The elements at the ends are drawn after the track, the one at the start at its first
// point and the one at the end at its last point
#cetz.canvas({
  import cetz.draw: *

  track-type(
    type-def(),
    ((0, 0), (2, 0), (3, 1)),
    kind: "main",
    start: point => note("calls", ("start", point)),
    end: point => note("calls", ("end", point)),
  )
  get-ctx(ctx => assert.eq(ctx.calls, ("draw", ("start", (0, 0, 0)), ("end", (3, 1, 0)))))
})

// Without elements at the ends only the track is drawn, and an element at one end does not
// make one at the other
#cetz.canvas({
  import cetz.draw: *

  track-type(type-def(), ((0, 0), (2, 0)), kind: "main")
  get-ctx(ctx => assert.eq(ctx.calls, ("draw",)))
})

#cetz.canvas({
  import cetz.draw: *

  track-type(type-def(), ((0, 0), (2, 0)), kind: "main", end: point => note("calls", ("end", point)))
  get-ctx(ctx => assert.eq(ctx.calls, ("draw", ("end", (2, 0, 0)))))
})
