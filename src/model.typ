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
//   /// The marker is a small circle at the given position.
//   ///
//   /// ```examplec
//   /// >>> cetz.canvas({
//   /// >>> import railtoolkit-trackschematics.generic: *
//   /// track((), (east: 3), name: "tr-1")
//   /// marker("tr-1.2")
//   /// >>> })
//   /// ```
//   #let marker(
//     /// Position on the track.
//     /// -> coordinate
//     point,
//
//     /// How to stroke the marker.
//     /// -> auto | stroke
//     stroke: auto,
//   ) = {
//     ...
//   }
//
// The manual builds without a description or a type, so look at the entry in the manual.
// Doc comments are Typst markup: text in angle brackets is a label and does not show.
//
// The manual is built from the documentation in this file with tidy. Documentation is
// written with three slashes, so this header uses two to stay out of it.

#import "/src/types.typ": check-symbol, end-of-track-type, track-type, turnout-type
#import "/src/utils/error.typ": element-to-string

// The kinds of the ends of a track that the model knows, and their short forms
#let end-kinds = ("buffer-stop", "sliding-buffer-stop")
#let end-short-forms = ("]": "buffer-stop", "]--": "sliding-buffer-stop")

/// Draws the end of a track.
///
/// An end is drawn at the start or the end of a track, turned away from the track.
/// If several tracks start or end there, it belongs to the one drawn last.
/// Its kind says what is there.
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
/// A track draws its ends itself, given their kinds with its parameters `ends`, `start` and `end`.
/// An end with arguments of its own is given there as `track-end` with these arguments:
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
///
/// How an end looks is up to its symbol: the one of the set that it is imported from (see the chapter "Symbols"), or the one given with the parameter `symbol`.
///
#let track-end(
  /// Positional coordinate: the start or the end of a track.
  /// -> coordinate
  point,

  /// Kind of the end, in full or by its short form. Can be:
  /// - `"buffer-stop"` or `"]"`: a buffer stop
  /// - `"sliding-buffer-stop"` or `"]--"`: a sliding buffer stop, which brakes a train by sliding along the rails
  /// -> str
  kind: "buffer-stop",

  /// The symbol that draws the end.
  /// With `auto`, the default, the end is drawn with the symbol of the set that it is imported from: after `import railtoolkit-trackschematics.generic: *` with the bracket of `generic` for a buffer stop (see the chapter "Symbols").
  /// Another symbol draws this end in place of it, and the end then takes the styles of that symbol.
  ///
  /// A symbol is a dictionary with `default-styles`, the styles that it reads and their defaults, and `draw`, the function that draws it.
  /// How to write one is described in "Track end symbol" in the implementation manual.
  /// -> auto | dictionary
  symbol: auto,

  /// Styles for the symbol, as named arguments, for example `stroke: red`. They take precedence over `set-style(track-end: ...)`.
  /// A style that the symbol does not have is ignored.
  /// -> any
  ..styles,
) = {
  check-symbol("track end", symbol, point, none)

  assert(
    styles.pos().len() == 0,
    message: element-to-string("track end", point, none)
      + "Only the coordinate is positional, the styles are named arguments, got "
      + repr(styles.pos()),
  )
  // The kind in full, also where it is given by its short form
  let kind = if type(kind) == str { end-short-forms.at(kind, default: kind) } else { kind }
  assert(
    kind in end-kinds,
    message: element-to-string("track end", point, none)
      + "The kind of an end can be "
      + end-kinds.map(repr).join(", ", last: " or ")
      + ", or a short form of one ("
      + end-short-forms.keys().map(repr).join(", ")
      + "), got "
      + repr(kind),
  )

  let type-def = (name: "track-end", default-styles: symbol.default-styles, draw: symbol.draw)
  end-of-track-type(type-def, point, kind: kind, ..styles)
}

