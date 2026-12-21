#import "/src/utils/init.typ": cetz

/// The @track: a line through the points of the @track.
/// A @main-track takes the styles under `main` in place of the ones above them.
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
/// - `stroke`: how to stroke the line, `1pt` by default. See #link("https://typst.app/docs/reference/visualize/line/#parameters-stroke")[Typst's line documentation] for the values of a stroke.
/// - `main`: the styles of a @main-track, the @kind that a @track has by default, `(stroke: 2pt)` by default.
#let track = (
  default-styles: (stroke: 1pt, main: (stroke: 2pt)),
  // Draws the line through the points of the track, given the data of the track and the
  // styles (see "Track symbol" in the implementation manual)
  draw: (track, ..styles) => {
    let styles = styles.named()

    if track.kind == "main" {
      styles = cetz.styles.resolve(styles, merge: styles.main)
    }

    cetz.draw.line(..track.points, ..styles)
  },
)

// The stroke of a main track and the one of any other track, as (main:, other:): the styles
// set for tracks in `ctx` over the default styles of the track above, and for main tracks
// the ones under main over them. Symbols of turnouts draw like the tracks with them.
#let track-strokes(ctx) = {
  let styles = cetz.styles.resolve(ctx.style, root: "track", base: track.default-styles)
  (main: cetz.styles.resolve(styles, merge: styles.main).stroke, other: styles.stroke)
}
