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
// A set lists its elements on these layers, and can have layers of its own between them, also
// with sublayers that have styles (see symbol-set in sets.typ). A track schematic can mix the
// elements of several sets, and CeTZ sorts by number, so the base layers have the same number
// in every set. A new base layer, such as one for signals, is added to base at the place where
// it belongs.
//
// The chapter "Layers" of the user manual says what a track schematic can do with the layers,
// and the one of the implementation manual says how a set lists them.

#import "/src/canvas.typ": init
#import "/src/utils/cetz.typ": cetz
#import "/src/utils/error.typ": layer-body-message, layer-name-message, layer-to-string, unknown-layer-message

// The base layers from top to bottom
#let base = ("foreground", "fittings", "tracks", "background")

// The number of each layer of a set by its name. `names` lists the layers of the set from the
// top: the base layers in their order, and layers of its own between or below them.
// `sublayers` lists the sublayers of a layer from the top, such as
// (changes: ("new", "removed")) for the layers changes.new and changes.removed.
//
// The number of a base layer is minus its place in base. The space down to the next one is
// shared: the sublayers of the base layer have the upper half, and the layers that the set
// lists after it have the lower half, in equal steps, each with its sublayers in the upper
// half of its step. So the base layers stay where they are, however many layers a set has.
#let layer-numbers(names, sublayers: (:)) = {
  let places = base.map(layer => names.position(name => name == layer)) + (names.len(),)

  let numbers = (:)
  for (index, layer) in base.enumerate() {
    let own = names.slice(places.at(index) + 1, places.at(index + 1))
    // Each layer with its number and the height of the space for its sublayers
    let layers = ((layer, -index, 1 / 2),)
    for (place, name) in own.enumerate() {
      layers.push((name, -index - (1 + place / own.len()) / 2, 1 / own.len() / 4))
    }

    for (name, number, height) in layers {
      numbers.insert(name, number)
      let below = sublayers.at(name, default: ())
      for (place, sublayer) in below.enumerate() {
        numbers.insert(name + "." + sublayer, number - place / below.len() * height)
      }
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
//
// `styles` are the styles of the sublayers that have some, by the name of the sublayer. They
// are set as with set-style, and only for `body`.
#let layer-in-set(numbers, styles, name, body) = {
  check-layer(numbers, name, body)
  let number = numbers.at(name)
  let has-styles = name in styles

  init()
  cetz.draw.get-ctx(outside => {
    cetz.draw.set-ctx(ctx => {
      ctx.trackschematics.layer = number
      if has-styles and ctx.trackschematics.style == none {
        ctx.trackschematics.style = ctx.style
      }
      ctx
    })
    if has-styles {
      cetz.draw.set-style(..styles.at(name))
    }
    cetz.draw.on-layer(number, body)
    cetz.draw.set-ctx(ctx => {
      ctx.trackschematics.layer = outside.trackschematics.layer
      ctx.trackschematics.style = outside.trackschematics.style
      if has-styles {
        ctx.style = outside.style
      }
      ctx
    })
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
