// What this file is for
//
// model.typ holds the elements that a track schematic is made of, such as tracks and
// turnouts. An element says where it is and what it connects. This file gives each
// element its parameters, their documentation and the checks of its arguments. New
// elements, and aliases that refer to them, are added here.
//
// How an element looks is up to its symbol, which belongs in src/symbols/. A symbol
// only draws what it is given. Working out what to draw is done elsewhere: types.typ
// puts an element into the canvas (the context, names and anchors, styles, and when it
// is drawn), and utils/ holds the calculations, such as angles and positions on a
// track. A track schematic imports the elements from a set of symbols, which binds its
// symbols to them with bind at the end of this file.
//
// Documenting an element
//
// An element is a function with documentation for tidy in front of it and in front of
// each of its parameters: a one-line summary, a few sentences, an example and, for every
// parameter, a description and a type after the arrow. Lines that start with >>> are run
// in the example, but not shown. For a marker on a track:
//
//   /// Draws a marker on a track.
//   ///
//   /// A marker stands at a position on a track.
//   ///
//   /// ```examplec
//   /// >>> cetz.canvas({
//   /// >>> import railtoolkit-trackschematics.generic: *
//   /// track((), (east: 3), name: "tr-1")
//   /// marker("tr-1.2")
//   /// >>> })
//   /// ```
//   #let marker(
//     /// The position of the marker on a track.
//     /// -> coordinate
//     point,
//
//     /// The symbol that draws the marker.
//     /// -> auto | dictionary
//     symbol: auto,
//
//     /// Styles for the symbol, as named arguments.
//     /// -> any
//     ..styles,
//   ) = {
//     ...
//   }
//
// tidy does not stop when a description or a type is missing: the manual then shows the
// parameter without it, or not at all. So look at the entry in the manual. A parameter that
// the manual leaves out, whose name starts with _, has a comment with two slashes. tidy
// splits the parameters at every comma, also in such a comment, so the comment must not
// contain one.
// Doc comments are Typst markup: text in angle brackets is a label and does not show.
//
// The manual lists the parameters in the order of the function, and every element keeps
// the same order, from where it is to how it looks: the coordinates, name, kind, what
// else it is in the track schematic (such as the ends of a track or the preferred legs of
// a turnout), checks such as strict, and last symbol and the styles.
//
// The manual is built from the documentation in this file with tidy. Documentation is
// written with three slashes, so this header uses two to stay out of it.

#import "/src/layers.typ": base, layer-in-set, layer-numbers
#import "/src/types.typ": check-symbol, end-of-track-type, is-symbol, track-type, turnout-type
#import "/src/utils/error.typ": (
  bind-positional-message, default-kind-message, element-to-string, element-twice-message, end-element-message,
  entry-message, kind-message, kinds-type-message, layer-dot-message, layer-element-message, layer-entries-message,
  layers-missing-message, layers-order-message, layers-to-string, not-a-symbol-message, positional-styles-message,
  short-form-is-kind-message, short-form-kind-message, short-forms-type-message, style-kind-type-message,
  style-kind-unknown-message, sublayer-styles-message, symbol-to-string,
)

// The default kind of each element with kinds, by its name with its label: the only kind
// that the element has without a set
#let default-kinds = (track: (main: "main track"), track-end: (buffer-stop: "buffer stop"))

// The kinds of the element `element` in its set, given by `_set`, the set as bind gives it
// to the element (none without a set): as (kinds:, short-forms:), each kind by its name with
// its label and each short form with the kind that it stands for, from the symbol of the
// element. Without a set, or if that symbol lists no kinds, the element has only its
// default kind.
#let kinds-in-set(_set, element) = {
  let symbol = if _set == none { (:) } else { _set.symbols.at(element, default: (:)) }
  (
    kinds: symbol.at("kinds", default: default-kinds.at(element)),
    short-forms: symbol.at("short-forms", default: (:)),
  )
}

// The entries that the symbol of each element can have: default-styles and draw, kinds for
// an element with kinds, and short-forms for the end of a track
#let symbol-entries = (
  track: ("kinds", "default-styles", "draw"),
  track-end: ("kinds", "short-forms", "default-styles", "draw"),
  turnout: ("default-styles", "draw"),
)

// Stops with an error that names the element `element` if its symbol breaks a rule for the
// symbols of a set (see "Symbols" in the implementation manual). `symbols` are all the
// symbols that bind is given, by element.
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

// Stops with an error if `layers`, the layers that a set gives to bind, break a rule (see
// "Layers" in the implementation manual). They are a dictionary of each layer, from
// the top, with the symbols of the elements on it, the styles of its sublayers, or none.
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

