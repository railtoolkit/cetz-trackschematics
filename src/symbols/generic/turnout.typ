#import "/src/utils/init.typ": cetz

// The point on the edge of the square with the half-width `size` around the center,
// in the direction of the angle `a`, as a polar coordinate (angle, length). On a
// diagonal the length is `size` times sqrt(2). It changes smoothly with the angle, so
// noise in the angle needs no rounding.
#let point-on-leg(a, size) = (a, size / calc.max(calc.abs(calc.cos(a)), calc.abs(calc.sin(a))))

/// The triangle: a filled triangle in each of the narrowest angles between neighbouring legs of the turnout.
/// It shows all legs alike, so `preferred` does not change it.
///
/// ```examplec
/// >>> cetz.canvas({
/// >>> import railtoolkit-trackschematics.generic: *
/// track((0, 0), (east: 3), name: "tr-1")
/// turnout("tr-1.1")
/// track((), (north-east: 1), (east: 1))
///
/// track((4, 0), (east: 3), name: "tr-2")
/// track((5, 0), (north-east: 1), (east: 1))
/// turnout("tr-2.1", fill: white, stroke: 1pt)
/// >>> })
/// ```
///
/// Styles:
/// - `fill`: how to fill the triangle. The default `auto` takes the fill set for the canvas with `set-style`, and without one the color of the stroke of the canvas.
/// - `stroke`: how to stroke the triangle, `none` by default. See #link("https://typst.app/docs/reference/visualize/line/#parameters-stroke")[Typst's line documentation] for the values of a stroke.
#let turnout = (
  // The styles that the symbol reads, with their defaults
  default-styles: (fill: auto, stroke: none),
  // Draws the symbol with the center as the origin, given the data of the turnout and the
  // styles (see "Draw function" in the implementation manual)
  draw: (turnout, ..styles) => {
    let size = 0.4
    for gap in turnout.short-gaps {
      let (leg1, leg2) = gap.legs
      cetz.draw.line((0, 0), point-on-leg(leg1.angle, size), point-on-leg(leg2.angle, size), ..styles)
    }
  },
)
