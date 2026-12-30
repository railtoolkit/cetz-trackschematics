#import "/src/utils/cetz.typ": cetz
#import "/src/utils/error.typ": negative-position-message, position-beyond-message
#import "/src/utils/points.typ": point-digits, round-point

// The points are rounded, see point-digits, so they are compared with ==. Only whether a
// point is on a line needs a tolerance: a point on a line that is not horizontal,
// vertical or diagonal, (1, 1/3) on the line from (0, 0) to (3, 1) for example, is
// rounded off the line, and so are the ends of the line. Rounding moves each of them by
// up to half a unit of the last digit in x and in y, so the point can be up to √2 units
// away from the line.
#let line-tolerance = 2 * calc.pow(10.0, -point-digits)

#let point-is-on-line(currPoint, point1, point2) = {
  // https://stackoverflow.com/questions/11907947/how-to-check-if-a-point-lies-on-a-line-between-2-other-points

  let (cx, cy) = (currPoint.at(0), currPoint.at(1))
  let (x1, y1, x2, y2) = (point1.at(0), point1.at(1), point2.at(0), point2.at(1))

  // In the box of the segment. Rounding keeps the order of numbers, so a point of the
  // segment is in it, also rounded. This is cheap and comes first: most turnouts are
  // far from most segments.
  if cx < calc.min(x1, x2) or cx > calc.max(x1, x2) or cy < calc.min(y1, y2) or cy > calc.max(y1, y2) {
    return false
  }

  // On the line: cross / length of the segment is the distance of the point from it
  let (dxl, dyl) = (x2 - x1, y2 - y1)
  let cross = (cx - x1) * dyl - (cy - y1) * dxl

  calc.abs(cross) <= line-tolerance * calc.sqrt(dxl * dxl + dyl * dyl)
}

// The text of an anchor that is a position on a track in the short form, "track.2":
// a whole number of steps, also a negative one
#let is-whole-position(value) = type(value) == str and value.match(regex("^-?[0-9]+$")) != none

// The text of a short form anchor with decimals, "track.1.5". It is not a position,
// because a dot separates the parts of a name, and CeTZ would take it as a distance
// along the path, in units of length and not in steps. Such an anchor is rejected.
#let is-decimal-short-form(value) = type(value) == str and value.match(regex("^-?[0-9]*\.[0-9]+$")) != none

// The id of a track is its name. A track without a name gets "unnamed." and a number,
// which no name can look like: CeTZ does not allow a dot in a name.
#let track-id(name, number) = if name == none { "unnamed." + str(number) } else { name }

// The name of the track with the id `id`, none if the track has none
#let track-name(id) = if id.starts-with("unnamed.") { none } else { id }

// What a symbol gets of the track `track` with the id `id`, as track-type keeps it, with the
// points `points` in the frame of the symbol (see "Track symbol" in the implementation manual)
#let track-data(id, track, points) = (name: track-name(id), points: points, kind: track.at("kind", default: "main"))

// Tracks are stored with the transform that was active when they were drawn,
// because translate, scale and rotate groups change the coordinate frame.
// Returns the points of such a track in the frame that is active now, rounded to
// `point-digits`.
#let track-points-in-frame(track, transform) = {
  if track.transform == transform {
    return track.pts
  }

  cetz.util.revert-transform(transform, ..cetz.util.apply-transform(track.transform, ..track.pts)).map(round-point)
}

// The end of a track that lies at `point`, none if no track of `tracks` starts or ends there.
// `tracks` are the tracks by id, as track-type keeps them, and `transform` is that of the frame
// that `point` is in. Returns (angle:, anchor:, track:): the direction in which the track ends,
// its anchor there, "start" or "end", and the track as a symbol gets it, with its points in the
// frame of the end.
//
// The track drawn last comes first, so that a track that draws its ends finds itself, also where
// another track starts or ends at the same point.
#let track-end-at(tracks, point, transform) = {
  for (id, track) in tracks.pairs().rev() {
    let points = track-points-in-frame(track, transform)
    let anchor = if points.first() == point { "start" } else if points.last() == point { "end" }

    if anchor != none {
      let next = if anchor == "start" { points.at(1) } else { points.at(-2) }
      let angle = cetz.vector.angle2(next, point)

      // Moved by -point and turned by -angle
      let (cos, sin) = (calc.cos(angle), calc.sin(angle))
      points = points.map(pt => {
        let (x, y, z) = cetz.vector.sub(pt, point)
        round-point((x * cos + y * sin, y * cos - x * sin, z))
      })

      return (angle: angle, anchor: anchor, track: track-data(id, track, points))
    }
  }
}

// The styles for a track of the kind `kind`, without the entry kind: `styles` are those for
// every kind, and the values under kind for `kind` replace them
#let styles-of-kind(styles, kind) = {
  let kinds = styles.remove("kind", default: (:))
  if kind in kinds { cetz.styles.resolve(styles, merge: kinds.at(kind)) } else { styles }
}

// The styles of a track drawn with the track symbol `symbol` when no styles are given to
// the track: the defaults of `symbol`, replaced by what set-style sets for tracks in
// `style`, the styles of the canvas. Returns (kinds:, other:): the styles of each kind
// that has values of its own under kind, by kind, and the styles of any other kind.
// Symbols of turnouts use them to draw like the tracks.
#let track-styles(style, symbol) = {
  let styles = cetz.styles.resolve(style, root: "track", base: symbol.default-styles)
  let kinds = (:)
  for kind in styles.kind.keys() {
    kinds.insert(kind, styles-of-kind(styles, kind))
  }
  let _ = styles.remove("kind")
  (kinds: kinds, other: styles)
}

// Position `pos` on the track `name`, which is given by its points.
// Takes the points instead of the context, so the caller decides where they come from.
#let pos-on-track(points, name, pos) = {
  let c

  assert(pos >= 0, message: negative-position-message(pos, name))

  let length-sum = 0
  for (index, start) in points.slice(0, -1).enumerate() {
    let end = points.at(index + 1)
    let diff = cetz.vector.sub(end, start)

    let length = {
      if diff.at(0) != 0 {
        calc.abs(diff.at(0))
      } else {
        calc.abs(diff.at(1))
      }
    }

    length-sum += length

    if pos > length-sum {
      continue
    }
    
    let start-pos = length-sum - length
    c = cetz.vector.lerp(start, end, (pos - start-pos) / length)
    break
  }

  assert(c != none, message: position-beyond-message(pos, name, length-sum))
  c
}