/// Draws a @track-end.
///
/// A @track-end is drawn at the start or the end of a @track, turned away from the @track.
/// If several @track:pl start or end there, it belongs to the one drawn last.
/// Its @kind says what is there.
///
/// ```examplec
/// >>> cetz.canvas({
/// >>> import railtoolkit-trackschematics.generic: *
/// track(
///   (), (east: 4), (north-east: 2),
///   name: "tr-1",
/// )
/// track-end(())
/// track-end(
///   "tr-1.start",
///   kind: "sliding-buffer-stop",
/// )
/// >>> })
/// ```
///
/// A @track draws its @track-end:pl itself, given their @kind:pl with its parameters `ends`, `start` and `end`.
/// A @track-end with arguments of its own is given there as `track-end.with(...)`:
///
/// ```examplec
/// >>> cetz.canvas({
/// >>> import railtoolkit-trackschematics.generic: *
/// track(
///   (), (east: 3),
///   ends: "]",
///   end: track-end.with(stroke: red),
/// )
/// >>> })
/// ```
#let track-end(
  /// The start or the end of a @track.
  /// -> coordinate
  point,

  /// The @kind of the @track-end, in full or as its short form. Each @set has its own @kind:pl and short forms, listed in its section of the chapter @symbols, and all have `"buffer-stop"`, the default. A @kind that the @set does not have is an error. In the @set `generic`, `"buffer-stop"` or `"]"` is a @buffer-stop and `"sliding-buffer-stop"` or `"]--"` a @sliding-buffer-stop, which brakes a train by sliding along the rails.
  /// -> str
  kind: "buffer-stop",

  /// The @symbol that draws the @track-end.
  /// With `auto`, the default, it is the @symbol of the @set that the @track-end is imported from.
  /// A @symbol given here draws the @track-end instead, and the @track-end then takes the styles of that @symbol (see the chapter @symbols).
  /// -> auto | dictionary
  symbol: auto,

  /// Styles for the @symbol, as named arguments, for example `stroke: red`. They take precedence over `set-style(track-end: ...)`.
  /// A style that the @symbol does not have is ignored.
  /// -> any
  ..styles,

  // The set that the end is imported from, its symbols and layers (see bind at the end of
  // this file); the user manual leaves this parameter out.
  _set: none,
) = {
  let symbol = if symbol == auto and _set != none { _set.symbols.at("track-end", default: auto) } else { symbol }
  check-symbol("track end", symbol, point, none)

  assert(
    styles.pos().len() == 0,
    message: element-to-string("track end", point, none) + positional-styles-message(styles.pos()),
  )
  // The kind in full, also where it is given by its short form
  let (kinds, short-forms) = kinds-in-set(_set, "track-end")
  let kind = if type(kind) == str { short-forms.at(kind, default: kind) } else { kind }
  assert(
    kind in kinds,
    message: element-to-string("track end", point, none) + kind-message("end", kinds, kind, short-forms: short-forms),
  )

  let type-def = (
    name: "track-end",
    default-styles: symbol.default-styles,
    draw: symbol.draw,
    ..if _set != none { (layer: _set.layers.track-end) },
  )
  end-of-track-type(type-def, point, kind: kind, ..styles)
}

