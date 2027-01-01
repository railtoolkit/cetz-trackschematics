#import "/src/utils/cetz.typ": cetz

// Points are rounded to this many digits after the decimal point, so that points that
// are the same compare equal with ==: floating point arithmetic can leave a difference
// in the last bits, for example after a point is turned from one frame into another.
#let point-digits = 6

#let round-point(point) = point.map(value => calc.round(value, digits: point-digits))

// The points of a drawn element, in the frame that is active now. It takes the drawables
// and the transform, not the context and not cetz: passing the module to a function
// costs about 0.6 ms for every call.
#let drawables-to-points(drawables, transform) = {
  let points = drawables.fold((), (pts, d) => pts + cetz.path-util.bounds(d.segments))

  cetz.util.revert-transform(transform, ..points)
}
