#import "/src/symbols/open-turnout/turnout.typ": branch-line, connection, connection-length, connection-offset
#import "/tests/util.typ": cetz

// The connection of an alternative leg in the open turnout, and the line that it runs
// beside. The connection joins the leg at the given distance from the line, runs beside
// the line towards the other side of the turnout, and every piece is on the 45° grid. The
// points are not rounded like the points of the package, so the test compares lengths and
// directions with float-eq.

#import cetz.util: float-eq
#import cetz.vector: dot, sub

#let direction(angle) = (calc.cos(angle), calc.sin(angle))
// The distance of the point p from the line through the center in the direction u, positive
// on the counterclockwise side
#let side(u, p) = u.at(0) * p.at(1) - u.at(1) * p.at(0)

#let on-grid(vector) = {
  let steps = calc.atan2(vector.at(0), vector.at(1)).deg() / 45
  float-eq(steps, calc.round(steps))
}

// Without a turn: the leg leaves the line at 45° or 90°, counterclockwise or clockwise, as
// in a simple and in a symmetric turnout, at one offset or two, turned to every direction
// of the grid
#for (along, alternative) in ((0, 45), (0, -45), (0, 90), (0, -90)) {
  for offset in (connection-offset, 2 * connection-offset) {
    for turn in range(0, 360, step: 45) {
      let (along, alternative) = ((along + turn) * 1deg, (alternative + turn) * 1deg)
      let line = (along: along, offset: offset, turn: none)
      let (distance, points) = connection(alternative, line)
      let message = repr((line, alternative, points))
      assert.eq(points.len(), 2, message: message)
      let (start, point) = points

      // The point is on the leg, in front of the center, at the distance
      assert(float-eq(side(direction(alternative), point), 0), message: message)
      assert(float-eq(dot(direction(alternative), point), distance), message: message)

      // and at the offset from the line
      assert(float-eq(calc.abs(side(direction(along), point)), offset), message: message)

      // The connection runs parallel to the line, towards the other side of the turnout,
      // for its length
      let run = sub(point, start)
      assert(float-eq(side(direction(along), run), 0), message: message)
      assert(float-eq(dot(direction(along), run), connection-length), message: message)

      assert(on-grid(point) and on-grid(run), message: message)
    }
  }
}

// With a turn: the leg runs straight through the center and the preferred leg leaves it at
// 45° or 90°, counterclockwise or clockwise, turned to every direction of the grid
#for preferred in (45, -45, 90, -90) {
  for turn in range(0, 360, step: 45) {
    let (alternative, preferred) = (turn * 1deg, (preferred + turn) * 1deg)
    let line = (along: alternative, offset: connection-offset, turn: preferred)
    let (distance, points) = connection(alternative, line)
    let message = repr((line, points))
    assert.eq(points.len(), 3, message: message)
    let (start, corner, point) = points

    // The point is on the leg, in front of the center, at the distance and at the offset
    // from the line of the preferred leg
    assert(float-eq(side(direction(alternative), point), 0), message: message)
    assert(float-eq(dot(direction(alternative), point), distance), message: message)
    assert(float-eq(calc.abs(side(direction(preferred), point)), connection-offset), message: message)

    // The connection turns there parallel to the preferred leg, which it runs beside
    let turned = sub(point, corner)
    assert(float-eq(side(direction(preferred), turned), 0), message: message)
    assert(dot(direction(preferred), turned) > 0, message: message)

    // Before, it runs beside the line of the leg at the offset, on the side away from the
    // preferred leg, towards the other side of the turnout, for its length
    let run = sub(corner, start)
    assert(float-eq(side(direction(alternative), run), 0), message: message)
    assert(float-eq(dot(direction(alternative), run), connection-length), message: message)
    let away = side(direction(alternative), corner)
    assert(float-eq(calc.abs(away), connection-offset), message: message)
    assert(away * side(direction(alternative), direction(preferred)) < 0, message: message)

    assert(on-grid(point) and on-grid(turned) and on-grid(run), message: message)
  }
}