/// Draws a @track.
///
/// ```examplec
/// >>> cetz.canvas({
/// >>> import railtoolkit-trackschematics.generic: *
/// track((), (east: 3), (north-east: 2), (east: 4))
/// >>> })
/// ```
#let track(
  /// Two or more coordinates of the @track, as positional arguments.
  /// Named arguments that are not parameters of `track()` are styles for its @symbol, for example `stroke: red`. They take precedence over `set-style(track: ...)`.
  /// A style that the @symbol does not have is ignored.
  /// -> coordinate
  ..points,

  /// The name of the @track, for its @position:pl and anchors, such as `"tr-1.2"`.
  /// -> none | str
  name: none,

  /// The @kind of the @track. Each @set has its own @kind:pl, listed in its section of the chapter @symbols, and all have `"main"`, the default. A @kind that the @set does not have is an error. In the @set `generic`, `"main"` is a @main-track and `"secondary"` a @secondary-track:
  ///
  /// ```examplec
  /// >>> cetz.canvas({
  /// >>> import railtoolkit-trackschematics.generic: *
  /// track((0, 0), (east: 7))
  /// track(
  ///   (0, -1), (east: 7),
  ///   kind: "secondary",
  /// )
  /// >>> })
  /// ```
  ///
  /// The styles set for @track:pl apply to every @kind. Values given under `kind` for one @kind replace them for that @kind, a stroke only in the parts that it gives. By default each @kind of the @set `generic` gives its width there, so `set-style(track: (stroke: red))` makes every @track red and keeps the widths, and `set-style(track: (kind: (main: (stroke: 3pt))))` makes the @main-track:pl 3pt wide.
  /// -> str
  kind: "main",

  /// The @track-end:pl of the @track, at its first and its last point: given by their @kind, such as `"buffer-stop"`, or, with arguments of its own, as `track-end.with(...)` (see `track-end()`).
  /// With `none`, the default, none are drawn.
  /// `start` and `end` give one of them another value.
  ///
  /// ```examplec
  /// >>> cetz.canvas({
  /// >>> import railtoolkit-trackschematics.generic: *
  /// track(
  ///   (), (east: 3),
  ///   ends: "buffer-stop",
  /// )
  /// track(
  ///   (0, -1), (east: 3),
  ///   ends: "buffer-stop",
  ///   end: "sliding-buffer-stop",
  /// )
  /// >>> })
  /// ```
  /// -> none | str | function
  ends: none,

  /// The @track-end at the first point of the @track, like `ends`.
  /// With `auto`, the default, it is the value of `ends`.
  /// -> auto | none | str | function
  start: auto,

  /// Like `start`, at the last point of the @track.
  /// -> auto | none | str | function
  end: auto,

  /// The @symbol that draws the @track.
  /// With `auto`, the default, it is the @symbol of the @set that the @track is imported from.
  /// A @symbol given here draws the @track instead, and the @track then takes the styles of that @symbol (see the chapter @symbols).
  /// -> auto | dictionary
  symbol: auto,

  // The set that the track is imported from, its symbols and layers (see bind at the end of
  // this file); the user manual leaves this parameter out.
  _set: none,
) = {
  let symbol = if symbol == auto and _set != none { _set.symbols.at("track", default: auto) } else { symbol }
  check-symbol("track", symbol, points.pos(), name)
  let kinds = kinds-in-set(_set, "track").kinds
  assert(
    kind in kinds,
    message: element-to-string("track", points.pos(), name) + kind-message("track", kinds, kind),
  )

  // The kinds of ends in the set of the track, and their short forms
  let end-kinds = kinds-in-set(_set, "track-end")

  // The element at one end of the track, from the value of the parameter `ends`, `start` or
  // `end` (`which`): a function, an end of a kind or of the short form of one, or none. The
  // track checks the kind itself, so that an error names the track.
  let end-element(element, which) = if type(element) == str {
    assert(
      end-kinds.short-forms.at(element, default: element) in end-kinds.kinds,
      message: element-to-string("track", points.pos(), name)
        + end-element-message(which, end-kinds.kinds, end-kinds.short-forms, element),
    )

    point => track-end(point, kind: element, _set: _set)
  } else if type(element) == function {
    element
  }

  let type-def = (
    name: "track",
    default-styles: symbol.default-styles,
    draw: symbol.draw,
    ..if _set != none { (layer: _set.layers.track) },
  )
  track-type(
    type-def,
    points.pos(),
    name: name,
    kind: kind,
    start: if start == auto { end-element(ends, "ends") } else { end-element(start, "start") },
    end: if end == auto { end-element(ends, "ends") } else { end-element(end, "end") },
    ..points.named(),
  )
}


