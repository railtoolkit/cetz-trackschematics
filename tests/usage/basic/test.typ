// The README shows the picture and the code of this example
/// [ppi: 100]

#set page(width: auto, height: auto, margin: 1em)

#import "/tests/usage/example.typ": example

#example("basic")

#let in-readme = read("/README.md").split("```typ\n").at(1).split("```").first()
#assert(read("/docs/examples/basic/main.typ").ends-with("\n\n" + in-readme))