// The simple turnout, in numbers: with the through leg preferred, the connection joins the
// leg at 45° at (0.15, 0.15) and starts 0.5 before that point on the line y = 0.15
#let (start, point) = connection(45deg, (along: 0deg, offset: 0.15, turn: none)).points
#assert(float-eq(start.at(0), -0.35) and float-eq(start.at(1), 0.15))
#assert(float-eq(point.at(0), 0.15) and float-eq(point.at(1), 0.15))

// With the diverging leg preferred, the connection joins the leg at 0° 0.15 away from the
// leg at 45°, after it has turned from the line y = -0.15
#let (start, corner, point) = connection(0deg, (along: 0deg, offset: 0.15, turn: 45deg)).points
#let distance = 0.15 * calc.sqrt(2)
#assert(float-eq(point.at(0), distance) and float-eq(point.at(1), 0))
#assert(float-eq(corner.at(0), distance - 0.15) and float-eq(corner.at(1), -0.15))
#assert(float-eq(start.at(0), distance - 0.65) and float-eq(start.at(1), -0.15))

// The line that the connection of the alternative leg of a short gap runs beside, in
// turnouts written by hand with only what branch-line reads: legs as (angle, role,
// through) in degrees, and short gaps as (preferred, alternative)
#let turnout(legs, gaps) = {
  let legs = legs.map(((angle, role, through)) => (angle: angle * 1deg, role: role, through: through))
  let leg-at(angle) = legs.find(leg => leg.angle == angle * 1deg)
  let gap((preferred, alternative)) = (preferred: leg-at(preferred), alternative: leg-at(alternative))
  (legs: legs, short-gaps: gaps.map(gap))
}

// Each short gap expects (along, offsets, turn): the angles in degrees, the offset in
// offsets, and the turn none if the connection does not turn
#let check(turnout, ..expected) = {
  let same-angle(a, b) = {
    let difference = calc.rem-euclid(a.deg() - b, 360)
    float-eq(difference, 0) or float-eq(difference, 360)
  }

  for (gap, (along, offsets, turn)) in turnout.short-gaps.zip(expected.pos(), exact: true) {
    let line = branch-line(gap)
    let message = repr((gap, line))
    assert(same-angle(line.along, along), message: message)
    assert(float-eq(line.offset, offsets * connection-offset), message: message)
    assert(if turn == none { line.turn == none } else { same-angle(line.turn, turn) }, message: message)
  }
}

// The preferred leg runs on. If it runs through the center, the connection runs beside it;
// if it diverges, the connection runs beside the line of the alternative leg and turns
// parallel to the preferred one.
#check(
  turnout(((0, "preferred", true), (45, "alternative", false), (180, none, true)), ((0, 45),)),
  (0, 1, none),
)
#check(
  turnout(((0, "alternative", true), (45, "preferred", false), (180, none, true)), ((45, 0),)),
  (0, 1, 45),
)

// The symmetric turnout branches off the line on from its third leg, in every direction
#for turn in range(0, 360, step: 45) {
  let legs = ((45 + turn, "preferred", false), (180 + turn, none, false), (315 + turn, "alternative", false))
  check(turnout(legs, ((45 + turn, 315 + turn),)), (turn, 1, none))
}

// In a slip every leg runs through the center, and each short gap has its own preferred leg
#check(
  turnout(
    ((0, "preferred", true), (45, "alternative", true), (180, "preferred", true), (225, "alternative", true)),
    ((0, 45), (180, 225)),
  ),
  (0, 1, none),
  (180, 1, none),
)
#check(
  turnout(
    ((0, "alternative", true), (45, "preferred", true), (180, "alternative", true), (225, "preferred", true)),
    ((45, 0), (225, 180)),
  ),
  (45, 1, none),
  (225, 1, none),
)

// In a three-way turnout with a diverging leg preferred, the through leg is the
// alternative leg of the one short gap and the preferred leg of the other. The other
// alternative leg runs beside the line of the through leg too, one offset further away, so
// that the two connections do not cross.
#check(
  turnout(
    ((0, "alternative", true), (45, "preferred", false), (180, none, true), (315, "alternative", false)),
    ((45, 0), (0, 315)),
  ),
  (0, 1, 45),
  (0, 2, none),
)
