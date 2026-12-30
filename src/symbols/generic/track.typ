#import "/src/utils/cetz.typ": cetz

/// The @track: a line through the points of the @track.
///
/// ```examplec
/// >>> cetz.canvas({
/// >>> import railtoolkit-trackschematics.generic: *
/// track((0, 0), (east: 6))
/// track(
///   (0, -1), (east: 6),
///   kind: "secondary",
/// )
/// >>> })
/// ```
///
/// Kinds:
/// - `"main"`: main track, the default
/// - `"secondary"`: secondary track
///
/// Styles:
/// - `stroke`: how to stroke the line, for every @kind. The default `auto` takes the stroke set for the whole canvas with `set-style(stroke: ...)`, else black. See #link("https://typst.app/docs/reference/visualize/line/#parameters-stroke")[Typst's line documentation] for the values of a stroke.
/// - `kind`: values of their own for each @kind, which replace the ones above (see `track()`). By default:
///   - `main: (stroke: 2pt)`
///   - `secondary: (stroke: 1pt)`
#let track = (
  // The kinds of tracks in generic, as the documentation above lists them (see "Symbols" in
  // the implementation manual)
  kinds: (main: "main track", secondary: "secondary track"),
  default-styles: (
    stroke: auto,
    kind: (
      main: (stroke: 2pt),
      secondary: (stroke: 1pt),
    ),
  ),
  // Draws the line through the points of the track, given the data of the track and the
  // styles (see "Track symbol" in the implementation manual)
  draw: (track, ..styles) => cetz.draw.line(..track.points, ..styles, fill: none),
)
