#import "/src/utils/init.typ": cetz
#import "/src/symbols/extended/track.typ": track as track-symbol
#import "/src/utils/track.typ": track-styles

// How far the connection of an alternative leg keeps away from the line that it runs
// beside, and how far it runs beside it
#let connection-offset = 0.15
#let connection-length = 0.5

// The line that the connection of the alternative leg of the short gap `gap` runs beside,
// as (along:, offset:, turn:): its direction from the center, how far the connection keeps
// away from it, and the direction in which the connection turns before it joins the leg,
// or none.
//
// - It is the line of the preferred leg, if that runs straight through the center.
// - If the alternative leg runs straight through the center instead, it is the line of
//   the alternative leg. The connection runs beside it on the side away from the preferred
//   leg, and then turns parallel to the preferred leg and joins the alternative leg.
// - In a symmetric turnout neither leg of the short gap runs straight through the center,
//   and the line runs halfway between them, on from the third leg.
// - If the preferred leg is itself the alternative leg of another short gap, as in a
//   three-way turnout with a diverging leg preferred, it runs straight through the center,
//   and the connection of the other short gap runs beside its line. This connection runs
//   beside that line too, one offset further away.
#let branch-line(gap) = {
  let (preferred, alternative) = (gap.preferred, gap.alternative)

  if preferred.role == "alternative" {
    (along: preferred.angle, offset: 2 * connection-offset, turn: none)
  } else if preferred.through {
    (along: preferred.angle, offset: connection-offset, turn: none)
  } else if alternative.through {
    (along: alternative.angle, offset: connection-offset, turn: preferred.angle)
  } else {
    let along = calc.atan2(
      calc.cos(preferred.angle) + calc.cos(alternative.angle),
      calc.sin(preferred.angle) + calc.sin(alternative.angle),
    )
    (along: along, offset: connection-offset, turn: none)
  }
}

// The connection of the alternative leg in the direction `alternative` to the line `line`
// of branch-line, in the frame of the turnout. If the legs are on the 45° grid, so is
// every piece of the connection.
//
// - distance: how far from the center the connection joins the leg. The part of the leg
//   between the center and this point is not drawn.
// - points: the points (x, y) of the connection, from its start beside the line to where
//   it joins the leg.
#let connection(alternative, line) = {
  let direction(angle) = (calc.cos(angle), calc.sin(angle))

  // The connection joins the leg where the leg is `offset` away from the line that the
  // connection last runs beside. The distance of a point on the leg from a line through
  // the center is its distance from the center times the sine of the angle between them.
  let last = if line.turn == none { line.along } else { line.turn }
  let distance = line.offset / calc.abs(calc.sin(alternative - last))
  let points = (cetz.vector.scale(direction(alternative), distance),)

  if line.turn != none {
    // Before, it runs parallel to the preferred leg, as far as the point is from the
    // center: there it is as far from the line of the alternative leg as the point is from
    // the line of the preferred leg
    points.insert(0, cetz.vector.sub(points.first(), cetz.vector.scale(direction(line.turn), distance)))
  }

  // Before, it runs beside the line
  points.insert(0, cetz.vector.sub(points.first(), cetz.vector.scale(direction(line.along), connection-length)))

  (distance: distance, points: points)
}

// The part of the convex polygon with the corners `polygon` on the side of the line
// normal · p = distance to which `normal` points
#let clip(polygon, normal, distance) = {
  let side(point) = cetz.vector.dot(normal, point) - distance
  let result = ()

  for (i, point) in polygon.enumerate() {
    let next = polygon.at(calc.rem(i + 1, polygon.len()))

    if side(point) >= 0 {
      result.push(point)
    }
    // The edge to the next corner crosses the line
    if (side(point) >= 0) != (side(next) >= 0) {
      result.push(cetz.vector.lerp(point, next, side(point) / (side(point) - side(next))))
    }
  }

  result
}

