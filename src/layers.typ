// What this file is for
//
// layers.typ says on which layer of the canvas the package draws what, like the layers of a
// map or a CAD drawing: a layer holds things of one sort, and a layer lies over the ones
// below it, whatever the order in which the track schematic draws them. CeTZ draws the
// layers from the lowest to the highest number (see on-layer in CeTZ), and what is drawn
// without on-layer is on layer 0. That is the layer foreground, so what a track schematic
// draws by itself, such as a label or a signal, lies over the track schematic. The package
// draws on the layers below it.
//
// Everything outside this file names a layer by its name, and this file turns the name into
// the number that CeTZ needs. The base layers, which every set has, are:
//
//   foreground   what the track schematic draws itself, the layer 0 of CeTZ; the package
//                draws nothing on it
//   fittings     what lies on the tracks, such as the turnouts and the ends of tracks
//   tracks       the tracks of all kinds
//   background   the lowest layer, for what lies under the track schematic, such as a
//                background color; the package draws nothing on it
//
// A set lists its elements on these layers, and can have layers of its own between them (see
// bind in model.typ). A track schematic can mix the elements of several sets, and CeTZ sorts by
// number, so the base layers have the same number in every set. A new base layer, such as one
// for signals, is added to base at the place where it belongs.
//
// The chapter "Layers" of the user manual says what a track schematic can do with the layers,
// and the one of the implementation manual says how a set lists them.

#import "/src/utils/error.typ": layer-body-message, layer-name-message, layer-to-string, unknown-layer-message
#import "/src/utils/init.typ": cetz, init

// The base layers from top to bottom
#let base = ("foreground", "fittings", "tracks", "background")

// The number of each layer of a set by its name. `names` lists the layers of the set from the
// top: the base layers in their order, and layers of its own between or below them.
//
// The number of a base layer is minus its place in base, and the layers that the set lists
// after it divide the space down to the next one in equal steps. So the base layers stay where
// they are, however many layers a set has.
#let layer-numbers(names) = {
  let places = base.map(layer => names.position(name => name == layer)) + (names.len(),)

  let numbers = (:)
  for (index, layer) in base.enumerate() {
    numbers.insert(layer, -index)
    let own = names.slice(places.at(index) + 1, places.at(index + 1))
    for (place, name) in own.enumerate() {
      numbers.insert(name, -index - (place + 1) / (own.len() + 1))
    }
  }
  numbers
}

// Stops with an error if layer cannot take `name` or `body`: the name of a layer in `numbers`,
// the numbers of the layers of the set, and something drawn
#let check-layer(numbers, name, body) = {
  let fail(message) = assert(false, message: layer-to-string() + message)
  if type(name) != str {
    fail(layer-name-message(name))
  }
  if body != none and (type(body) != array or not body.all(element => type(element) == function)) {
    fail(layer-body-message(body))
  }
  if name not in numbers {
    fail(unknown-layer-message(numbers.keys(), name))
  }
}

// The function layer of a set, which a track schematic imports with the elements: puts what
// `body` draws on the layer `name`. What is in a layer inside of `body` stays on that one.
// `numbers` are the numbers of the layers of the set. The tracks, ends and turnouts in `body`
// choose their layers themselves, so they find the number in the context and take it instead.
#let layer-in-set(numbers, name, body) = {
  check-layer(numbers, name, body)
  let number = numbers.at(name)

  init()
  cetz.draw.get-ctx(outside => {
    let move-to(layer) = cetz.draw.set-ctx(ctx => {
      ctx.trackschematics.layer = layer
      ctx
    })

    move-to(number)
    cetz.draw.on-layer(number, body)
    move-to(outside.trackschematics.layer)
  })
}

// The number of the layer of each element that belongs to no set, the one that lists the
// element in generic
#let layers-without-set = {
  let numbers = layer-numbers(base)
  (track: numbers.tracks, track-end: numbers.fittings, turnout: numbers.fittings)
}

// Puts `body`, what the symbol of an element draws, on the layer with the number `number`, the
// one that the set lists the element on, except for what the symbol has put on another one
// with the function layer of a set. If the element is moved, all of `body` goes on the layer
// `moved-to`, so that its parts stay together. That is the number that layer-in-set leaves in
// the context, or none.
//
// This does what on-layer of CeTZ does, but each drawing in `body` marks its own drawables as
// it is processed. That takes less time than processing them once more inside another
// drawing, for each track, end and turnout of a track schematic.
#let place-on-layer(number, moved-to, body) = if body == none { () } else {
  let layer-of(drawable) = {
    if moved-to != none { return moved-to }
    let present = drawable.at("z-index", default: none)
    if present == none { number } else { present }
  }

  body.map(element => ctx => {
    let result = element(ctx)
    if "drawables" in result {
      // A drawing gives its drawables as an array or as one
      let drawables = result.drawables
      if type(drawables) == dictionary { drawables = (drawables,) }
      result.drawables = drawables.map(drawable => drawable + (z-index: layer-of(drawable)))
    }
    result
  })
}
