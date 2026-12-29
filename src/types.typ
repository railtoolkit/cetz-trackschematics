#import "/src/layers.typ": layers-without-set, place-on-layer
#import "/src/utils/init.typ": cetz, init, resolve-rounded, round-point, track-points-in-frame
#import "/src/utils/track.typ": is-decimal-short-form, is-whole-position, pos-on-track, styles-of-kind, track-id, track-name
#import "/src/utils/turnouts.typ": (
  could-still-match, is-preferred-tracks, normalize-angle, track-legs, turnout-draw-data, turnout-patterns,
  two-preferred-diverging-legs,
)
#import "/src/utils/error.typ": (
  element-to-string, end-without-track-message, no-pattern-message, no-set-message, not-a-symbol-message,
  position-not-whole-message, positional-styles-message, preferred-type-message, too-few-points-message,
  turnout-twice-message, two-preferred-message,
)

// Whether `symbol` is a symbol: a dictionary with default-styles, the styles that it reads
// and their defaults, and draw, the function that draws it. Other entries are allowed, since
// a symbol given to an element is not checked for them; bind checks them for the symbols of
// a set.
#let is-symbol(symbol) = (
  type(symbol) == dictionary
    and type(symbol.at("default-styles", default: none)) == dictionary
    and type(symbol.at("draw", default: none)) == function
)

// Stops with an error if `symbol`, the symbol of the element `element` (such as "track")
// at `point` with the name `name`, is auto, so missing, or is not a symbol
#let check-symbol(element, symbol, point, name) = {
  assert(symbol != auto, message: element-to-string(element, point, name) + no-set-message(element))
  assert(is-symbol(symbol), message: element-to-string(element, point, name) + not-a-symbol-message(symbol))
}

// The styles of an element: the default styles of its symbol, below the styles that the
// user has set for it, below its arguments
#let resolve-styles(ctx, styles, root, defaults: (:)) = {
  let element-fill = ctx.style.at(root, default: (:)).at("fill", default: defaults.at("fill", default: none))
  styles = cetz.styles.resolve(ctx.style, merge: styles, root: root, base: defaults)

  // A fill of auto without a fill for the whole canvas is the color of the stroke of the
  // canvas. A fill of none set for the whole canvas looks the same as no fill, so it gives
  // that color too.
  if element-fill == auto {
    if styles.fill == none and "paint" in ctx.style.stroke {
      styles.fill = ctx.style.stroke.paint
    }
  }

  styles
}

// Positions on a track are anchors of the track, like the anchors of every CeTZ
// element, so they work for tracks in groups too: "track.2" and "group.track.2".
// In the short form a position is a whole number of steps of the grid along the
// track, also on diagonals. A dot separates the parts of a name, so a position with
// decimals needs the long form with a number: (name: "track", anchor: 1.5). Every
// other anchor is left to CeTZ.
//
// Every element can be placed on a position of a track this way, a signal for example.
#let track-anchors(original, name, pts, transform) = anchor => {
  // "track.2" gives the part after the name as an array of the parts between the
  // dots, so "track.1.5" is ("1", "5"). The long form gives the anchor as it is.
  let value = if type(anchor) != array or anchor.len() == 0 {
    anchor
  } else if anchor.len() == 1 {
    anchor.first()
  } else if anchor.all(part => type(part) == str) {
    anchor.join(".")
  } else {
    anchor
  }

  if is-decimal-short-form(value) {
    assert(false, message: position-not-whole-message(value, name))
  }

  let position = if type(value) in (int, float, decimal) {
    value
  } else if is-whole-position(value) {
    float(value)
  } else {
    none
  }

  if position == none {
    return original(anchor)
  }

  // pts are in the frame of the track, an anchor is a point of the canvas
  cetz.util.apply-transform(transform, pos-on-track(pts, name, float(position)))
}

// What a symbol gets of the track `track` with the id `id`, as track-type keeps it, with the
// points `points` in the frame of the symbol (see "Track symbol" in the implementation manual)
#let track-data(id, track, points) = (name: track-name(id), points: points, kind: track.at("kind", default: "main"))

// Adds the legs of a new track with the id `id` to the turnouts that have been placed
// before it.
#let link-track-to-turnouts(ctx, pts, id) = {
  for (index, t) in ctx.trackschematics.turnouts.enumerate() {
    let legs = track-legs(t.center, pts, id)

    if legs.len() > 0 {
      ctx.trackschematics.turnouts.at(index).legs += legs
    }
  }

  ctx
}

