#import "/src/utils/directions.typ": directions, nearest-crossing
#import "/src/utils/points.typ": round-point

// The crossing seen from `from` in the direction `name`, without the third coordinate
#let look(points, from, name) = {
  let crossing = nearest-crossing(points.map(point => (..point, 0)), (..from, 0), directions.at(name))
  if crossing != none { round-point(crossing).slice(0, 2) }
}

// Each direction meets a square around the point, and in the direction itself
#let square = ((-2, -2), (2, -2), (2, 2), (-2, 2), (-2, -2))
#for (name, step) in directions {
  assert.eq(look(square, (0, 0), name), step.map(part => part * 2.0), message: name)
}

// Only what is ahead counts, not what is behind
#let line = ((0, 0), (4, 0))
#assert.eq(look(line, (1, 1), "south"), (1.0, 0.0))
#assert.eq(look(line, (1, 1), "north"), none)
#assert.eq(look(line, (1, 1), "south-west"), (0.0, 0.0))
#assert.eq(look(line, (1, 1), "north-west"), none)

// The line ends, also for a direction that would meet it further on
#assert.eq(look(line, (5, 1), "south"), none)
#assert.eq(look(line, (5, 1), "south-west"), (4.0, 0.0))

// A line in the same direction is not met
#assert.eq(look(line, (0, 1), "east"), none)

// The nearest crossing counts, whichever part of the line comes first
#let bent = ((0, 0), (4, 0), (4, 3), (0, 3))
#assert.eq(look(bent, (1, 5), "south"), (1.0, 3.0))
#assert.eq(look(bent.rev(), (1, 5), "south"), (1.0, 3.0))
#assert.eq(look(bent, (1, 1), "south"), (1.0, 0.0))

// The point itself does not count, but the line behind it does
#assert.eq(look(line, (1, 0), "south"), none)
#assert.eq(look(bent, (1, 3), "south"), (1.0, 0.0))
