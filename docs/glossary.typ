// The terms of the package and of the railway, for the glossary of both manuals (with the
// package glossy). The text marks every use of a term: @leg, @leg:pl in the plural and
// @leg:cap at the start of a sentence. Each manual lists the terms that it uses, by topic,
// with the pages on which they occur.
//
// A term of CeTZ, such as a style or an anchor, or a plain word, such as center, has no
// entry. A description says what the term means, also beyond what the package draws today.
// Where the package uses a term of the railway differently, a sentence that starts with
// _In this package_ says how. A description marks no term itself, so that the glossary does
// not count as a use.

// A place in a manual, given by its label: the manual that has the place links to it, and
// the other manual names it together with the manual that has it
#let in-manual(target, place, manual) = context if query(target).len() > 0 {
  link(target, place)
} else [#place in the #manual]

// The places that define terms: the label of the place, its name and the manual that has
// it. A term is defined in a chapter or a section, in the user manual if both manuals
// define it, and a term of the railway where the element that draws it is documented.
// tidy labels the documentation of an element as element-track().
#let places = (
  directions: (<directions>, ["Directions"], "user manual"),
  positions: (<positions-on-a-track>, ["Positions on a track"], "user manual"),
  drawing-elements: (<drawing-elements>, ["Drawing elements"], "user manual"),
  symbols: (<symbols>, ["Symbols"], "user manual"),
  track: (label("element-track()"), `track()`, "user manual"),
  track-end: (label("element-track-end()"), `track-end()`, "user manual"),
  turnout: (label("element-turnout()"), `turnout()`, "user manual"),
  legs: (<legs>, ["Legs"], "implementation manual"),
  gaps: (<gaps>, ["Gaps"], "implementation manual"),
  roles: (<roles>, ["Roles"], "implementation manual"),
)

