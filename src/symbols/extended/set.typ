// The set extended: the elements of the model with three kinds of tracks and with the open
// turnout, whose alternative legs start with a small gap. A track schematic imports them
// with `import railtoolkit-trackschematics.extended: *`. The ends of a track have the symbol
// of generic. As in generic, the elements are bound in a block, so that only they are
// exported and the imports stay inside it.

#let (track, track-end, turnout) = {
  import "/src/model.typ"
  import "/src/symbols/extended/track.typ": track as track-extended
  import "/src/symbols/generic/track-end.typ": track-end as track-end-generic
  import "/src/symbols/extended/turnout.typ": turnout as turnout-extended

  model.bind(
    track: track-extended,
    track-end: track-end-generic,
    turnout: turnout-extended,
  )
}
