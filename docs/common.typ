#import "@preview/tidy:0.4.3"
#import "@preview/cetz:0.5.2"
#import "@preview/gentle-clues:1.3.3": warning as clues-warning
#import "@preview/glossy:0.9.2": init-glossary, glossary as glossy-glossary

#import "/src/lib.typ" as railtoolkit-trackschematics
#import "glossary.typ": entries, groups

// What the manual and the implementation manual have in common

#let package = toml("/typst.toml").package

// The settings of a document: its metadata, the footer, the numbering of the headings, the
// look of the headings and of the terms, and the glossary. Use it as
// `#show: setup.with(title: [...])`.
#let setup(title: none, body) = {
  set document(
    title: title,
    author: package.authors,
    description: package.description,
    keywords: package.keywords,
  )

  // The footer has the name and version of the package and the page number, except on the title page
  set page(numbering: "1", footer: context {
    if counter(page).get().first() > 1 {
      set text(size: 0.85em, fill: luma(100))
      grid(
        columns: (1fr, auto),
        [#package.name #package.version], counter(page).display(),
      )
    }
  })

  // Chapters and sections are numbered. Deeper headings, such as the parameters of an element,
  // and headings left out of the table of contents, such as its title, are not.
  show heading.where(level: 1, outlined: true): set heading(numbering: "1.1")
  show heading.where(level: 2, outlined: true): set heading(numbering: "1.1")

  // Every chapter starts on a new page. The title of the table of contents is not a chapter.
  show heading.where(level: 1, outlined: true): it => {
    pagebreak(weak: true)
    it
  }

  // In a definition list, the description follows its term after a space, and its further
  // lines are indented
  set terms(separator: [ ], hanging-indent: 1.2em)

  // Typst sets the term of a definition list as strong. Here it gets a light box like the
  // types of the elements instead, so that it does not look like a heading.
  show terms: it => {
    show strong: term => box(fill: luma(235), inset: (x: 3pt), outset: (y: 3pt), radius: 2pt, term.body)
    it
  }

  // A function in the text, written with parentheses as in `layer()`, has the same color as in
  // the examples. Typst makes raw text smaller, here twice, so the size is set back once.
  show raw.where(block: false, lang: none): it => {
    if it.text.contains(regex("^[a-z][\w.-]*\(.*\)$")) {
      text(size: 1.25em, raw(it.text, lang: "typc"))
    } else {
      it
    }
  }

  // A reference to a chapter or section, written as @layers, is its title in quotes as a link
  show ref.where(form: "normal"): it => {
    if it.element != none and it.element.func() == heading {
      link(it.target)["#it.element.body"]
    } else {
      it
    }
  }

  // A term of the glossary, written as @leg, links to its entry
  show: init-glossary.with(entries, term-links: true)

  body
}

// How the glossary of a manual looks: the manual writes the chapter and its introduction,
// each topic has a heading outside the table of contents, and every entry is a term of a
// definition list. The pages on which the term occurs stand together at the right, at
// least 1em after the description. If they do not fit there, the box of 1em starts the
// next line, so that the space to the right of it is kept.
#let glossary-theme = (
  section: (title, body) => body,
  group: (name, index, total, body) => {
    heading(level: 2, numbering: none, outlined: false, name)
    body
  },
  entry: (entry, index, total) => terms.item(
    [#(upper(entry.short.first()) + entry.short.slice(1))#entry.label],
    [#entry.description #box(width: 1em)#h(1fr)#sym.wj#box(entry.pages.join(", "))],
  ),
)

// The glossary of a manual, with the terms that it uses: by topic in the order of
// glossary.typ, and within a topic in the order written there
#let glossary = glossy-glossary.with(
  title: "Glossary",
  theme: glossary-theme,
  groups: groups,
  sort: false,
)

#let wrap-code(code) = {
  let c = (">>> cetz.canvas({ import railtoolkit-trackschematics.generic: *; import cetz.draw: *\n", code, "\n>>> })")
  c.fold(raw(""), (acc, code) => if type(code) == str { raw(acc.text + code) } else { raw(acc.text + code.text) })
}

// A box for what goes wrong without an error message
#let warning = clues-warning.with(body-color: rgb("#fdf6e3"), content-inset: .8em)

// An example does not break across pages. options go to the layout of tidy, for example
// dir: ttb puts a long example above its picture.
#let example(code, ..options) = block(breakable: false, tidy.show-example.show-example(
  wrap-code(code),
  scope: (
    cetz: cetz,
    railtoolkit-trackschematics: railtoolkit-trackschematics,
  ),
  mode: "code",
  code-block: block.with(radius: 3pt, stroke: .5pt + luma(200)),
  preview-block: block.with(radius: 3pt, fill: rgb("#e4e5ea")),
  ..options,
))
