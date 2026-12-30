#import "/src/utils/cetz.typ": cetz
#import "/src/utils/track.typ": track-end-at

#let here = cetz.matrix.ident(4)
// A frame moved by (10, 0)
#let moved = cetz.matrix.transform-translate(10, 0, 0)

// The tracks as the package keeps them, by id, in the order in which they are drawn
#let kept(points, transform: here, ..kind) = (
  transform: transform,
  pts: points.map(point => (..point, 0).map(float)),
  ..kind.named(),
)
#let at(tracks, ..point) = track-end-at(tracks, (..point.pos(), 0).map(float), here)

#let tracks = (
  tr-1: kept(((0, 0), (2, 0), (3, 1))),
  "unnamed.1": kept(((3, 1), (3, 4)), kind: "secondary"),
)

// The end points away from the track, and the points of the track are in the frame of the end:
// it is the origin, and the track comes from the left
#let start = at(tracks, 0, 0)
#assert.eq((start.anchor, start.angle), ("start", 180deg))
#assert.eq(start.track, (name: "tr-1", points: ((0.0, 0.0, 0.0), (-2.0, 0.0, 0.0), (-3.0, -1.0, 0.0)), kind: "main"))

// A track without a name has none, and keeps its kind
#let end = at(tracks, 3, 4)
#assert.eq((end.anchor, end.angle), ("end", 90deg))
#assert.eq(end.track, (name: none, points: ((-3.0, 0.0, 0.0), (0.0, 0.0, 0.0)), kind: "secondary"))

// Where two tracks end, the one drawn last counts, whichever it is
#assert.eq((at(tracks, 3, 1).anchor, at(tracks, 3, 1).track.name), ("start", none))
#let turned = tracks.pairs().rev().to-dict()
#assert.eq((at(turned, 3, 1).anchor, at(turned, 3, 1).track.name), ("end", "tr-1"))
#assert.eq(calc.round(at(turned, 3, 1).angle.deg(), digits: 6), 45.0)

// A bend is no end, and neither is a point beside the track
#assert.eq(at(tracks, 2, 0), none)
#assert.eq(at(tracks, 1, 0), none)
#assert.eq(at((:), 0, 0), none)

// A closed track starts and ends at the same point: this is its start
#let closed = (ring: kept(((0, 0), (1, 0), (1, 1), (0, 0))))
#assert.eq(at(closed, 0, 0).anchor, "start")

// A track in another frame is found where it is now
#let elsewhere = (tr-2: kept(((0, 0), (0, 2)), transform: moved))
#assert.eq(at(elsewhere, 0, 0), none)
#assert.eq((at(elsewhere, 10, 2).anchor, at(elsewhere, 10, 2).angle), ("end", 90deg))
#assert.eq(at(elsewhere, 10, 2).track.points, ((-2.0, 0.0, 0.0), (0.0, 0.0, 0.0)))