#let draw-finished-turnouts(ctx) = {
  for (index, t) in ctx.trackschematics.turnouts.enumerate() {
    // Fewer legs than three is not a turnout (yet)
    if t.legs.len() < 3 {
      continue
    }

    // Look at every turnout once for the legs it has, not again after every later
    // track or turnout. It is looked at again when legs have been added since.
    if t.legs-checked == t.legs.len() {
      continue
    }

    let angles = t.legs.map(leg => leg.first())

    // The tracks of the legs, with their points in the frame of the turnout. The points are
    // moved without cetz: a closure that uses the module is slow to call.
    let tracks = t.legs.map(leg => leg.last()).dedup().map(id => {
      let track = ctx.trackschematics.tracks.at(id)
      let points = track-points-in-frame(track, ctx.transform)
      points = points.map(pt => round-point(pt.zip(t.center).map(((a, b)) => a - b)))
      (id, track-data(id, track, points))
    }).to-dict()

    let turnout = turnout-draw-data(t.legs, tracks, preferred: t.at("preferred", default: auto))

    // A track that is drawn later can still add the missing leg
    if turnout == none and t.strict and not could-still-match(angles) {
      assert(
        false,
        message: element-to-string("turnout", t.center-raw, t.name)
          + no-pattern-message(angles.map(normalize-angle), turnout-patterns.map(pattern => pattern.gaps)),
      )
    }

    if turnout != none {
      let diverging = two-preferred-diverging-legs(turnout)

      if diverging != none {
        assert(
          false,
          message: element-to-string("turnout", t.center-raw, t.name)
            + two-preferred-message(diverging.map(leg => leg.track.name)),
        )
      }

      // The turnout lies on its own layer, also where a track completes it that is moved to
      // another one
      place-on-layer(t.layer, t.at("moved-to", default: none), cetz.draw.scope({
        // It also has the styles of the place where it lies, not those of a sublayer that the
        // track is drawn on
        let style = t.at("style", default: ctx.trackschematics.style)
        if style != none {
          cetz.draw.set-ctx(ctx => {
            ctx.style = style
            ctx
          })
        }
        cetz.draw.set-origin(t.center)
        (t.draw)(turnout, ..t.styles)
      }))
    }

    cetz.draw.set-ctx(ctx => {
      ctx.trackschematics.turnouts.at(index).legs-checked = t.legs.len()
      ctx
    })
  }
}

// A track: the package keeps its model, that is its points, its name with the positions
// and anchors, and the elements at its ends. The draw function of the type-def only draws
// how the track looks (see "Track symbol" in the implementation manual). The layer of the
// type-def is the number of the layer that this goes on (see place-on-layer in layers.typ).
#let track-type(type-def, points, name: none, kind: none, start: none, end: none, ..args) = {
  init()

  assert("name" in type-def.keys())
  assert("default-styles" in type-def.keys())
  assert("draw" in type-def.keys())

  assert(points.len() > 1, message: too-few-points-message(points.len()))

  cetz.draw.get-ctx(ctx => {
    let (ctx, ..pts) = resolve-rounded(ctx, ..points)

    // The styles for the kind of the track: what set-style sets takes precedence over the
    // defaults, the values for its kind replace those for every kind, and the arguments of
    // the track take precedence over all of them. The symbol is given only the styles that it
    // has defaults for, which are those that it reads, without kind.
    let styles = styles-of-kind(resolve-styles(ctx, (:), type-def.name, defaults: type-def.default-styles), kind)
    if args.named() != (:) {
      styles = cetz.styles.resolve(styles, merge: args.named())
    }
    styles = type-def.default-styles.keys().filter(key => key != "kind").map(key => (key, styles.at(key))).to-dict()

    cetz.draw.set-ctx(ctx => {
      let id = track-id(name, ctx.trackschematics.tracks.len())

      // Add the legs of the track to the turnouts that were placed before it
      ctx = link-track-to-turnouts(ctx, pts, id)

      // All tracks are kept by id, with the frame they were drawn in and their kind. Only a
      // track that is not a main track keeps its kind: a field in every track makes a track
      // schematic with many tracks compile slower.
      let track = (transform: ctx.transform, pts: pts, ..if kind != "main" { (kind: kind) })
      ctx.trackschematics.tracks.insert(id, track)

      ctx
    })

    // A line that shows nothing carries the name, so the anchors are those of a line,
    // whatever the draw function draws. Like the track, it counts for the size of the
    // canvas. Hiding a line with hide takes more time.
    if name != none {
      cetz.draw.line(..pts, name: name, stroke: none, fill: none, mark: none)
    }

    let layer = type-def.at("layer", default: layers-without-set.track)
    let drawing = (type-def.draw)((name: name, points: pts, kind: kind), ..styles)
    place-on-layer(layer, ctx.trackschematics.layer, drawing)

    if start != none {
      start(pts.first())
    }

    if end != none {
      end(pts.last())
    }

    // The turnouts that this track completes are drawn now, on their own layer
    cetz.draw.get-ctx(ctx => draw-finished-turnouts(ctx))

    // Positions on the track are anchors of the track
    if name != none {
      cetz.draw.set-ctx(ctx => {
        ctx.nodes.at(name).anchors = track-anchors(ctx.nodes.at(name).anchors, name, pts, ctx.transform)
        ctx
      })
    }
  })
}