/// Draws a track
///
///
/// ```examplec
/// >>> cetz.canvas({
/// >>> import railtoolkit-trackschematics.generic: *
/// track((), (east: 3), (north-east: 2), (east: 4))
/// >>> })
/// ```
///
/// How a track looks is up to its symbol: the one of the set that it is imported from (see the chapter "Symbols"), or the one given with the parameter `symbol`.
///
#let track(
  /// Two or more coordinates of the track, as positional arguments.
  /// Named arguments that are not parameters of `track` are styles for its symbol, for example `stroke: red`. They take precedence over `set-style(track: ...)`.
  /// A style that the symbol does not have is ignored.
  /// -> coordinate
  ..points,

  /// Kind of track. Can be either `"main"` or `"secondary"`.
  ///
  /// ```examplec
  /// >>> cetz.canvas({
  /// >>> import railtoolkit-trackschematics.generic: *
  /// track((), (east: 7))
  /// >>> })
  /// ```
  ///
  /// ```examplec
  /// >>> cetz.canvas({
  /// >>> import railtoolkit-trackschematics.generic: *
  /// track((), (east: 7), kind: "secondary")
  /// >>> })
  /// ```
  ///
  /// -> str
  kind: "main",

  /// Anchor name.
  /// -> none | str
  name: none,

  /// The symbol that draws the track.
  /// With `auto`, the default, the track is drawn with the symbol of the set that it is imported from: after `import railtoolkit-trackschematics.generic: *` with the line of `generic` (see the chapter "Symbols").
  /// Another symbol draws this track in place of it, and the track then takes the styles of that symbol.
  ///
  /// ```examplec
  /// >>> cetz.canvas({
  /// >>> import railtoolkit-trackschematics.generic: *
  /// >>> import cetz.draw: line
  /// // symbol: auto, the line of generic
  /// track((0, 0), (east: 4))
  ///
  /// // A symbol that draws a dashed line
  /// let dashed = (
  ///   default-styles: (stroke: (thickness: 1pt, dash: "dashed")),
  ///   draw: (track, ..styles) => {
  ///     line(..track.points, ..styles)
  ///   },
  /// )
  /// track((0, -1), (east: 4), symbol: dashed)
  /// >>> })
  /// ```
  ///
  /// A symbol is a dictionary with `default-styles`, the styles that it reads and their defaults, and `draw`, the function that draws it.
  /// How to write one is described in "Track symbol" in the implementation manual.
  /// -> auto | dictionary
  symbol: auto,

  /// The ends of the track, at its first and its last point: given by their kind, such as `"buffer-stop"`, or as `track-end` with arguments of its own (see `track-end`).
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

  /// The end at the first point of the track, like `ends`.
  /// With `auto`, the default, it is the value of `ends`.
  /// -> auto | none | str | function
  start: auto,

  /// Like `start`, at the last point of the track.
  /// -> auto | none | str | function
  end: auto,

  // The symbol that draws the ends given by their kind. A set binds its own (see "Sets of
  // symbols" in the implementation manual); the user manual leaves this parameter out.
  _end-symbol: auto,
) = {
  check-symbol("track", symbol, points.pos(), name)

  // The element at one end of the track, from the value of the parameter `ends`, `start` or
  // `end` (`which`): a function, an end of a kind or of the short form of one, or none. The
  // track checks the kind itself, so that an error names the track.
  let end-element(element, which) = if type(element) == str {
    assert(
      end-short-forms.at(element, default: element) in end-kinds,
      message: element-to-string("track", points.pos(), name)
        + "The "
        + which
        + " of a track can be a kind of end ("
        + end-kinds.map(repr).join(", ")
        + "), a short form of one ("
        + end-short-forms.keys().map(repr).join(", ")
        + ") or an element, got "
        + repr(element),
    )

    point => track-end(point, kind: element, symbol: _end-symbol)
  } else if type(element) == function {
    element
  }

  let type-def = (name: "track", default-styles: symbol.default-styles, draw: symbol.draw)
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


/// Draws a turnout where tracks meet.
///
/// A turnout is placed at a point, and the tracks that meet there are its legs:
/// a track that ends or starts there gives one leg, a track that runs through or bends there gives two.
/// Two tracks on top of each other count twice.
/// The tracks can be drawn before or after the turnout, in any order.
///
/// The legs have to form one of four layouts, turned in steps of 45°:
///
/// - simple turnout: a straight track and a leg that diverges at 45°
/// - symmetric turnout: two legs that diverge at 45° to either side
/// - three-way turnout: a straight track and a leg that diverges at 45° to each side
/// - slip: two straight tracks that cross at 45°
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
/// The turnout is drawn as soon as its legs form one of the layouts: when it is placed, or after the track that completes the layout.
/// So it lies on top of its tracks.
/// If a later track adds a leg, the turnout is drawn again, so a three-way turnout may first be drawn as a simple turnout.
/// Other tracks that are drawn later lie on top of it.
///
/// A turnout sees the tracks of its own group and the tracks drawn before the group, but not the tracks of other groups.
/// So a turnout outside a group misses the legs of the tracks inside it.
///
/// How a turnout looks is up to its symbol: the one of the set that it is imported from (see the chapter "Symbols"), or the one given with the parameter `symbol`.
///
#let turnout(
  /// Positional coordinate to draw the turnout.
  /// -> coordinate
  point,

  /// Anchor name.
  /// -> none | str
  name: none,

  /// Raise an error if the legs of the turnout form none of the layouts and no track that is drawn later can still add a missing leg.
  /// With `false` such a turnout is left out without a message.
  /// A turnout with fewer than three legs is never an error, it is just not drawn.
  /// -> bool
  strict: true,

  /// The track or tracks whose legs are preferred, by name.
  /// The two legs on either side of a short gap are a preferred and an alternative leg, which a symbol can tell apart (see "Turnout symbol" in the implementation manual).
  /// The preferred one is the leg of a track named here, if exactly one of the two is.
  /// Otherwise it is the leg that runs straight through the turnout, and if both or neither do, the leg of the track that was drawn first.
  /// A turnout is normally set to one leg, so in a three-way turnout name the track of only one of the two diverging legs: naming both is an error.
  /// -> auto | str | array
  preferred: auto,

  /// The symbol that draws the turnout.
  /// With `auto`, the default, the turnout is drawn with the symbol of the set that it is imported from: after `import railtoolkit-trackschematics.generic: *` with the triangle of `generic` (see the chapter "Symbols").
  /// Another symbol draws this turnout in place of it, and the turnout then takes the styles of that symbol.
  ///
  /// ```examplec
  /// >>> cetz.canvas({
  /// >>> import railtoolkit-trackschematics.generic: *
  /// >>> import cetz.draw: circle
  /// // symbol: auto, the triangle of generic
  /// track((0, 0), (east: 3), name: "tr-1")
  /// turnout("tr-1.1")
  /// track((), (north-east: 1), (east: 1))
  ///
  /// // A symbol that draws a dot
  /// let dot = (
  ///   default-styles: (fill: auto),
  ///   draw: (turnout, ..styles) => {
  ///     circle((0, 0), radius: .2, ..styles)
  ///   },
  /// )
  /// track((4, 0), (east: 3), name: "tr-2")
  /// turnout("tr-2.1", symbol: dot)
  /// track((), (north-east: 1), (east: 1))
  /// >>> })
  /// ```
  ///
  /// A symbol is a dictionary with `default-styles`, the styles that it reads and their defaults, and `draw`, the function that draws it.
  /// How to write one is described in "Draw function" in the implementation manual.
  /// -> auto | dictionary
  symbol: auto,

  /// Styles for the symbol, as named arguments, for example `fill: red`. They take precedence over `set-style(turnout: ...)`.
  /// A style that the symbol does not have is ignored.
  /// -> any
  ..styles,
) = {
  check-symbol("turnout", symbol, point, name)

  let type-def = (name: "turnout", default-styles: symbol.default-styles, draw: symbol.draw)
  turnout-type(type-def, point, name: name, strict: strict, preferred: preferred, ..styles)
}

// The element `element` with the symbol `symbol` bound to it, as a set gives it to a track
// schematic. It draws with `symbol` when its parameter symbol is not given or is auto, and a
// symbol given to it takes the place of `symbol`. Further symbols are bound the same way to
// the parameters that they are named after, such as the symbol of the ends of a track:
// bind(track, line, _end-symbol: bracket).
#let bind(element, symbol, ..symbols) = {
  assert.eq(
    symbols.pos(),
    (),
    message: "bind takes the symbol of the element, and further symbols by the name of their parameter",
  )
  let symbols = (symbol: symbol, ..symbols.named())

  (..args) => {
    let named = args.named()

    for (parameter, symbol) in symbols {
      if named.at(parameter, default: auto) == auto {
        named.insert(parameter, symbol)
      }
    }

    element(..args.pos(), ..named)
  }
}
