#import "/src/utils/init.typ": cetz
#import "/src/utils/track.typ": track-styles
#import "track.typ": track as track-symbol

// The point on the edge of the square with the half-width `size` around the center,
// in the direction of the angle `a`, as a polar coordinate (angle, length). On a
// diagonal the length is `size` times sqrt(2). It changes smoothly with the angle, so
// noise in the angle needs no rounding.
#let point-on-leg(a, size) = (a, size / calc.max(calc.abs(calc.cos(a)), calc.abs(calc.sin(a))))

// The point on the line through `p` in the direction `d` whose dot product with `n` is `c`
#let meet(p, d, n, c) = {
  let (add, dot, scale) = (cetz.vector.add, cetz.vector.dot, cetz.vector.scale)
  add(p, scale(d, (c - dot(p, n)) / dot(d, n)))
}

/// The triangle: a filled triangle in each of the narrowest angles between neighboring @leg:pl of the @turnout.
/// It shows all @leg:pl alike, so `preferred` does not change it, except with the stroke `auto`.
///
/// ```examplec
/// >>> cetz.canvas({
/// >>> import railtoolkit-trackschematics.generic: *
/// track((0, 0), (east: 3), name: "tr-1")
/// turnout("tr-1.1")
/// track((), (north-east: 1), (east: 1))
///
/// track((4, 0), (east: 3), name: "tr-2")
/// track(
///   (5, 0), (north-east: 1), (east: 1),
///   kind: "secondary",
/// )
/// turnout((5, 0), fill: white, stroke: auto)
/// >>> })
/// ```
///
/// Styles:
/// - `fill`: how to fill the triangle. The default `auto` takes the fill set for the canvas with `set-style()`, and without one the color of the stroke of the canvas.
/// - `stroke`: how to stroke the triangle, `none` by default. With `auto`, it leaves the lines of the @track:pl uncovered as its sides along the @leg:pl, and draws its side across the @short-gap like the @track of the @alternative-leg, under a @main-track if that is another kind. See #link("https://typst.app/docs/reference/visualize/line/#parameters-stroke")[Typst's line documentation] for the values of a stroke.
#let turnout = (
  default-styles: (fill: auto, stroke: none),
  // Draws the symbol with the center as the origin, given the data of the turnout and the
  // styles (see "Draw function" in the implementation manual)
  draw: (turnout, ..styles) => {
    let size = 0.4
    let styles = styles.named()

    if styles.stroke != auto {
      for gap in turnout.short-gaps {
        let (leg1, leg2) = gap.legs
        cetz.draw.line((0, 0), point-on-leg(leg1.angle, size), point-on-leg(leg2.angle, size), ..styles)
      }
    } else {
      cetz.draw.get-ctx(ctx => {
        // How the line of a track of each kind looks, and of any other kind (none): half its
        // width and its color. They are computed once, and not in a closure: a closure that
        // uses cetz is slow to call.
        let tracks = track-styles(ctx.style, track-symbol)
        let (looks, other) = ((:), none)
        for (kind, track) in tracks.kinds.pairs() + ((none, tracks.other),) {
          let stroke = cetz.util.resolve-stroke(track.stroke)
          let look = (half: cetz.util.resolve-number(ctx, stroke.thickness / 2), paint: stroke.paint)
          if kind == none { other = look } else { looks.insert(kind, look) }
        }
        let look(leg) = looks.at(leg.track.kind, default: other)

        for gap in turnout.short-gaps {
          let (leg1, leg2) = gap.legs
          let (half1, half2) = (look(leg1).half, look(leg2).half)
          // The direction of each leg, and the normal of its line towards the other leg
          let dir1 = (calc.cos(leg1.angle), calc.sin(leg1.angle))
          let dir2 = (calc.cos(leg2.angle), calc.sin(leg2.angle))
          let normal1 = (-dir1.at(1), dir1.at(0))
          let normal2 = (dir2.at(1), -dir2.at(0))
          // The side across the short gap: its corners on the legs, its direction, and its
          // normal away from the center, as long as half the width of the track of the
          // alternative leg
          let corner1 = cetz.vector.scale(dir1, point-on-leg(leg1.angle, size).last())
          let corner2 = cetz.vector.scale(dir2, point-on-leg(leg2.angle, size).last())
          let across = cetz.vector.sub(corner2, corner1)
          let half = look(gap.alternative).half
          let normal = cetz.vector.scale(cetz.vector.norm((across.at(1), -across.at(0))), half)

          // The fill reaches from the inner edges of the lines of the legs to the middle of
          // the side across, which covers its edge there
          cetz.draw.line(
            meet(cetz.vector.scale(normal2, half2), dir2, normal1, half1),
            meet(corner1, across, normal1, half1),
            meet(corner1, across, normal2, half2),
            close: true,
            fill: styles.fill,
            stroke: none,
          )

          // The side across is a part of the track of the alternative leg, so it lies under the
          // line of a main track if its own track is another one: it reaches to the outer
          // edge of the line of a leg, or else stops at its inner edge
          let edge(leg, half) = if leg.track.kind == "main" and gap.alternative.track.kind != "main" {
            half
          } else {
            -half
          }
          let (edge1, edge2) = (edge(leg1, half1), edge(leg2, half2))
          let (outside, inside) = (cetz.vector.add(corner1, normal), cetz.vector.sub(corner1, normal))
          cetz.draw.line(
            meet(outside, across, normal1, edge1),
            meet(outside, across, normal2, edge2),
            meet(inside, across, normal2, edge2),
            meet(inside, across, normal1, edge1),
            close: true,
            fill: look(gap.alternative).paint,
            stroke: none,
          )
        }
      })
    }
  },
)
