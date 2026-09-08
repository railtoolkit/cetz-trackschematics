#import "/src/lib.typ" as railtoolkit-trackschematics
#import "@preview/cetz:0.5.2"

#set page(width: auto, height: auto) //um bei breiter Infrastruktur nicht wegen einer Seitenbreite beschränkt zu sein

/* #cetz.canvas({
  import railtoolkit-trackschematics.draw: *

  // der buchstabe vor der Numer macht ein Problem in der Benennung der Tracks -> nein ich scheine hier einen FEhler gemacht zu haben

  track((), (e: 6), name: "tr-a1")

  turnout("tr-a1.1")
  track((), (ne: 1), (e: 2), (se: 1), name: "tr-a2")
  turnout(())

  track("tr-a2.3", (e: 1), end: "]")

  //
  track((0,2), (e: 6), name: "tr-b1")

  turnout("tr-b2.1")
  track((), (ne: 1), (e: 2), (se: 1), name: "tr-b2")
  turnout(())

  track("tr-b2.3", (e: 1), end: "]")

  track((0,4), (e: 6), name: "tr-c1")
}) */


#cetz.canvas({
  // Das Package kennenlernen
  import railtoolkit-trackschematics.draw: *

  track((), (e: 6), name: "tr-a1")

  turnout("tr-a1.1")
  track((), (ne: 1), (e: 2), (se: 1), name: "tr-a2")
  turnout(())

  track("tr-a2.3", (e: 1), end: "]")

  //
  track((0, -2), (e: 6), name: "tr-a1")

  turnout("tr-b1.1")
  track((), (ne: 1), (e: 2), (se: 1), name: "tr-b2")
  turnout(())

  track("tr-b2.3", (e: 1), end: "]")
})

#v(2cm)

#cetz.canvas({
  //THEMA: uneindeutige Fehlermeldung bei doppeltem Element
  import railtoolkit-trackschematics.draw: *

  track((), (e: 25), name: "base-track")

  turnout("base-track.1")
  track((), (ne: 1), (e: 2), (se: 1), name: "tr-a2")
  turnout(())

  // turnout((e: 0)) //TODO Error hier bekomme ich einen Fehler. Ich bekomme aber nur unten rechts in VS code einen rote Warnung (0 words [Dateiname]) - unten links bei den errors wird auf typst [ln16, Col 46 verwiesen] - in der Datei turnouts.typ
  //LÖSUNG: ich habe zweimal turnout("base-track.1"). Die Dopplung erzeugt einen Fehler
  // track((), (ne: 1), (e: 2), (se: 1), name: "tr-a2")
  // turnout(())
})


