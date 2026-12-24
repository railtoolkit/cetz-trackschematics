// The set generic: the elements of the model with the symbols of generic. A track
// schematic imports them with `import railtoolkit-trackschematics.generic: *`.
//
// Typst exports every name of a module, also the names that it imports. The elements are
// bound in a block, so that only they are exported and the imports stay inside it. A symbol
// is imported under the name of its element and the set it comes from, such as
// track-generic, to tell it from the element.

#let (track, track-end, turnout) = {
  import "/src/model.typ"
  import "/src/symbols/generic/track.typ": track as track-generic
  import "/src/symbols/generic/track-end.typ": track-end as track-end-generic
  import "/src/symbols/generic/turnout.typ": turnout as turnout-generic

  model.bind(
    track: track-generic,
    track-end: track-end-generic,
    turnout: turnout-generic,
  )
}