#let turnout-type(type-def, point, name: none, strict: true, preferred: auto, ..args) = {
  init()

  assert("name" in type-def.keys())
  assert("default-styles" in type-def.keys())
  assert("draw" in type-def.keys())
  assert(
    args.pos().len() == 0,
    message: element-to-string("turnout", point, name) + positional-styles-message(args.pos()),
  )
  assert(
    is-preferred-tracks(preferred),
    message: element-to-string("turnout", point, name) + preferred-type-message(preferred),
  )

  cetz.draw.get-ctx(ctx => {
    let center-raw = point
    let (ctx, center) = resolve-rounded(ctx, center-raw)

    // The symbol is given only the styles that it has defaults for, which are those that it reads
    let styles = resolve-styles(ctx, args.named(), type-def.name, defaults: type-def.default-styles)
    styles = type-def.default-styles.keys().map(key => (key, styles.at(key))).to-dict()

    // A stroke of auto, given to the turnout, set for turnouts or as the default, stays auto,
    // so that the symbol can take it from the tracks of the legs. CeTZ would take the next
    // style that is set instead.
    let set-for-turnouts = ctx.style.at(type-def.name, default: (:))
    let set-or-default = set-for-turnouts.at("stroke", default: type-def.default-styles.at("stroke", default: none))
    let stroke = args.named().at("stroke", default: set-or-default)
    if stroke == auto and "stroke" in styles {
      styles.stroke = auto
    }

    assert(
      ctx.trackschematics.turnouts.find(t => t.center == center) == none,
      message: element-to-string("turnout", center-raw, name) + turnout-twice-message(),
    )

    if name != none {
      cetz.draw.anchor(name, center)
    } else {
      // Also without a name, () after the turnout is its center
      cetz.draw.set-ctx(ctx => {
        ctx.prev.insert("pt", center)
        ctx
      })
    }

    let legs = ()

    // The legs of the tracks drawn before the turnout
    for (id, track) in ctx.trackschematics.tracks {
      legs += track-legs(center, track-points-in-frame(track, ctx.transform), id)
    }

    // Save turnout so that it can be drawn when its legs are known
    let moved-to = ctx.trackschematics.layer
    cetz.draw.set-ctx(ctx => {
      ctx.trackschematics.turnouts.push(
        (
          center: center,
          styles: styles,
          legs: legs,
          legs-checked: 0,
          strict: strict,
          center-raw: center-raw,
          name: name,
          draw: type-def.draw,
          layer: type-def.at("layer", default: layers-without-set.turnout),
          // Only a turnout that has preferred tracks keeps them, and only one that is moved to
          // another layer keeps that layer and the styles there: a field in every turnout makes
          // a track schematic with many turnouts compile slower
          ..if moved-to != none { (moved-to: moved-to) },
          ..if ctx.trackschematics.style != none { (style: ctx.style) },
          ..if preferred != auto { (preferred: if type(preferred) == str { (preferred,) } else { preferred }) },
        ),
      )

      ctx
    })
  })
  cetz.draw.get-ctx(ctx => draw-finished-turnouts(ctx))
}

// The end of a track of the kind `kind` at `point`: the package finds the track that starts
// or ends there, and the draw function of the type-def draws the end (see "Track end
// symbol" in the implementation manual).
#let end-of-track-type(type-def, point, kind: none, ..args) = {
  init()

  assert("name" in type-def.keys())
  assert("default-styles" in type-def.keys())
  assert("draw" in type-def.keys())

  cetz.draw.get-ctx(ctx => {
    let (ctx, point) = resolve-rounded(ctx, point)

    // The symbol is given only the styles that it has defaults for, which are those that it reads
    let styles = resolve-styles(ctx, args.named(), type-def.name, defaults: type-def.default-styles)
    styles = type-def.default-styles.keys().map(key => (key, styles.at(key))).to-dict()

    // The track, the anchor of the end on it, and the point of the track next to the end.
    // The track drawn last comes first, so that a track that draws its ends finds itself,
    // also where another track starts or ends at the same point.
    let found = none
    for (id, track) in ctx.trackschematics.tracks.pairs().rev() {
      let pts = track-points-in-frame(track, ctx.transform)

      if pts.first() == point {
        found = (id, track, pts, "start", pts.at(1))
        break
      }

      if pts.last() == point {
        found = (id, track, pts, "end", pts.at(-2))
        break
      }
    }

    assert(found != none, message: end-without-track-message())

    let (id, track, pts, anchor, next) = found
    let dir = cetz.vector.angle2(next, point)

    // The points of the track in the frame of the end, moved by -point and turned by -dir
    let (cos, sin) = (calc.cos(dir), calc.sin(dir))
    let points = pts.map(pt => {
      let (x, y, z) = cetz.vector.sub(pt, point)
      round-point((x * cos + y * sin, y * cos - x * sin, z))
    })

    let layer = type-def.at("layer", default: layers-without-set.track-end)
    place-on-layer(layer, ctx.trackschematics.layer, cetz.draw.scope({
      cetz.draw.set-origin(point)
      cetz.draw.rotate(dir)
      (type-def.draw)(
        (kind: kind, anchor: anchor, track: track-data(id, track, points)),
        ..styles,
      )
    }))
  })
}
