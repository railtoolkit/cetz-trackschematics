#import "/src/utils/init.typ": cetz
#import "/src/utils/track.typ": styles-of-kind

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
/// Styles:
/// - `stroke`: how to stroke the line, `2pt` by default. See #link("https://typst.app/docs/reference/visualize/line/#parameters-stroke")[Typst's line documentation] for the values of a stroke.
/// - `kind`: values of their own for other @kind:pl, in place of the ones above (see `track`), `(secondary: (stroke: 1pt))` by default.
#let track = (
  default-styles: (stroke: 2pt, kind: (secondary: (stroke: 1pt))),
  // Draws the line through the points of the track, given the data of the track and the
  // styles (see "Track symbol" in the implementation manual)
  draw: (track, ..styles) => cetz.draw.line(..track.points, ..styles),
)

// The stroke of a track of each kind, by kind, as the package gives it to the track above
// for a track without arguments: from what set-style sets for tracks in `ctx` and from the
// defaults. Symbols of turnouts use them to draw like the tracks.
#let track-strokes(ctx) = {
  let styles = cetz.styles.resolve(ctx.style, root: "track", base: track.default-styles)
  let strokes = (main: styles-of-kind(styles, "main").stroke)
  for kind in styles.kind.keys() {
    strokes.insert(kind, styles-of-kind(styles, kind).stroke)
  }
  strokes
}