#cetz.canvas({
  //21:25 (Bearbeitungsbeginn)
  //21:30 Seitenbreite fertig eingerichtet
  import railtoolkit-trackschematics.draw: *
  import cetz.draw: *

  // grind environment (ein canvas weiter unten ist es schöner)
  let width = 28
  let height = 4
  for i in range(-1, height + 1) {
    content((-1, i), [#i], anchor: "east", padding: 0.2)
  }
  for i in range(-1, width + 1) {
    content((i, -1), [#i], anchor: "north", padding: 0.2)
  }
  grid(
    (-1, height),
    (width, -1),
    stroke: gray,
    step: 1,
  )

  track((0, 0), (e: 27), name: "tr-1") //hier muss ich explizit die Startkoordinate angeben, sonst wird der track rechts vom Grid angezeigt

  // viel mit copy & paste gearbeitet. Könnte man hier mit einer for-Schleife arbeiten?
  // An dieser Stelle weiß ich nicht bis zu welcher Position der Bahnhof davor geht (danke relativer positionen muss ich das nirgends angeben) -> ich brauche ein Gitternetz
  //
  //
  set-origin("tr-1.start")
  for i in range(4) {
    turnout((e: 2))
    track((), (ne: 1), (e: 2), (se: 1))
    turnout(())
  }

  // 22:56 fertig
})


#cetz.canvas({
  //22:56 (Bearbeitungsbeginn)
  // 23:11 fertig mit Grid verschönerung
  import railtoolkit-trackschematics.draw: *
  import cetz.draw: *

  // grind environment
  // TODO Das Grid mit Koordinaten hätte ich gerne in einer externen funktion, die ich einfach immer wieder aufrufen kann
  let from = (-1, 6)
  let to = (28, -1)
  for i in range(to.at(1), from.at(1) + 1) {
    content((from.at(0), i), [#i], anchor: "east", padding: 0.2)
  }
  for i in range(from.at(0), to.at(0) + 1) {
    content((i, from.at(0)), [#i], anchor: "north", padding: 0.2)
  }
  grid(
    from,
    to,
    stroke: gray,
    step: 1,
  )

  // 22:12 Beginn Infrastruktur

  track((0, 2), (e: 2), name: "track-base") //hier hatte ich kurz "name:" vor dem string vergessen. Ich habe nur einen globalen fehler bekommen. Ich hatte keine Ahnung wo in dem Dokument die Fehlerquelle war.

  // track((0, 2), (e: 2), "track-base")

  turnout("track-base.2", name: "to-1")
  track((), (ne: 2), (e: 6), name: "tr-5")
  track("to-1", (se: 2), (e: 6), name: "tr-1") //GEIL es hat genauso funktioniert wie es mir gedacht habe

  turnout("tr-5.1") //Das ist gemein. Weil tr-5 erst bei x=2 losgeht muss man tr-5.1 angeben. Absolut gesprochen (wenn man auf das Grid guckt), ist es aber tr-5.3 (das war mein erster versuch)
  track((), (e: 7), name: "tr-4")

  turnout("tr-1.1")
  track((), (e: 7), name: "tr-2")

  // TODO man muss immer wissen welche abgebildete Linie zu welchem track gehört, um den Namen zu identifizieren. Es wäre schick, wenn der name beim erstellen der Infrastruktur auf/neben der Linie eingeblendet wird

  // TODO manchmal ist nicht ganz klar wo ein track beginnt (siehe turnout("tr-5.1")). tr-5 könnte zum beispiel auch bei (0,2) losgegangen sein. Wie wäre ein Modus, der beginn und Ende von tracks einblendet? Ah das kann man auch selber machen, indem man ein Endsymbol setzt. Und wenn es von allen tracks gleichzeitig eingeblendet wird ist es auch nichtmehr hilfreich.
  // 23:30 fertig.
})

#cetz.canvas({
  // Umsetzung des letzten Komentars aus dem vorherigen Canvas
  //23:35 Infrastruktur kopiert, start und Ende einfügen
  import railtoolkit-trackschematics.draw: *
  import cetz.draw: *

  let from = (-1, 6)
  let to = (28, -1)
  for i in range(to.at(1), from.at(1) + 1) {
    content((from.at(0), i), [#i], anchor: "east", padding: 0.2)
  }
  for i in range(from.at(0), to.at(0) + 1) {
    content((i, from.at(0)), [#i], anchor: "north", padding: 0.2)
  }
  grid(
    from,
    to,
    stroke: gray,
    step: 1,
  )

  track((0, 2), (e: 2), name: "track-base", start: buffer-stop, end: buffer-stop)

  turnout("track-base.2", name: "to-1")
  track((), (ne: 2), (e: 6), name: "tr-5", start: buffer-stop, end: buffer-stop) // Man sieht den start: buffer-stop nicht (eigentlich ja auch sinnvoll, dass das so ist)
  track("to-1", (se: 2), (e: 6), name: "tr-1", start: buffer-stop, end: buffer-stop) // Man sieht den start: buffer-stop nicht (eigentlich ja auch sinnvoll, dass das so ist)

  turnout("tr-5.1")
  track((), (e: 7), name: "tr-4", start: buffer-stop, end: buffer-stop) //andererseits sieht man hier den start: buffer-stop, obwohl hier auch an derselben position eine Weiche ist

  turnout("tr-1.1")
  track((), (e: 7), name: "tr-2", start: buffer-stop, end: buffer-stop)

  // 23:40 fertig
})

#cetz.canvas({
  //23:40 Beginn mit Infrastruktur
  import railtoolkit-trackschematics.draw: *
  import cetz.draw: *

  let from = (-1, 6)
  let to = (28, -1)
  for i in range(to.at(1), from.at(1) + 1) {
    content((from.at(0), i), [#i], anchor: "east", padding: 0.2)
  }
  for i in range(from.at(0), to.at(0) + 1) {
    content((i, from.at(0)), [#i], anchor: "north", padding: 0.2)
  }
  grid(
    from,
    to,
    stroke: gray,
    step: 1,
  )

  track((0, 0), (e: 10), name: "tr-0") //tr-0, damit y position mit beschriftung übereinstimmt

  track((0, 2), (e: 10), name: "tr-2")

  turnout("tr-2.8", name: "to-1-2") //Idee hinter to-1-2 Turnout 1 nach 2
  track((), (sw: 1), (rel: (y: 1), to: "tr-0.start"), name: "tr-1") // First try! Darüber musste ich aber auch ein bisschen länger nachdenken
  // TODO ich würde irgendwo in der Dokumentation einmal zeigen wie man einen Track von rechts nach links entwickelt. Das macht Sinn, habe ich aber nur geschafft, weil du mir das schonmal im Signal gezeigt hast.
  //

  turnout("tr-1.2", name: "to-1-0") // Mein erster Versuch war "tr-1.5", weil ich mich an dem Koordinatensystem orientiere. Da ich tr-1 von rechts nach links erstellt habe, muss ich von dem rechten Ende aus zählen. Es könnte bei größeren Infrastrukturen unübersichtlich werden bei welchen Tracks man von links und bei welchen von rechts angefangen hat zu entwickeln. Könnte man start und Ende vielleicht verschieden farbig darstellen (als Punkt)?
  track((), (se: "tr-0"))
  turnout(()) //Diese letzten 3 Zeilen sind einfach großartig! Auf diese Art Infrastrukturen zu zeichnen macht richtig Laune. Ich bin begeistert!

  // 24:00 fertig
})
