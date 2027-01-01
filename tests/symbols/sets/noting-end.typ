#import "/src/symbols/generic/track-end.typ": track-end as bracket
#import "/tests/util.typ": cetz

// A symbol of the ends of a track that draws nothing and notes each end that it is given,
// with its styles, as (end:, styles:) in the list `key` of the shared state of the canvas.
// An end is drawn in a scope, and the shared state is the part of the context that is kept
// after it. It has the kinds and the short forms of generic.
#let noting-end(key, default-styles: (:)) = (
  kinds: bracket.kinds,
  short-forms: bracket.short-forms,
  default-styles: default-styles,
  draw: (end, ..styles) => cetz.draw.set-ctx(ctx => {
    let noted = ctx.shared-state.at(key, default: ())
    ctx.shared-state.insert(key, noted + ((end: end, styles: styles.named()),))
    ctx
  }),
)

// The ends that a noting-end has noted under `key`
#let noted-ends(ctx, key) = ctx.shared-state.at(key, default: ())
