// What this file is for
//
// error.typ builds the texts of all error messages, so that the package says the same thing
// the same way, and an error that two files can raise is written once. Before writing a
// message, look in the part of its topic below. The file imports nothing, so every file of
// the package can import it without a cycle, and its functions take plain values: where a
// message needs a table of the package, the caller gives the values (no-pattern-message gets
// the turnout patterns as a list). A check stays where it is and takes its message from
// here: assert(condition, message: ...).
//
// The names tell what a function gives:
//
//   <what>-to-string   a value as text, to build into a message
//   <what>-message     a whole message about one rule that a value breaks
//
// The file has three parts: values as text, the start of a message that says what it is
// about, and the messages by topic, ordered as a user meets them. A message for a new topic
// gets a part of its own at the end, and keeps the wording of its neighbors: it says what can
// be, and then what it got.

// Values as text

// A value as text, as it is written, like ("a", 45deg): for arrays, dictionaries, strings,
// numbers, angles, booleans and none. A length is shown as <length>, and any other value gives
// none.
#let to-str(value) = {
  if type(value) == array {
    let f = value.fold("", (x, v) => x + to-str(v) + ", ")

    if f.len() > 0 { f = f.slice(0, -2) }

    return "(" + f + ")"
  }

  if type(value) == dictionary {
    let f = ""

    f = for e in value {
      e.at(0) + ": " + to-str(e.at(1)) + ", "
    }

    if f.len() > 0 { f = f.slice(0, -2) }

    return "(" + f + ")"
  }

  if type(value) == angle {
    return str(value.deg()) + "deg"
  }

  if type(value) == int or type(value) == float {
    return str(value)
  }

  if type(value) == str {
    return "\"" + value + "\""
  }

  if value == none {
    return "none"
  }

  if type(value) == ratio {
    return str(value / 1%) + "%"
  }

  if type(value) == length {
    return "<length>"
  }

  if type(value) == bool {
    return if value { "true" } else { "false" }
  }
}

// A list of angles as text, like "0°, 45°, 180°"
#let degrees(list) = list.map(a => str(calc.round(a.deg(), digits: 1)) + "°").join(", ")

// Kinds, each by its name with its label, and their short forms, as text, like
// "\"main\" (main track) or \"secondary\" (secondary track)", followed by
// ", or a short form of one (\"]\", \"]--\")" if there are short forms
#let kinds-to-string(kinds, short-forms: (:)) = {
  kinds.pairs().map(((kind, label)) => repr(kind) + " (" + label + ")").join(", ", last: " or ")
  if short-forms.len() > 0 {
    ", or a short form of one (" + short-forms.keys().map(repr).join(", ") + ")"
  }
}

// The start of a message: what it is about

// The start of a message about the element of the type `element-type` (such as "track") at
// the position `pos` with the name `name`
#let element-to-string(element-type, pos, name) = {
  "\nERROR: " + element-type + " at " + to-str(pos) + " "
  if name != none {
    "with name \"" + name + "\""
  }
  "\n"
}

// The start of a message of symbol-set about the symbol for the element `element`
#let symbol-to-string(element) = "\nERROR: symbol-set, symbol for " + element + "\n"

// The start of a message of symbol-set about the layers of a set
#let layers-to-string() = "\nERROR: symbol-set, layers\n"

// The start of a message about the layer given to layer
#let layer-to-string() = "\nERROR: layer\n"

// Messages by topic

// Elements

#let no-set-message(element) = (
  "This "
    + element
    + " belongs to no set of symbols and has no symbol of its own. Import the elements from a set, for example with import railtoolkit-trackschematics.generic: *, or give the "
    + element
    + " a symbol."
)

#let positional-styles-message(positional) = (
  "Only the coordinate is positional, the styles are named arguments, got " + repr(positional)
)

// A symbol, for a value that is not one and for the rules that symbol-set checks for the
// symbols of a set (see "Symbols" in the implementation manual), in the order of the checks

#let not-a-symbol-message(value) = (
  "A symbol is a dictionary with default-styles, the styles that it reads and their defaults, and draw, the function that draws it, got "
    + repr(value)
)

#let entry-message(entries, entry) = (
  "An entry of this symbol can be " + entries.map(repr).join(", ", last: " or ") + ", got " + repr(entry)
)

#let kinds-type-message(kinds) = (
  "The kinds are a dictionary of each kind with its label, such as (main: \"main track\"), got " + repr(kinds)
)

#let default-kind-message(default-kind, kinds) = (
  "The kinds must include "
    + repr(default-kind)
    + ", the default, got "
    + kinds.keys().map(repr).join(", ", default: "none")
)

#let short-forms-type-message(short-forms) = (
  "The short forms are a dictionary of each short form with the kind that it stands for, such as (\"]\": \"buffer-stop\"), got "
    + repr(short-forms)
)

#let short-form-is-kind-message(short-form) = "The short form " + repr(short-form) + " is also the name of a kind"

#let short-form-kind-message(short-form, kinds, kind) = (
  "The short form "
    + repr(short-form)
    + " has to stand for one of the kinds "
    + kinds-to-string(kinds)
    + ", got "
    + repr(kind)
)

#let style-kind-type-message(styles) = (
  "The style kind is a dictionary of the styles for each kind, such as (main: (stroke: 2pt)), got " + repr(styles)
)

#let style-kind-unknown-message(kind, kinds) = (
  "The style kind has styles for " + repr(kind) + ", which is none of the kinds " + kinds-to-string(kinds)
)

