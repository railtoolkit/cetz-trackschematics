#import "@preview/cetz:0.5.2"

// The base layers for symbol-set with the symbols `symbols`, given by the names of their
// elements, on the layers where generic lists these elements
#let on-base-layers(..symbols) = {
  let on-layer(..elements) = symbols.named().pairs().filter(((element, _)) => element in elements.pos()).to-dict()
  (foreground: none, fittings: on-layer("track-end", "turnout"), tracks: on-layer("track"), background: none)
}
