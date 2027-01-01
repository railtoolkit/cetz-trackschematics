// What this file is for
//
// sets.typ puts the elements and the symbols of a set together: symbol-set gives each element
// its symbol and its layer, and checks the set against the rules for sets. It is called in the
// set.typ of each set (see "Sets of symbols" in the implementation manual).

#import "/src/elements.typ": default-kinds, is-symbol, track, track-end, turnout
#import "/src/layers.typ": base, layer-in-set, layer-numbers
#import "/src/utils/error.typ": (
  symbol-set-positional-message, default-kind-message, element-twice-message, entry-message, kinds-type-message,
  layer-dot-message, layer-element-message, layer-entries-message, layers-missing-message, layers-order-message,
  layers-to-string, not-a-symbol-message, short-form-is-kind-message, short-form-kind-message,
  short-forms-type-message, style-kind-type-message, style-kind-unknown-message, sublayer-styles-message,
  symbol-to-string,
)

// The entries that the symbol of each element can have: default-styles and draw, kinds for
// an element with kinds, and short-forms for the end of a track
#let symbol-entries = (
  track: ("kinds", "default-styles", "draw"),
  track-end: ("kinds", "short-forms", "default-styles", "draw"),
  turnout: ("default-styles", "draw"),
)

// Stops with an error that names the element `element` if its symbol breaks a rule for the
// symbols of a set (see "Symbols" in the implementation manual). `symbols` are all the
// symbols that symbol-set is given, by element.
#let check-symbol-of-set(symbols, element) = {
  let symbol = symbols.at(element)
  let fail(message) = assert(false, message: symbol-to-string(element) + message)

  if not is-symbol(symbol) {
    fail(not-a-symbol-message(symbol))
  }

  let entries = symbol-entries.at(element)
  for entry in symbol.keys() {
    if entry not in entries {
      fail(entry-message(entries, entry))
    }
  }

  // A symbol without the entry kinds has the default kind only
  if element in default-kinds {
    let kinds = symbol.at("kinds", default: default-kinds.at(element))
    if type(kinds) != dictionary or not kinds.values().all(label => type(label) == str) {
      fail(kinds-type-message(kinds))
    }

    let default-kind = default-kinds.at(element).keys().first()
    if default-kind not in kinds {
      fail(default-kind-message(default-kind, kinds))
    }

    let short-forms = symbol.at("short-forms", default: (:))
    if type(short-forms) != dictionary {
      fail(short-forms-type-message(short-forms))
    }
    for (short-form, kind) in short-forms {
      if short-form in kinds {
        fail(short-form-is-kind-message(short-form))
      }
      if type(kind) != str or kind not in kinds {
        fail(short-form-kind-message(short-form, kinds, kind))
      }
    }

    // The styles under kind of a track are for kinds that the symbol has
    if element == "track" {
      let styles = symbol.default-styles.at("kind", default: (:))
      if type(styles) != dictionary {
        fail(style-kind-type-message(styles))
      }
      for kind in styles.keys() {
        if kind not in kinds {
          fail(style-kind-unknown-message(kind, kinds))
        }
      }
    }
  }
}

// Whether `entries`, what a set lists on a layer, are sublayers with their styles, and not
// elements with their symbols. `elements` are the names of the elements that there are. An
// unknown name with a symbol is a mistake in the name of an element, not a sublayer.
#let are-sublayers(entries, elements) = entries.pairs().all(((name, value)) => {
  name not in elements and not is-symbol(value)
})

// Stops with an error if `layers`, the layers that a set gives to symbol-set, break a rule
// (see "Layers" in the implementation manual). They are a dictionary of each layer, from the
// top, with the symbols of the elements on it, the styles of its sublayers, or none.
// `elements` are the names of the elements that there are.
#let check-layers(layers, elements) = {
  let fail(message) = assert(false, message: layers-to-string() + message)

  let names = layers.keys()
  let missing = base.filter(name => name not in names)
  if missing.len() > 0 {
    fail(layers-missing-message(base, missing))
  }

  let places = base.map(name => names.position(layer => layer == name))
  if places != places.sorted() or places.first() != 0 {
    fail(layers-order-message(base, names))
  }

  let layer-of = (:)
  for (layer, entries) in layers {
    // The dot separates a sublayer, such as changes.new, from its layer
    if "." in layer {
      fail(layer-dot-message(layer))
    }
    if entries == none {
      continue
    }
    if type(entries) != dictionary {
      fail(layer-entries-message(layer, entries))
    }
    if are-sublayers(entries, elements) {
      for (sublayer, styles) in entries {
        if "." in sublayer {
          fail(layer-dot-message(sublayer))
        }
        if type(styles) != dictionary {
          fail(sublayer-styles-message(layer, sublayer, styles))
        }
      }
      continue
    }
    for element in entries.keys() {
      if element not in elements {
        fail(layer-element-message(layer, elements, element))
      }
      if element in layer-of {
        fail(element-twice-message(element, (layer-of.at(element), layer)))
      }
      layer-of.insert(element, layer)
    }
  }
}

// The elements of a set, as it gives them to a track schematic, layer, which draws on the
// layers of the set, and symbols, its symbols by element, from which another set can take
// some. symbol-set takes the layers of the set from the top, each with the symbols of
// the elements that lie on it, or none:
//
//   symbol-set(
//     foreground: none,
//     fittings: (track-end: bracket, turnout: triangle),
//     tracks: (track: line),
//     background: none,
//   )
//
// Each element lies on the layer that lists it. The base layers (see layers.typ) have to be
// there, and a set can have layers of its own between them or below them. In place of elements,
// a layer can list sublayers from the top, each with its styles, such as
// changes: (new: (stroke: red), removed: (stroke: yellow)). What a track schematic draws on the
// sublayer, here changes.new, takes these styles.
//
// symbol-set returns the elements that it is given symbols for, each with the set in its
// parameter _set: by element, all the symbols and the numbers of the layers. An element draws
// with its own symbol when its parameter symbol is not given or is auto, and a track draws the
// ends given to it as a kind with the symbol for track-end. symbol-set also checks the layers
// and each symbol against the rules for them, so that a mistake is found where the set is
// defined.
#let symbol-set(..layers) = {
  let elements = (track: track, track-end: track-end, turnout: turnout)
  assert.eq(layers.pos(), (), message: layers-to-string() + symbol-set-positional-message())
  let layers = layers.named()
  check-layers(layers, elements.keys())

  // The symbol of each element and the layer that it lies on, and the sublayers of each layer
  // that lists some, with the styles of each sublayer
  let symbols = (:)
  let layer-of = (:)
  let sublayers = (:)
  let styles = (:)
  for (layer, entries) in layers.pairs().filter(((layer, entries)) => entries != none) {
    if are-sublayers(entries, elements.keys()) {
      sublayers.insert(layer, entries.keys())
      styles += entries.pairs().map(((sublayer, values)) => (layer + "." + sublayer, values)).to-dict()
    } else {
      symbols += entries
      layer-of += entries.keys().map(element => (element, layer)).to-dict()
    }
  }
  for element in symbols.keys() {
    check-symbol-of-set(symbols, element)
  }

  let numbers = layer-numbers(layers.keys(), sublayers: sublayers)
  let definition = (
    symbols: symbols,
    layers: layer-of.pairs().map(((element, layer)) => (element, numbers.at(layer))).to-dict(),
  )

  let bound = symbols.keys().map(element => (element, elements.at(element).with(_set: definition))).to-dict()
  (..bound, layer: layer-in-set.with(numbers, styles), symbols: symbols)
}
