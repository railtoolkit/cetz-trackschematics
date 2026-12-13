// Reads the code of an example in a manual, so that the tests run the code that the
// manual shows and fail when it changes.

// The example in the file at `path` that defines `let <name> = (`, as (definition:,
// schematic:): the definition up to its closing `)`, and the other lines of the example,
// the track schematic that uses it. In a doc comment, give its `prefix`, which is removed
// with the indentation in front of it. Lines that start with >>> only set up the example
// and are left out.
#let example(path, name, prefix: "") = {
  let lines = read(path).split("\n").map(line => line.trim(at: start)).map(line => {
    if line.starts-with(prefix) { line.slice(prefix.len()) } else if line == prefix.trim() { "" }
  })

  let definition-start = lines.position(line => line == "let " + name + " = (")
  assert(definition-start != none, message: "no example defines " + name + " in " + path)

  let definition-end = definition-start + lines.slice(definition-start).position(line => line == ")")
  let open = definition-start - lines.slice(0, definition-start).rev().position(line => line != none and "```" in line) - 1
  let close = definition-start + lines.slice(definition-start).position(line => line != none and "```" in line)
  let shown(range) = range.map(index => lines.at(index)).filter(line => line != none and not line.starts-with(">>>"))

  (
    definition: shown(range(definition-start, definition-end + 1)).join("\n"),
    schematic: shown(range(open + 1, definition-start) + range(definition-end + 1, close)).join("\n"),
  )
}
