// What this file is for
//
// canvas.typ prepares the canvas of CeTZ for the package: it adds what the package keeps in the
// context, and teaches CeTZ the directions as coordinates. It also resolves coordinates to
// points. types.typ puts the elements onto the canvas, and layers.typ says on which layer.

#import "/src/utils/cetz.typ": cetz
#import "/src/utils/directions.typ": directions, nearest-crossing
#import "/src/utils/error.typ": no-intersection-message
#import "/src/utils/points.typ": drawables-to-points, round-point

// Like `cetz.coordinate.resolve`, but the points are rounded to `point-digits`.
#let resolve-rounded(ctx, ..coordinates) = {
  let (ctx, ..points) = cetz.coordinate.resolve(ctx, ..coordinates)

  (ctx, ..points.map(round-point))
}

// Prepares the canvas, once: every element calls it first
#let init() = {
  cetz.draw.get-ctx(ctx => {
    if "trackschematics" in ctx {
      return
    }

    cetz.draw.set-ctx(ctx => {
      ctx.insert("trackschematics", (
        turnouts: (),
        tracks: (:),
        // The number of the layer that layer moves elements to, or none (see layer-in-set in
        // layers.typ)
        layer: none,
        // While something is drawn on a sublayer with styles, the styles outside of it, for a
        // turnout there that a track on the sublayer completes, else none
        style: none,
      ))

      ctx
    })

    // Positions on a track, like "track.2", are not resolved here but by the anchors of
    // the track, see track-anchors
    cetz.draw.register-coordinate-resolver((ctx, c) => {
      // A direction, such as (east: 2), or a direction up to a track, such as
      // (east: "tr-1") (see "Coordinates" in the manual)
      if type(c) == dictionary and c.len() == 1 {
        let ((key, value),) = c.pairs()

        if key in directions {
          let step = directions.at(key)

          if type(value) in (int, float) {
            c = (rel: step.map(part => part * value))
          }

          if type(value) == str {
            let points = drawables-to-points(ctx.nodes.at(value).drawables, ctx.transform)
            c = nearest-crossing(points, ctx.prev.pt, step)
            assert(c != none, message: no-intersection-message(value, key))
          }
        }
      }

      c
    })
  })
}
