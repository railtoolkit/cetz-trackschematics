#set page(width: auto, height: auto, margin: 1em)

#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/tests/util.typ": cetz

#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.draw: *

  track((0, 0), (e: 2), name: "Tr1")
  // main-signal("Tr1.1")
  // main-signal("Tr1.1", reverse-direction: true)
  // main-signal("Tr1.1", side: "left")
  // main-signal("Tr1.1", side: "right", reverse-direction: true)

  track((rel: (0, 1), to: "Tr1.end"), (rel: (0, 1), to: "Tr1.start"), name: "Tr2")

  main-signal("Tr2.1")
  main-signal("Tr2.1", reverse-direction: true)
  main-signal("Tr2.1", side: "left")
  main-signal("Tr2.1", side: "right", reverse-direction: true)

  set-origin((1, 0))
  let c = 0.02
  let stroke-width = 1pt.cm() / 2
  set-style(stroke: 1pt, fill: white)
  cetz.draw.set-style(mark: (scale: .4))

  let h = (0.09 - c / 2) * 2
  let w = 0.35

  cetz.draw.rect((-w / 2, -h / 2 + stroke-width / 2), (w / 2, h / 2 - stroke-width / 2))

  // cetz.draw.scope({
  //   cetz.draw.scale(1.2)
  cetz.draw.line((0, -.15 + c), (0, .15 - c), stroke: white + 2pt)
  cetz.draw.line((0, 0), (.4, .2 - c), stroke: white + 2pt)
  // })

  cetz.draw.line((0, -.15 + c), (0, .15 - c))
  cetz.draw.line((0, 0), (.4, .2 - c), stroke: (dash: (1.5pt,)), mark: (end: ">", fill: black))

  set-origin((0, .15))
  let h = .125 - c
  let w = .3
  cetz.draw.rect((-w / 2, -h / 2), (w / 2, h / 2))

  set-origin((.6, -.05))
  let h = .125 - c
  let w = .3
  cetz.draw.rect((-w / 2, -h / 2), (w / 2, h / 2))
})
