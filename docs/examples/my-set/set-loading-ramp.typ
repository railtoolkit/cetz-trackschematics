// The set generic, with a loading ramp as one more kind of track end, and with a road on a
// layer of its own

#import "@preview/railtoolkit-trackschematics:0.1.0": symbol-set, generic
#import "@preview/cetz:0.5.2"

#let road-color = luma(75%)

// A striped ramp from the end of the track at (0, 0) to the road at (1, 0)
#let ramp = {
  import cetz.draw: line
  line((0, -.13), (1, -.2), (1, .2), (0, .13), close: true, stroke: none, fill: road-color)
  for x in (.2, .4, .6, .8) {
    line((x, -.2), (x, .2), stroke: white)
  }
}

#let track-end-generic = generic.symbols.track-end

// The symbol of the set generic, with one more kind: a ramp behind a buffer stop
#let track-end-with-ramp = (
  ..track-end-generic,
  kinds: (..track-end-generic.kinds, ramp: "loading ramp"),
  draw: (end, ..styles) => {
    if end.kind == "ramp" {
      ramp
      end.kind = "buffer-stop"
    }
    (track-end-generic.draw)(end, ..styles)
  },
)

// symbol-set() takes the layers of the set from the top, each with the elements on it and
// their symbols. It returns these elements and layer(), which draws on one of the layers.
// A layer with none has no elements, and is for everything else that is drawn.
#let (track, track-end, turnout, layer) = symbol-set(
  foreground: none,
  fittings: (
    track-end: track-end-with-ramp,
    turnout: generic.symbols.turnout,
  ),
  tracks: (track: generic.symbols.track),
  // The only layer that the set generic does not have
  roads: none,
  background: none,
)

// A road with a center line, below the tracks that it crosses
#let road(..points) = layer("roads", {
  cetz.draw.line(..points, stroke: road-color + .4cm)
  cetz.draw.line(..points, stroke: (paint: white, dash: "dashed"))
})
