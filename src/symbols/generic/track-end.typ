#import "/src/utils/cetz.typ": cetz

/// The @track-end: a bracket across the end of the @track, open towards the @track, for a @buffer-stop, and a dot for a @dead-end.
///
/// ```examplec
/// >>> cetz.canvas({
/// >>> import railtoolkit-trackschematics.generic: *
/// track(
///   (0, 0), (east: 6),
///   start: "buffer-stop",
///   end: "sliding-buffer-stop",
/// )
/// track(
///   (0, -1), (east: 6),
///   start: "dead-end",
///   end: "open-end",
/// )
/// >>> })
/// ```
///
/// Kinds:
/// - `"buffer-stop"` or `"]"`: the bracket at the end of the @track, the default
/// - `"sliding-buffer-stop"` or `"]--"`: the bracket set back from the end, so that the @track goes on behind it
/// - `"dead-end"`: a dot on the end of the @track
/// - `"open-end"`: no mark, because the @track goes on
///
/// Styles:
/// - `stroke`: how to stroke the bracket and the dot, `1.25pt` by default. The dot is filled with the color of the stroke. See #link("https://typst.app/docs/reference/visualize/line/#parameters-stroke")[Typst's line documentation] for the values of a stroke.
#let track-end = (
  // The kinds of ends and their short forms, as the documentation above lists them (see
  // "Symbols" in the implementation manual)
  kinds: (
    buffer-stop: "buffer stop",
    sliding-buffer-stop: "sliding buffer stop",
    dead-end: "end without a buffer stop",
    open-end: "end where the track goes on",
  ),
  short-forms: ("]": "buffer-stop", "]--": "sliding-buffer-stop"),
  default-styles: (stroke: 1.25pt),
  // Draws the end, given the data of the end and the styles (see "Track end symbol" in the
  // implementation manual)
  draw: (end, ..styles) => {
    // An open end has no mark
    if end.kind == "dead-end" {
      cetz.draw.circle((0, 0), radius: .05, ..styles, fill: styles.named().stroke.paint)
    }

    // How far the bracket stands back from the end: a sliding buffer stop leaves the track
    // on which it slides. The symbol is given the kind in full.
    let back = (buffer-stop: 0, sliding-buffer-stop: .3).at(end.kind, default: none)
    if back != none {
      let h = .25
      let w = .1

      // The bracket lies on the track, not beyond the point where it stands
      cetz.draw.translate(x: -styles.named().stroke.thickness / 2)
      cetz.draw.line(
        (-back - w, -h / 2),
        (-back, -h / 2),
        (-back, h / 2),
        (-back - w, h / 2),
        ..styles,
        fill: none,
      )
    }
  },
)
