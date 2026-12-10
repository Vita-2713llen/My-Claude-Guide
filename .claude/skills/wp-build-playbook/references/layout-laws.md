# Layout laws

What `design-port-fidelity` does not cover: the CSS that was written correctly
and still produced a defect. Each line is one.

## Spacing arithmetic

- **Measure ink to ink** — painted text or image edge to the next painted edge.
  Wrappers and DevTools' highlight rectangles include padding and will certify a
  broken rhythm as correct.
- **The last item of a list drops its bottom margin**, and the section rhythm
  under it is the whole gap. Two margins nobody looked at together is what most
  "the design says 96 and we have 126" findings turn out to be. A spacer element
  is likewise the whole gap: zero the margin of what precedes it.
- **A repeated row's bottom padding is only right when something closes the list
  under it.** With nothing drawn below, the last row's foot lands on the
  container's own interior and doubles. Use `:last-child`, never a count.
- Spend the token (`var(--section-rhythm)`), never a number. A page built by
  measuring the mock will not keep the rhythm.

## Tracks, rails and repeated rows

- **A flex item without a `flex-basis` shrinks to its own text.** Assert in the
  browser that every item in a non-wrapping track reports **one** width, at every
  breakpoint — and that the ladder has a base case, not only media queries.
- **Clone the last child and look.** Fixed `width`, `+ ` separators, a nowrap
  cell, an art box sized for exactly three records: all correct at the shipped
  count. Thirty-six containers on a landing page take one script.
- **A rail cannot shrink while something inside it is expanded.** A card that
  grows makes the whole track as tall as itself and draws the next page of cards
  as empty ground. Anything that grows opens in a window of its own.
- Check the empty state as well as N+1: a track with one item, a section with
  nothing picked.

## Blending and compositing

- An **opaque** ground does two jobs that look like one: it paints over whatever
  sits behind, and it is the backdrop a `multiply` photo knocks its white out
  against. Overlapping photographs each need their own box carrying the row's
  colour.
- **Never add `isolation: isolate` to such a box.** It renders the image as an
  isolated group composited *normally*, so `multiply` never fires and a
  white-backed photo draws a visible white square. Transparent cut-outs hide the
  bug on half the pages.
- Any `opacity` below 1 is a stacking context too, so a fade around a multiplied
  image isolates it the same way. Before adding a fade, check what blends inside
  it; before adding `multiply`, check its ground is in the same group.

## Specificity you did not write

- **A container that zeroes its children's margins wins.** A footer rule at
  specificity 0,2,0 setting `margin-block-start: 0` on every block child means no
  single-class rule inside the footer can give anything a top gap: match the
  weight and the same logical property, or take the gap from the preceding
  element.
- Core's own generated CSS outranks a single-class theme rule
  (`design-port-fidelity` §4), and in the **editor canvas** global styles are
  appended by the editor's JS *after* everything PHP can reach. The repair is
  editor-only passes that re-emit your own rules for the canvas — never a doubled
  class in the source markup.
- A plugin's stylesheet can style a bare `div.form-field` or carry `!important`
  on its own widget's button. Beat it explicitly and **count the nodes your
  selector matches** before believing a fix.
- **No global `box-sizing` reset** on a theme like this: each component declares
  its own, and the one that forgets clips its own bottom row. Know which policy
  the project chose before adding a width.

## Components, not copies

- A link, a button, a hover gesture is **one component**. A link that is a colour
  at rest and draws a line in on hover is one rule in the base stylesheet; a
  context that wants other colours sets custom properties on itself and inherits
  the rest. To make a link take the colour of its band, write `color: inherit` —
  not `--link-color: inherit`, which resolves against the wrong element.
- A design class belongs in the block's own attribute mechanism, never in
  "Additional CSS class(es)": the panel exists for exactly that and a hard-coded
  class is a review finding.
- Sidebar panel spacing is **one rule**, scoped to the inspector, set once — not
  an inline style per block. A cramped pair in a panel is a bug in that rule.
- A scroll-driven animation's pacing is a curve, and a lone item is not paced
  like a list of six. Where the design tool serves a rendered snapshot, find what
  actually drives the effect in the export and treat that as the authority.

## Styles written ahead of the markup

CSS written for markup a setting has not switched on yet is a guess — plugin
templates decide their structure from store settings, and the real markup is
often several wrappers away from the imagined one. Flip the setting, render, look
— or do not write the rules and say so in the docs.