/// The open @turnout: the @preferred-leg:pl run on, and each @alternative-leg starts with a small gap. @track-schematic:pl:cap in several countries draw @turnout:pl this way, for example in Great Britain, Italy and the Czech Republic.
/// An @alternative-leg starts beside a line that runs on through the center, first parallel to it and then in its own direction.
/// The parameter `preferred` of `turnout()` chooses which @leg:pl run on.
///
/// ```examplec
/// >>> cetz.canvas({
/// >>> import railtoolkit-trackschematics.extended: *
/// track((0, 0), (east: 3), name: "tr-1")
/// turnout("tr-1.1")
/// track((), (north-east: 1), (east: 1))
///
/// track((4, 0), (east: 3), name: "tr-2")
/// turnout("tr-2.1", preferred: "tr-3")
/// track((), (north-east: 1), (east: 1), name: "tr-3")
/// >>> })
/// ```
///
/// The @symbol hides the part of each @alternative-leg near the center by covering it with the background, so on a colored background it needs that color.
///
/// Styles:
/// - `stroke`: how to stroke the lines of the @symbol. The default `auto` draws each line like the @track of the @alternative-leg that it joins, and `none` draws no lines.
/// - `background`: the color that covers the part of the @alternative-leg:pl. The default `auto` takes `background` set with `set-style()`, else the `background` of `cetz.canvas()`, else white.
#let turnout = (
  default-styles: (stroke: auto, background: auto),
  // Draws the symbol with the center as the origin, given the data of the turnout and the
  // styles (see "Draw function" in the implementation manual)
  draw: (turnout, stroke: auto, background: auto) => cetz.draw.get-ctx(ctx => {
    // How a leg of a track of each kind looks, and of any other kind (none): the stroke of
    // its line and the stroke of the second line over it, half the width of the leg, and
    // half the width of the cover over it if it is an alternative leg. With the stroke auto
    // the lines are stroked like the track; with another stroke the line has that stroke,
    // and there is no second line. Without a line the leg is as wide as its track. They are
    // computed once, and not in a closure: a closure that uses cetz is slow to call.
    let tracks = track-styles(ctx.style, track-symbol)
    let (looks, other) = ((:), none)
    for (kind, track) in tracks.kinds.pairs() + ((none, tracks.other),) {
      let (stroke, inner) = if stroke == auto { (track.stroke, track.inner) } else { (stroke, none) }
      let width = cetz.util.resolve-stroke(if stroke == none { track.stroke } else { stroke }).thickness
      let half = cetz.util.resolve-number(ctx, width / 2)
      let cover = cetz.util.resolve-number(ctx, width / 2 + 1pt)
      let look = (stroke: stroke, inner: inner, half: half, cover: cover)
      if kind == none { other = look } else { looks.insert(kind, look) }
    }
    let look(leg) = looks.at(leg.track.kind, default: other)

    let background = if background not in (auto, none) {
      background
    } else if ctx.background not in (auto, none) {
      ctx.background
    } else {
      white
    }

    let connections = turnout.short-gaps.map(gap => {
      (gap: gap, ..connection(gap.alternative.angle, branch-line(gap)))
    })
    let shown = turnout.legs.filter(leg => leg.role != "alternative")

    // The part of an alternative leg between the center and its connection is covered with
    // a rectangle a little wider than the leg. Where the rectangle would reach a leg that
    // is shown, it is cut back to half the width of that leg from its line, so that the leg
    // stays whole and is not drawn again: drawn again, its edges would look bolder.
    for connection in connections {
      let alternative = connection.gap.alternative
      let along = (calc.cos(alternative.angle), calc.sin(alternative.angle))
      let across = cetz.vector.scale((-along.at(1), along.at(0)), look(alternative).cover)
      let end = cetz.vector.scale(along, connection.distance)
      let polygon = (across, cetz.vector.add(end, across), cetz.vector.sub(end, across), cetz.vector.neg(across))

      for leg in shown {
        // The sine of the angle from the leg to the alternative leg; 0 if they lie on one
        // line, and then the leg needs no cut
        let sine = calc.sin(alternative.angle - leg.angle)

        if calc.abs(sine) > 1e-6 {
          // The normal of the leg that points to the alternative leg
          let normal = (-calc.sin(leg.angle), calc.cos(leg.angle))
          polygon = clip(polygon, if sine > 0 { normal } else { cetz.vector.neg(normal) }, look(leg).half)
        }
      }

      // Nothing is left of it if the legs are wider than the gap between them
      if polygon.len() > 2 {
        cetz.draw.line(..polygon, close: true, fill: background, stroke: none)
      }
    }

    for connection in connections {
      let alternative = connection.gap.alternative
      // Runs on along the alternative leg, so that the corner has no gap
      let on = (alternative.angle, connection.distance + look(alternative).half)

      cetz.draw.line(..connection.points, on, stroke: look(alternative).stroke, fill: none)
      if look(alternative).inner != none {
        cetz.draw.line(..connection.points, on, stroke: look(alternative).inner, fill: none)
      }
    }
  }),
)
