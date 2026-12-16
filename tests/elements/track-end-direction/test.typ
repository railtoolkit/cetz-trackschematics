#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/tests/util.typ": cetz

#set page(width: auto, height: auto)
#set grid(align: center + horizon)

// An end is turned away from its track, along the last part of the track before it. Each
// page draws a track with a bend in the middle for every direction of its first part (the
// rows) and of its last part (the columns), with a buffer stop at both ends. A track that
// turns back onto itself starts where it ends, so that cell is empty.
#let directions = ((1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1), (0, -1), (1, -1))

// The grid of all cells, each drawn by `cell(first, last)` with the start of the track at
// -first, the bend at the origin and the end at last
#let cells(cell) = grid(
  columns: directions.len(),
  gutter: 1em,
  ..for first in directions {
    for last in directions {
      if last == first.map(x => -x) {
        ([],)
      } else {
        (
          cetz.canvas({
            import cetz.draw: rect

            // For the same size of every cell
            rect((-1.5, -1.5), (1.5, 1.5), stroke: none)
            cell(first.map(x => -x), last)
          }),
        )
      }
    }
  }
)

// The track draws its ends
#cells((start, end) => {
  import railtoolkit-trackschematics.generic: *
  track(start, (0, 0), end, start: "]", end: "]")
})

#pagebreak()

// track-end finds the track at the anchors of its start and end
#cells((start, end) => {
  import railtoolkit-trackschematics.generic: *
  track(start, (0, 0), end, name: "t")
  track-end("t.start")
  track-end("t.end")
})

#pagebreak()

// The track and its ends in a turned frame, which is not a multiple of 45°
#cells((start, end) => {
  import cetz.draw: group, rotate
  import railtoolkit-trackschematics.generic: *
  group({
    rotate(30deg)
    track(start, (0, 0), end, start: "]", end: "]")
  })
})

#pagebreak()

// The ends in another frame than the track
#cells((start, end) => {
  import cetz.draw: group, rotate, translate
  import railtoolkit-trackschematics.generic: *
  track(start, (0, 0), end, name: "t")
  group({
    rotate(90deg)
    translate((1, 0))
    track-end("t.start")
    track-end("t.end")
  })
})

#pagebreak()

// Two tracks that meet at the origin, each with a buffer stop there, turned away from its
// own track: the first track is drawn first
#cells((start, end) => {
  import railtoolkit-trackschematics.generic: *
  track(start, (0, 0), end: "]")
  track((0, 0), end, start: "]")
})

#pagebreak()

// The same, with the second track drawn first
#cells((start, end) => {
  import railtoolkit-trackschematics.generic: *
  track((0, 0), end, start: "]")
  track(start, (0, 0), end: "]")
})
