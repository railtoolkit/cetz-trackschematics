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

#let element-to-string(element-type, pos, name) = {
  "\nERROR: " + element-type + " at " + to-str(pos) + " "
  if name != none {
    "with name \"" + name + "\""
  }
  "\n"
}
