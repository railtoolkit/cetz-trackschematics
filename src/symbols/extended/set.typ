// The set extended: the elements of the model with the open turnout, whose
// alternative legs start with a small gap. A track schematic imports them with
// `import railtoolkit-trackschematics.extended: *`. The track and its ends have the
// symbols of generic. As in generic, the elements are bound in a block, so that only they
// are exported and the imports stay inside it.

#let (track, track-end, turnout) = {
  import "/src/model.typ"
  import "/src/symbols/generic/track.typ": track
  import "/src/symbols/generic/track-end.typ": track-end
  import "/src/symbols/extended/turnout.typ": turnout

  model.bind(track: track, track-end: track-end, turnout: turnout)
}
