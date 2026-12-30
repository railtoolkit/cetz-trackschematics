// Every file in src has one role. It uses only files of the roles in `uses` and those for
// every role.
#let roles = (
  exports: (files: "lib", uses: ("sets",)),
  sets: (files: "(sets|symbols/[^/]+/set)", uses: ("sets", "elements", "symbols", "canvas")),
  elements: (files: "elements", uses: ("canvas", "calculations")),
  canvas: (files: "(canvas|types|layers)", uses: ("canvas", "calculations")),
  symbols: (files: "symbols/[^/]+/(track|track-end|turnout)", uses: ("symbols", "calculations")),
  calculations: (files: "utils/(directions|points|track|turnouts)", uses: ("calculations",)),
  for-every-role: (files: "utils/(cetz|error)", uses: ()),
)

#let role-of(file) = {
  let found = roles.pairs().filter(((_, role)) => file.match(regex("^/src/" + role.files + "\.typ$")) != none)
  assert.eq(found.len(), 1, message: file + " needs exactly one role")
  found.first().first()
}

// The code of a file, without comments
#let code(file) = read(file).split("\n").filter(line => not line.trim().starts-with("//")).join("\n")

// The files that a file imports, without packages
#let imports(file) = {
  let folder = file.split("/").slice(0, -1).join("/")
  code(file)
    .matches(regex("import \"([^\"]+)\""))
    .map(match => match.captures.first())
    .filter(path => not path.starts-with("@"))
    .map(path => if path.starts-with("/") { path } else { folder + "/" + path })
}

// All files, found by their imports from lib.typ on, so that a new file is checked too
#let files = ("/src/lib.typ",)
#{
  let index = 0
  while index < files.len() {
    files += imports(files.at(index)).dedup().filter(file => file not in files)
    index += 1
  }
}
#assert(files.len() > 15, message: repr(files))

#for file in files {
  let role = role-of(file)

  for used in imports(file) {
    assert(
      role-of(used) in roles.at(role).uses + ("for-every-role",),
      message: file + " (" + role + ") must not import " + used + " (" + role-of(used) + ")",
    )
  }

  // Calculations work without the canvas
  if role in ("calculations", "for-every-role") {
    let found = code(file).match(regex("\bctx\b|cetz\.draw\b"))
    assert.eq(found, none, message: file + " (" + role + ") must not use the canvas")
  }

  // The logic of the turnout is not for symbols: they get its results as data
  if role == "symbols" {
    assert("/src/utils/turnouts.typ" not in imports(file), message: file + " must not import turnouts.typ")
  }

  // The version of CeTZ is given once
  if file != "/src/utils/cetz.typ" {
    assert("@preview" not in code(file), message: file + " must not import a package")
  }
}