/// Draws a @turnout where @track:pl meet.
///
/// A @turnout is placed at a point, its center, and the @track:pl that meet there give its @leg:pl:
/// a @track that ends or starts there gives one @leg, a @track that runs through or bends there gives two.
/// Two @track:pl on top of each other count twice.
/// The @track:pl can be drawn before or after the @turnout, in any order.
///
/// The @leg:pl have to form one of four patterns, turned in steps of 45°:
///
/// - @simple-turnout: a straight @track and a @leg that diverges at 45°
/// - @symmetric-turnout: two @leg:pl that diverge at 45° to either side
/// - @three-way-turnout: a straight @track and a @leg that diverges at 45° to each side
/// - @slip: two straight @track:pl that cross at 45°, the same @leg:pl as a @diamond-crossing
///
/// ```examplec
/// >>> cetz.canvas({
/// >>> import railtoolkit-trackschematics.generic: *
/// // Simple turnout
/// track((0, 0), (east: 3), name: "tr-1")
/// turnout("tr-1.1")
/// track((), (north-east: 1), (east: 1))
///
/// // Symmetric turnout
/// turnout((5, 0), name: "to-1")
/// track((4, 0), "to-1", (north-east: 1))
/// track("to-1", (south-east: 1))
/// >>> })
/// ```
///
/// ```examplec
/// >>> cetz.canvas({
/// >>> import railtoolkit-trackschematics.generic: *
/// // Three-way turnout
/// track((0, 0), (east: 3), name: "tr-1")
/// turnout("tr-1.1", name: "to-1")
/// track("to-1", (north-east: 1), (east: 1))
/// track("to-1", (south-east: 1), (east: 1))
///
/// // Slip
/// track((4, 0), (east: 3), name: "tr-2")
/// track((4, -1), (north-east: 2), (east: 1))
/// turnout("tr-2.1")
/// >>> })
/// ```
///
/// The @turnout is drawn as soon as its @leg:pl form one of the patterns: when it is placed, or after the @track that completes the pattern.
/// If a later @track adds a @leg, the @turnout is drawn again, so a @three-way-turnout may first be drawn as a @simple-turnout.
/// It lies over all @track:pl, also over those that are drawn later (see the chapter @layers).
///
/// A @turnout sees the @track:pl of its own group and the @track:pl drawn before the group, but not the @track:pl of other groups.
/// So a @turnout outside a group misses the @leg:pl of the @track:pl inside it.
///
#let turnout(
  /// The center of the @turnout, where its @track:pl meet.
  /// -> coordinate
  point,

  /// The name of the @turnout, an anchor at its center.
  /// -> none | str
  name: none,

  /// The @track or @track:pl whose @leg:pl are preferred, by name.
  ///
  /// A @turnout can have a normal position, which it is set to by default. The @leg that it leads to in this position is the @preferred-leg, the other one is the @alternative-leg, and a @symbol can show them differently (see the chapter @symbols).
  /// A @three-way-turnout has two @alternative-leg:pl, and a @slip has a @preferred-leg and an @alternative-leg on each side.
  ///
  /// With `auto`, the default, the @preferred-leg is the one that runs straight through the @turnout, and if both or neither do, the @leg of the @track that was drawn first.
  /// A name decides where exactly one of the two @leg:pl belongs to a named @track. A name that no @track of the @turnout has changes nothing.
  /// A @turnout has only one normal position, so in a @three-way-turnout name the @track of only one of the two @diverging-leg:pl: naming both is an error.
  /// -> auto | str | array
  preferred: auto,

  /// Raise an error if the @leg:pl of the @turnout form none of the patterns and no @track that is drawn later can still add a missing @leg.
  /// With `false` such a @turnout is left out without a message.
  /// A @turnout with fewer than three @leg:pl is never an error, it is just not drawn.
  /// -> bool
  strict: true,

  /// The @symbol that draws the @turnout.
  /// With `auto`, the default, it is the @symbol of the @set that the @turnout is imported from.
  /// A @symbol given here draws the @turnout instead, and the @turnout then takes the styles of that @symbol (see the chapter @symbols).
  /// -> auto | dictionary
  symbol: auto,

  /// Styles for the @symbol, as named arguments, for example `fill: red`. They take precedence over `set-style(turnout: ...)`.
  /// A style that the @symbol does not have is ignored.
  /// -> any
  ..styles,

  // The set that the turnout is imported from, its symbols and layers (see bind at the end of
  // this file); the user manual leaves this parameter out.
  _set: none,
) = {
  let symbol = if symbol == auto and _set != none { _set.symbols.at("turnout", default: auto) } else { symbol }
  check-symbol("turnout", symbol, point, name)

  let type-def = (
    name: "turnout",
    default-styles: symbol.default-styles,
    draw: symbol.draw,
    ..if _set != none { (layer: _set.layers.turnout) },
  )
  turnout-type(type-def, point, name: name, strict: strict, preferred: preferred, ..styles)
}

// The elements of a set, as it gives them to a track schematic, and layer, which draws on the
// layers of the set. bind takes the layers of the set from the top, each with the symbols of
// the elements that lie on it, or none:
//
//   bind(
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
// bind returns the elements that it is given symbols for, each with the set in its parameter
// _set: by element, all the symbols and the numbers of the layers. An element draws with its
// own symbol when its parameter symbol is not given or is auto, and a track draws the ends
// given to it as a kind with the symbol for track-end. bind also checks the layers and each
// symbol against the rules for them, so that a mistake is found where the set is defined.
#let bind(..layers) = {
  let elements = (track: track, track-end: track-end, turnout: turnout)
  assert.eq(layers.pos(), (), message: layers-to-string() + bind-positional-message())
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
  (..bound, layer: layer-in-set.with(numbers, styles))
}