// The terms by topic, in the order of the glossary: each topic starts with its general
// term, followed by the terms that build on it. `see` gives the place that defines the
// term, or several places.
#let topics = (
  "Track schematics": (
    "track-schematic": (
      short: "track schematic",
      description: [A simplified drawing of a railway that shows how its tracks are connected and in which order elements such as turnouts and signals lie along them, but not its real geometry: distances and angles are not to scale.],
      see: places.drawing-elements,
    ),
    "element": (
      short: "element",
      description: [A part of the railway that a track schematic shows, such as a track or a turnout, drawn by a function of its own.],
      see: places.drawing-elements,
    ),
    "kind": (
      short: "kind",
      description: [The category of a track or a track end, such as main track or buffer stop, given with its parameter `kind`. A symbol can draw each kind differently. The kinds of a track or a track end come from the set that it is imported from, such as `"main"` and `"secondary"` for tracks and `"buffer-stop"` for track ends in the set `generic`.],
      see: places.drawing-elements,
    ),
    "symbol": (
      short: "symbol",
      description: [How an element looks, given as a dictionary with the function that draws it and the styles that it reads.],
      see: places.symbols,
    ),
    "set": (
      short: "set",
      description: [The symbols of all elements with a common look, chosen with the line that imports the elements.],
      see: places.symbols,
    ),
  ),
  "Coordinates": (
    "direction": (
      short: "direction",
      description: [One of the eight directions in which tracks run: along the axes and diagonally between them, at 45°. The track schematics of the package are thus octilinear, and positions and turnouts rely on that. A coordinate names a direction, such as `east` in `(east: 2)`. A track has the direction in which it is drawn, from its first point to its last, and what is on the track is seen in this direction.],
      see: places.directions,
    ),
    "position": (
      short: "position",
      description: [A point on a track, written like an anchor of CeTZ: the name of the track, a dot and a number, such as `"tr-1.2"`, two steps along the track `tr-1`. Unlike in CeTZ, the number counts steps from the start of the track, not its length. On a 45° diagonal a step goes one unit along each axis, so a position stays on the grid: position 1 of a track from (1, 1) to (2, 2) is (2, 2), not the point at a length of 1 along the line.],
      see: places.positions,
    ),
  ),
  "Tracks": (
    "track": (
      short: "track",
      description: [The way on which trains run, such as track 1 of a station. _In this package_, a track is a line through two or more points, drawn from its first to its last, and it may run on through a turnout or end there. The positions on it count from its start, and it has a kind and track ends of its own. Where tracks meet, they give the turnout its legs: one for a track that ends there, two for one that runs through.],
      see: places.track,
    ),
    "main-track": (
      short: "main track",
      description: [A track for trains in regular service. The set `generic` has the kind `"main"` for it, the default kind of a track, and draws it thicker than a secondary track.],
      see: places.track,
    ),
    "secondary-track": (
      short: "secondary track",
      description: [A track that is not a main track, such as a siding. The set `generic` has the kind `"secondary"` for it.],
      see: places.track,
    ),
    "track-end": (
      short: "track end",
      description: [Where a track ends. _In this package_, every track has two track ends, its start at its first point and its end at its last, also where another track goes on, so the ends of a track, in the plural, include its start. Its kind, such as a buffer stop, says what is drawn there, given with `ends`, `start` and `end` of the track or with `track-end()`; without one, nothing is drawn.],
      see: places.track-end,
    ),
    "buffer-stop": (
      short: "buffer stop",
      description: [The barrier at a track end that stops vehicles. It is the kind `"buffer-stop"` of a track end, the default; in the set `generic` also `"]"` for short.],
      see: places.track-end,
    ),
    "sliding-buffer-stop": (
      short: "sliding buffer stop",
      description: [A buffer stop that slides along the rails when a vehicle runs into it, and so brakes the vehicle. In the set `generic` it is the kind `"sliding-buffer-stop"` of a track end, or `"]--"` for short.],
      see: places.track-end,
    ),
    "dead-end": (
      short: "dead end",
      description: [A track end behind which there is no track. _In this package_, it is one without a buffer stop. In the set `generic` it is the kind `"dead-end"` of a track end.],
      see: places.track-end,
    ),
    "open-end": (
      short: "open end",
      description: [A track end at the edge of the track schematic: the track goes on there, but is not drawn any further. In the set `generic` it is the kind `"open-end"` of a track end, which has no mark.],
      see: places.track-end,
    ),
  ),
  "Turnouts": (
    "turnout": (
      short: "turnout",
      description: [A unit of track where a track divides; in British English also points, in American English a switch, though strictly both name only its part with the movable blades. Slips and diamond crossings are units of their own. _In this package_, all of them are turnouts, because the package finds each of them in the same way, from the legs of the tracks that meet there.],
      see: places.turnout,
    ),
    "simple-turnout": (
      short: "simple turnout",
      description: [A turnout where one track diverges from a straight track to one side.],
      see: places.turnout,
    ),
    "symmetric-turnout": (
      short: "symmetric turnout",
      description: [A turnout whose two tracks diverge to either side by the same angle.],
      see: places.turnout,
    ),
    "three-way-turnout": (
      short: "three-way turnout",
      description: [A turnout where a track diverges to each side of a straight track, so that a train can take one of three ways.],
      see: places.turnout,
    ),
    "slip": (
      short: "slip",
      description: [A diamond crossing with connecting curves, so that a train can also pass from one track to the other: on one side in a single slip, on both sides in a double slip. _In this package_, a slip is a turnout of two tracks that cross, single and double slips alike.],
      see: places.turnout,
    ),
    "diamond-crossing": (
      short: "diamond crossing",
      description: [Two tracks that cross without a connection, so that a train cannot pass from one to the other. _In this package_, it is a turnout too, with the same legs as a slip.],
      see: places.turnout,
    ),
    "gap": (
      short: "gap",
      description: [The angle between two consecutive legs of a turnout when going around its center.],
      see: places.gaps,
    ),
    "short-gap": (
      short: "short gap",
      description: [The smallest gap of a turnout.],
      see: places.gaps,
    ),
  ),
  "Legs": (
    "leg": (
      short: "leg",
      description: [A part of a track extending away from the center of a turnout in one direction.],
      see: places.legs,
    ),
    "through-leg": (
      short: "through leg",
      description: [A leg with another leg opposite it, 180° away.],
      see: places.legs,
    ),
    "diverging-leg": (
      short: "diverging leg",
      description: [A leg without another leg opposite it.],
      see: places.legs,
    ),
    "role": (
      short: "role",
      description: [Whether a leg of a turnout is preferred or alternative.],
      see: places.roles,
    ),
    "preferred-leg": (
      short: "preferred leg",
      description: [The leg to which a turnout is set in its normal position, the one that it has by default.],
      see: places.roles,
    ),
    "alternative-leg": (
      short: "alternative leg",
      description: [A leg to which a turnout can be set instead of its preferred leg.],
      see: places.roles,
    ),
  ),
)

// The sentence that names the places that define a term, one place or several
#let see(term-places) = {
  let term-places = if type(term-places.first()) == array { term-places } else { (term-places,) }
  [See #term-places.map(place => in-manual(..place)).join[ and ].]
}

// The topics, in their order, and the entries as glossy takes them: the topic is the group
// of a term, and its description ends with the places that define it
#let groups = topics.keys()
#let entries = {
  let entries = (:)
  for (group, topic-terms) in topics {
    for (key, term) in topic-terms {
      entries.insert(key, (
        short: term.short,
        group: group,
        description: [#term.description #see(term.see)],
      ))
    }
  }
  entries
}
