#import "/src/utils/cetz.typ": cetz

// The directions of the grid, each as one step along it
#let directions = (
  north: (0, 1),
  east: (1, 0),
  south: (0, -1),
  west: (-1, 0),
  north-east: (1, 1),
  south-east: (1, -1),
  south-west: (-1, -1),
  north-west: (-1, 1),
)

// The nearest point at which the line through `points` lies in the direction `step`, one of
// the directions, seen from `from`. None if it does not lie there. `from` itself does not
// count, also if it is on the line.
#let nearest-crossing(points, from, step) = {
  let nearest = none
  let distance = float.inf

  for (start, end) in points.windows(2) {
    // With ray, both lines are endless
    let crossing = cetz.intersection.line-line(start, end, from, cetz.vector.add(from, step), ray: true)
    if crossing == none {
      continue
    }

    // Only a crossing ahead of `from` counts, not one behind it
    let axis = if step.at(0) != 0 { 0 } else { 1 }
    if (crossing.at(axis) - from.at(axis)) * step.at(axis) <= 0 {
      continue
    }

    // The crossing has to be on this part of the line too
    if cetz.intersection.line-line(start, end, from, crossing) != none {
      let length = cetz.vector.dist(from, crossing)
      if length < distance {
        distance = length
        nearest = crossing
      }
    }
  }

  nearest
}
