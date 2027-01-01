#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/tests/util.typ": cetz

// Runs main.typ of an example in docs/examples. An example imports the published packages,
// so these imports are left out, and it runs with this version of the package instead.
#let example(folder) = {
  let source(file) = read("/docs/examples/" + folder + "/" + file)

  // The code of another file of the example takes the place of its import
  let code = source("main.typ").replace(
    regex("import \"([^@\"]+)\": \*"),
    file => source(file.captures.first()).replace(regex("(?m)^#"), ""),
  )

  // The imports name the versions that the package has and uses now
  let package = toml("/typst.toml").package
  let of-package = "@preview/" + package.name + ":" + package.version
  let of-cetz = read("/src/utils/cetz.typ").match(regex("@preview/cetz:[\d.]+")).text
  for import-line in code.matches(regex("import \"([^\"]+)\"")) {
    let path = import-line.captures.first()
    assert(path in (of-package, of-cetz), message: folder + " imports " + path)
  }

  let without-imports = code.split("\n").filter(line => "import \"" not in line).join("\n")
  let names = dictionary(railtoolkit-trackschematics)
  names.insert("railtoolkit-trackschematics", railtoolkit-trackschematics)
  eval(without-imports, mode: "markup", scope: (cetz: cetz, ..names))
}
