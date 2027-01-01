#set page(width: auto, height: auto, margin: 1em)

#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/tests/util.typ": cetz

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  for dir in ("north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west") {
    track((0, 0), ((dir): 1), name: "tr-" + dir)
  }

  for dir in ("north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west") {
    track-end("tr-" + dir + ".end")
  }
})

#pagebreak()

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  for dir in ("north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west") {
    track((rel: ((dir): 1), to: (0, 0)), (0, 0), name: "tr-" + dir)
  }

  for dir in ("north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west") {
    track-end("tr-" + dir + ".start")
  }
})

#pagebreak()

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  for dir in ("north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west") {
    track((0, 0), ((dir): 1), end: track-end)
  }
})


#pagebreak()

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  for dir in ("north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west") {
    track((rel: ((dir): 1), to: (0, 0)), (0, 0), start: track-end)
  }
})

#pagebreak()

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  for dir in ("north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west") {
    track((0, 0), ((dir): 1), end: "]")
  }
})


#pagebreak()

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  for dir in ("north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west") {
    track((rel: ((dir): 1), to: (0, 0)), (0, 0), start: "]")
  }
})

#pagebreak()

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  for dir in ("north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west") {
    track((0, 0), ((dir): 1), end: "buffer-stop")
  }
})

#pagebreak()

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  for dir in ("north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west") {
    track((0, 0), ((dir): 1), name: "tr-" + dir)
    track-end("tr-" + dir + ".end", kind: "sliding-buffer-stop")
  }
})

#pagebreak()

#cetz.canvas({
  import railtoolkit-trackschematics.generic: *

  for dir in ("north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west") {
    track((rel: ((dir): 1), to: (0, 0)), (0, 0), start: "]--")
  }
})
