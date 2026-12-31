// The set extended, which shows what a set can do. A track schematic imports it with
// `import railtoolkit-trackschematics.extended: *`.
//
// "Sets of symbols" in the implementation manual explains how this file is built.

/// From the top (see the chapter @layers):
/// - `foreground`: what you draw yourself
/// - `changes`: a stage of construction work, with a layer for each change in a color
///   - `changes.temporary`: blue, for what is there only during the work
///   - `changes.new`: red
///   - `changes.removed`: yellow
/// - `fittings`: the @turnout:pl and the @track-end:pl
/// - `tracks`: the @track:pl
/// - `background`: what you draw under the @track-schematic
///
/// What is on the layer `changes` covers the existing state, even if you draw that later.
/// Lines and areas take the color of their layer, unless you give them another one.
/// Put each state into a `group()` of its own, so that a @turnout does not count the @track:pl of another state.
/// In this example, the upper @track is extended to the left, and its connection to the lower one is replaced:
///
/// ```examplec
/// >>> cetz.canvas({
/// >>> import cetz.draw: *
/// >>> import railtoolkit-trackschematics.extended: *
/// // The existing state
/// group({
///   track((0, 0), (east: 6))
///   track((2, 0), (3, 1), (6, 1))
///   turnout((2, 0))
/// })
/// layer("changes.removed", group({
///   track((1, 0), (east: 3))
///   track((2, 0), (3, 1), (4, 1))
///   turnout((2, 0))
/// }))
/// layer("changes.new", group({
///   track((1, 0), (east: 3))
///   track((0, 1), (east: 4))
///   track((3, 0), (2, 1))
///   turnout((3, 0))
///   turnout((2, 1))
/// }))
/// >>> })
/// ``` <example-of-changes>

#let (
  // Elements
  track,
  track-end,
  turnout,
  // Draws on the layers of the set
  layer,
  // The symbols by element, for a set that takes some of them
  symbols,
) = {
  import "/src/sets.typ": symbol-set
  import "/src/symbols/extended/track.typ": track as track-extended
  import "/src/symbols/generic/track-end.typ": track-end as track-end-generic
  import "/src/symbols/extended/turnout.typ": turnout as turnout-extended

  // The layers from the top, each with the elements on it and their symbols
  symbol-set(
    foreground: none,
    // For a stage of construction work, over what exists, as the documentation above describes
    changes: (
      temporary: (stroke: blue, fill: blue),
      new: (stroke: red, fill: red),
      removed: (stroke: yellow, fill: yellow),
    ),
    fittings: (
      track-end: track-end-generic,
      turnout: turnout-extended,
    ),
    tracks: (track: track-extended),
    background: none,
  )
}
