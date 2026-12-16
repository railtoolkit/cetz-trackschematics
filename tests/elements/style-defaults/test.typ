#import "/src/lib.typ" as railtoolkit-trackschematics
#import "/tests/util.typ": cetz

// The default styles of a buffer stop are added to the styles that the user has set for
// it before its first use: what the user has set stays, what is missing is added. The
// styles are the same when it is used again. A track and a turnout are not like this:
// their defaults belong to their symbols, see track-symbol and turnout-styles.

#let thickness(stroke) = stroke.at("thickness", default: none)
#let paint(stroke) = stroke.at("paint", default: none)

// Sets the styles `user` (or none), draws a buffer stop twice and checks its styles with `check`
#let check-styles(user, check) = cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  if user != none {
    set-style(..user)
  }

  // The buffer stop number `i`, drawn above the one before
  for i in range(2) {
    track((0, i), (east: 4))
    buffer-stop((4, i))
    get-ctx(ctx => check(ctx.style.buffer-stop))
  }
})

// Defaults of buffer-stop: stroke 1.25pt
#check-styles(none, s => assert.eq(thickness(s.stroke), 1.25pt))

#check-styles((buffer-stop: (stroke: red)), s => {
  assert.eq(paint(s.stroke), red)
  assert.eq(thickness(s.stroke), 1.25pt)
})

// The styles of one element do not change another one: a buffer stop gets its defaults
// whatever is set for the track and the turnout that are drawn with it
#cetz.canvas({
  import cetz.draw: *
  import railtoolkit-trackschematics.generic: *

  set-style(track: (stroke: 3pt), turnout: (stroke: 5pt))
  track((0, 0), (east: 4), name: "tr", end: buffer-stop)
  turnout("tr.2")

  get-ctx(ctx => assert.eq(thickness(ctx.style.buffer-stop.stroke), 1.25pt))
})
