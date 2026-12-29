#import "/src/utils/init.typ": cetz

/// The @track: a line through the points of the @track, as in the @set `generic`, with three @kind:pl of
/// @track:pl.
/// A @track of the @kind `"line"` looks like a railway line on a map: black and white alternate inside a black frame.
///
/// ```examplec
/// >>> cetz.canvas({
/// >>> import railtoolkit-trackschematics.extended: *
/// track((0, 0), (east: 6), kind: "line")
/// track((0, -1), (east: 6))
/// track(
///   (0, -2), (east: 6),
///   kind: "service",
/// )
/// >>> })
/// ```
///
/// Kinds:
/// - `"line"`: main track of a line, which trains run on from station to station
/// - `"main"`: other main track, such as a passing loop in a station; the default
/// - `"service"`: service track, which is not a main track, such as a siding
///
/// Styles:
/// - `stroke`: how to stroke the line, for every @kind. The default `auto` takes the stroke set for the whole canvas with `set-style(stroke: ...)`, else black. See #link("https://typst.app/docs/reference/visualize/line/#parameters-stroke")[Typst's line documentation] for the values of a stroke.
/// - `inner`: how to stroke a second line, drawn over the line, for every @kind. With `none`, the default, there is no second line.
/// - `kind`: values of their own for each @kind, which replace the ones above (see `track()`). By default:
///   - `line: (stroke: 2pt, inner: (paint: white, thickness: 1pt, dash: (array: (4pt, 4pt), phase: 4pt)))`
///   - `main: (stroke: 2pt)`
///   - `service: (stroke: 1pt)`
#let track = (
  // The kinds of tracks in extended, as the documentation above lists them (see "Symbols" in
  // the implementation manual)
  kinds: (line: "main track of a line", main: "other main track", service: "service track"),
  default-styles: (
    stroke: auto,
    inner: none,
    kind: (
      line: (
        stroke: 2pt,
        inner: (paint: white, thickness: 1pt, dash: (array: (4pt, 4pt), phase: 4pt)),
      ),
      main: (stroke: 2pt),
      service: (stroke: 1pt),
    ),
  ),
  // Draws the line through the points of the track and the second line over it, given the
  // data of the track and the styles (see "Track symbol" in the implementation manual)
  draw: (track, stroke: auto, inner: none) => {
    cetz.draw.line(..track.points, stroke: stroke, fill: none)
    if inner != none {
      cetz.draw.line(..track.points, stroke: inner, fill: none)
    }
  },
)
