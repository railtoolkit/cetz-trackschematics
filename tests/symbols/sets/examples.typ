// Reads the code of an example in a manual, so that the tests run the code that the
// manual shows and fail when it changes.

// The example in the file at `path` that defines `let <name> = (`, as (definition:,
// schematic:): the definition up to its closing `)`, and the other lines of the example,
// the track schematic that uses it.
#let example(path, name) = {
  let lines = read(path).split("\n").map(line => line.trim(at: start))

  let definition-start = lines.position(line => line == "let " + name + " = (")
  assert(definition-start != none, message: "no example defines " + name + " in " + path)

  let definition-end = definition-start + lines.slice(definition-start).position(line => line == ")")
  let open = definition-start - lines.slice(0, definition-start).rev().position(line => "```" in line) - 1
  let close = definition-start + lines.slice(definition-start).position(line => "```" in line)
  let shown(range) = range.map(index => lines.at(index))

  (
    definition: shown(range(definition-start, definition-end + 1)).join("\n"),
    schematic: shown(range(open + 1, definition-start) + range(definition-end + 1, close)).join("\n"),
  )
}
