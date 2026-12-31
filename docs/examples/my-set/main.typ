// The example basic with a set of its own, which adds a loading ramp and a road

#set page(width: auto, height: auto, margin: 1em)

#import "@preview/railtoolkit-trackschematics:0.1.0"
#import "@preview/cetz:0.5.2"

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *
  // Extends the set generic, and takes its place
  import "set-loading-ramp.typ": *

  track((), (east: 6), name: "tr-1")

  turnout("tr-1.1")
  track((), (north-east: 1), (east: 2), (south-east: 1), name: "tr-2")
  turnout(())

  track("tr-2.3", (east: 1), end: "ramp")
  turnout("tr-2.3")

  // Behind the ramp, which is one unit long
  road((rel: (1, 1), to: "tr-2.end"), (east: 2))
})