// Layers, for the layers of a set and the elements on them, in the order in which symbol-set
// checks them, and then for the name and the drawing that layer is given

#let symbol-set-positional-message() = (
  "symbol-set takes the layers of the set by name, each with the symbols of its elements, such as tracks: (track: line)"
)

#let layers-missing-message(base, missing) = (
  "The layers must include "
    + base.map(repr).join(", ", last: " and ")
    + ", missing "
    + missing.map(repr).join(", ", last: " and ")
)

#let layers-order-message(base, layers) = (
  "The layers "
    + base.map(repr).join(", ", last: " and ")
    + " must be in this order, and "
    + repr(base.first())
    + " the first, got "
    + to-str(layers)
)

#let layer-dot-message(layer) = "The name of a layer has no dot, got " + repr(layer)

#let layer-entries-message(layer, entries) = (
  "The layer "
    + repr(layer)
    + " is none, a dictionary of the elements on it with their symbols, such as (track: line), or one of its sublayers with their styles, such as (new: (stroke: red)), got "
    + repr(entries)
)

#let layer-element-message(layer, elements, element) = (
  "The elements on the layer "
    + repr(layer)
    + " can be "
    + elements.map(repr).join(", ", last: " and ")
    + ", got "
    + repr(element)
)

#let sublayer-styles-message(layer, sublayer, styles) = (
  "A sublayer is given with its styles, such as (stroke: red), or (:) for none, got "
    + repr(styles)
    + " for "
    + repr(sublayer)
    + " of the layer "
    + repr(layer)
)

#let element-twice-message(element, layers) = (
  "An element lies on one layer, got " + repr(element) + " on " + layers.map(repr).join(" and ")
)

#let layer-name-message(name) = "A layer is given by its name, such as \"background\", got " + repr(name)

#let layer-body-message(body) = (
  "What goes on a layer is something to draw, such as rect((0, 0), (1, 1)) or content((0, 0), [text]), got " + repr(body)
)

#let unknown-layer-message(names, name) = (
  "The layer can be " + names.map(repr).join(", ", last: " or ") + ", got " + repr(name)
)

// Kinds of tracks and ends, for the kind of an element of type `what` ("track" or "end") and
// for the kind of an end that a track is given

#let kind-message(what, kinds, kind, short-forms: (:)) = (
  "The kind of this "
    + what
    + " can be "
    + kinds-to-string(kinds, short-forms: short-forms)
    + ", got "
    + repr(kind)
)

#let end-element-message(which, kinds, short-forms, element) = (
  "The "
    + which
    + " of a track can be an element or a kind of end: "
    + kinds-to-string(kinds, short-forms: short-forms)
    + ", got "
    + repr(element)
)

// Tracks

#let too-few-points-message(count) = "track expects at least two points, got " + str(count)

#let end-without-track-message() = "A track end needs a track that starts or ends at its point."

// Positions on a track, given by the position `pos` or the text `value`, and the name `name`
// of the track

#let position-not-whole-message(value, name) = (
  "\""
    + value
    + "\" is not a position on track \""
    + name
    + "\". "
    + "In the short form a position is a whole number, because a dot separates the parts of a name. "
    + "For a position with decimals use the long form with a number: (name: \""
    + name
    + "\", anchor: "
    + value
    + "), or (name: \"<group>\", anchor: (\""
    + name
    + "\", "
    + value
    + ")) for a track in a group."
)

// The start of a message that there is no position `pos` on the track `name`
#let no-position-to-string(pos, name) = "There is no position \"" + str(pos) + "\" on track \"" + name + "\""

#let negative-position-message(pos, name) = no-position-to-string(pos, name) + ". \nSelect a positive position."

#let position-beyond-message(pos, name, length) = (
  no-position-to-string(pos, name)
    + " with a length of "
    + str(length)
    + ". \n"
    + "Select a position between 0 and "
    + str(length)
    + "."
)

// Coordinates

#let no-intersection-message(track, direction) = (
  "Could not find intersection with " + track + " in direction " + direction
)

// Turnouts

#let preferred-type-message(preferred) = (
  "The parameter preferred has to be auto, the name of a track or a list of names, got " + repr(preferred)
)

// For strict, given to the turnout or set with set-style
#let strict-type-message(strict) = (
  "The parameter strict has to be auto, true or false, also in set-style, got " + repr(strict)
)

#let turnout-twice-message() = (
  "A turnout was already placed at this position. Only one turnout per position is allowed."
)

// For the legs of a turnout that fit no pattern: their angles in [0°, 360°), which the message
// gives from 0° up, and the angles between neighboring legs of each pattern
#let no-pattern-message(leg-angles, patterns) = (
  "No turnout fits its legs at "
    + degrees(leg-angles.sorted())
    + ".\nGoing around the turnout, the angles between neighboring legs have to be one of these, starting at any leg and in either direction:\n"
    + patterns.map(gaps => "  " + degrees(gaps)).join("\n")
    + "\nA track that ends or starts at the turnout gives one leg, a track that runs through or bends at it gives two. Two tracks on top of each other count twice."
)

// For the names of the tracks of both diverging legs of a three-way turnout in preferred, one
// name for each leg. The message names a track once, also if it has both legs.
#let two-preferred-message(names) = (
  "preferred names the tracks of both diverging legs: "
    + to-str(names.dedup())
    + ". A turnout has only one normal position, so name the track of only one of them."
)
