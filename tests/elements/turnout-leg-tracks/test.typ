#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/src/types.typ": turnout-type
#import "/tests/util.typ": cetz

// Every leg has its track: its name, or none if it has none, its kind, and its points in
// the frame of the turnout, with the center as the origin. A track that runs through or
// bends at the turnout gives two legs with the same track. A turnout gets its legs in a
// different way before and after its tracks, and in a group the names stay as they were
// given, so all of these are tested.

// Each leg is (angle in degrees, the index of its track). The turnout is at (2, 0).
#let cases = (
  (
    message: "a track through, a named branch",
    tracks: (
      (name: "main", points: ((0, 0), (4, 0))),
      (name: "branch", points: ((2, 0), (3, 1), (4, 1)), kind: "secondary"),
    ),
    legs: ((0, 0), (45, 1), (180, 0)),
  ),
  (
    message: "a track through, an unnamed branch",
    tracks: (
      (name: "main", points: ((0, 0), (4, 0)), kind: "secondary"),
      (name: none, points: ((2, 0), (3, 1), (4, 1))),
    ),
    legs: ((0, 0), (45, 1), (180, 0)),
  ),
  (
    message: "no names",
    tracks: (
      (name: none, points: ((0, 0), (4, 0))),
      (name: none, points: ((2, 0), (3, 1), (4, 1)), kind: "secondary"),
    ),
    legs: ((0, 0), (45, 1), (180, 0)),
  ),
  (
    message: "a track that bends at the turnout",
    tracks: (
      (name: "bend", points: ((0, 0), (2, 0), (3, 1))),
      (name: "east", points: ((2, 0), (4, 0))),
    ),
    legs: ((0, 1), (45, 0), (180, 0)),
  ),
  (
    message: "a track for each leg",
    tracks: (
      (name: "a", points: ((2, 0), (4, 0)), kind: "secondary"),
      (name: "b", points: ((2, 0), (3, 1))),
      (name: "c", points: ((0, 0), (2, 0)), kind: "secondary"),
    ),
    legs: ((0, 0), (45, 1), (180, 2)),
  ),
  (
    message: "two tracks that cross",
    tracks: (
      (name: "main", points: ((0, 0), (4, 0))),
      (name: "cross", points: ((1, -1), (3, 1))),
    ),
    legs: ((0, 0), (45, 1), (180, 0), (225, 1)),
  ),
)

// The track of a leg as the draw function should get it, with `local` taking a point of
// the canvas to the frame of the turnout
#let expected-track(track, local) = (
  name: track.name,
  points: track.points.map(local),
  kind: track.at("kind", default: "main"),
)

// A draw function that compares every call with all legs to the legs `legs` as (angle in
// degrees, track), and marks the canvas for every such call
#let checking(legs, message) = (
  name: "turnout",
  default-styles: (fill: auto, stroke: none),
  draw: (turnout, ..styles) => {
    import cetz.draw: *

    let given = turnout.legs.map(leg => (calc.round(leg.angle.deg(), digits: 3), leg.track))

    if given.len() == legs.len() {
      assert.eq(given, legs, message: message)
      // One mark for every call with all legs, named by its number
      get-ctx(ctx => {
        let marks = ctx.nodes.keys().filter(name => name.starts-with("all-legs-")).len()
        circle((0, 0), radius: .05, name: "all-legs-" + str(marks))
      })
    } else {
      assert(given.all(leg => leg in legs), message: message)
    }
  },
)

// Exactly one call with all legs, counted by the marks that the draw function leaves
#let called-once(message) = cetz.draw.get-ctx(ctx => {
  let marks = ctx.nodes.keys().filter(name => name.starts-with("all-legs-"))
  assert.eq(marks.len(), 1, message: "called " + str(marks.len()) + " times with all legs: " + message)
})

#for case in cases {
  let local(point) = (point.at(0) - 2, point.at(1), 0)
  let legs = case.legs.map(((angle, index)) => (angle, expected-track(case.tracks.at(index), local)))

  for order in ("turnout first", "turnout last") {
    for grouped in (false, true) {
      let message = case.message + ", " + order + ", in a group: " + repr(grouped)
      let type-def = checking(legs, message)

      let drawing = {
        import railtoolkit-trackschematics.generic: *

        if order == "turnout first" { turnout-type(type-def, (2, 0)) }
        for t in case.tracks { track(..t.points, name: t.name, kind: t.at("kind", default: "main")) }
        if order == "turnout last" { turnout-type(type-def, (2, 0)) }

        called-once(message)
      }

      cetz.canvas({
        import cetz.draw: *

        if grouped { group(drawing) } else { drawing }
      })
    }
  }
}

// The tracks outside of a group, and the turnout in the group, which is moved by (1, 1)
// and turned by 90°: the angles and points are those of the frame of the turnout. A
// turnout in a group finds the tracks drawn before it outside of the group, so it comes
// last.
#for case in cases {
  // The center (2, 0) of the canvas is (-1, -1) in the group
  let local(point) = (point.at(1), 2 - point.at(0), 0)
  let legs = case
    .legs
    .map(((angle, index)) => (calc.rem-euclid(angle - 90, 360), expected-track(case.tracks.at(index), local)))
    .sorted(key: leg => leg.first())
  let message = case.message + ", in a turned group"

  cetz.canvas({
    import cetz.draw: *
    import railtoolkit-trackschematics.generic: *

    for t in case.tracks { track(..t.points, name: t.name, kind: t.at("kind", default: "main")) }
    group({
      translate((1, 1))
      rotate(90deg)
      turnout-type(checking(legs, message), (-1, -1))
      called-once(message)
    })
  })
}
