// The set generic. A track schematic imports it with
// `import railtoolkit-trackschematics.generic: *`.
//
// "Sets of symbols" in the implementation manual explains how this file is built.

/// From the top (see the chapter "Layers"):
/// - `foreground`: what you draw yourself
/// - `fittings`: the @turnout:pl and the @track-end:pl
/// - `tracks`: the @track:pl
/// - `background`: what you draw under the @track-schematic

#let (
  // Elements
  track,
  track-end,
  turnout,
  // Draws on the layers of the set
  layer,
) = {
  import "/src/model.typ"
  import "/src/symbols/generic/track.typ": track as track-generic
  import "/src/symbols/generic/track-end.typ": track-end as track-end-generic
  import "/src/symbols/generic/turnout.typ": turnout as turnout-generic

  // The layers from the top, each with the elements on it and their symbols
  model.bind(
    foreground: none,
    fittings: (
      track-end: track-end-generic,
      turnout: turnout-generic,
    ),
    tracks: (track: track-generic),
    background: none,
  )
}
