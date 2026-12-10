# Layout laws

What `design-port-fidelity` does not cover: the CSS that was written correctly
and still produced a defect.

## Specificity you did not write

- **Core's generated block-layout CSS beats a single-class theme rule**, because
  it prints after it and ties or exceeds: `.is-layout-flex > :is(*, div)
  { margin: 0 }` is a class *and* an element, so it eats `margin-left: auto`;
  `:root :where(.is-layout-flow) > * { margin-block-start: … }` lands on the
  wrong child when an absolutely-positioned decor block is first; and a block's
  own alignment becomes a generated container class that prints after the theme.
  Write such overrides with **two classes** or a doubled class.
- **The trap that follows:** once a rule's specificity is raised, every
  media-query override of that same property must be raised too, or the desktop
  rule leaks into tablet. This happened — a footer verse kept its auto margin
  and sat 184px in from the left.
- **Never beat core's block gap with a blanket `.thing > * { margin-block: 0 }`.**
  It also beats every other single-class rule in the stylesheet that sets a
  margin on anything inside — including the ones written two lines further down
  for those very children. On one page it silently ate 40px over a button and
  45/15 around two headings; nothing errored and the only tell was the section
  measuring 113px short. Put `margin-block: 0` on the **container** and let each
  child state its own margins as a shorthand.
- A plugin's stylesheet can style a bare element or carry `!important` on its
  own widget. Beat it explicitly and **count the nodes your selector matches**
  before believing a fix.

## `:has()` fails silently

`:has()` **cannot be nested inside `:has()`**. CSS forbids it, the whole rule is
dropped, the stylesheet still parses, nothing in the file looks wrong, and the
page keeps the old layout. It cost a round of "the fix did not work".

After writing any `:has()` rule, run the selector through
`document.querySelectorAll()` in the browser — it **throws** on an invalid
selector where CSS says nothing at all. That one call is the difference between
"my rule is wrong" and "my rule was never parsed".

`:has()` also takes its argument's specificity, which is the clean way to raise
a rule above a single class without doubling it.

## Sticky, and the sections that kill it

- **A section style carrying `overflow: hidden`** — to clip decoration hung past
  its edge — makes the element a **scroll container**, so a sticky child resolves
  its offset against a scrollport that never scrolls. The offset becomes a dead
  relative shift and nothing ever sticks. On this build a rail had been declared
  sticky from the start and had **never worked on the front end**; it went
  unnoticed because that column was the taller one, so it had no travel anyway.
- `overflow: clip` cuts the same overflow with **no scroll container**. Scope it
  to the one section that needs it (`:has()` is the lever), rather than changing
  every section style: `hidden` also makes a block formatting context and `clip`
  does not, so a wholesale swap can move spacing site-wide through margin
  collapsing. Measure both ways.
- **Prove a sticky rather than declaring it:** scroll in 200px steps and log the
  element's rect top. A live sticky holds one number for several steps; a dead
  one moves by the full scroll each time.
- **In the editor canvas, sticky never survives.** Gutenberg puts
  `position: relative` on every block to hang its UI on, so the offset becomes a
  plain downward shift: the element paints lower and contributes nothing to
  layout — and the section's own `overflow: hidden` then slices off whatever is
  below. One editor-only `top: auto` line fixes it, and every new sticky needs
  the same line. It only shows where the other column is shorter than the
  offset, so the record anyone opens first can look fine.

## Fixed elements and the admin bar

A fixed header or drawer must clear the admin bar, but core's
`--wp-admin--admin-bar--height` is the bar's **height, not the offset you
need**: below 783px core makes the bar `absolute`, so it scrolls out of the
document while a fixed element stays put, leaving a strip of bare page above the
header the whole way down a phone-sized page.

Publish your own property from JS — the full height while the bar computes to
`fixed`, `max(0, height - scrollY)` while it is `absolute` — and keep core's as
the no-JS fallback. Read `position` and the height on resize only; the scroll
handler reads `scrollY` and nothing that forces layout.

Only a logged-in viewer sees any of this, which means the client and the
designer — so it arrives as "there is a strange gap at the top", not as a bug
report about the admin bar.

## Bands, rails and anything record-driven

- **Test at one, at the design's count, and at three times it.** The design drew
  one author; the client added a second and the page stacked full-width banners
  with no gap, and the third was swallowed by a ceiling. The shape default
  became "auto" (one → large, several → grid) and the pattern stopped capping
  the count.
- **Never pin a `howMany` in a pattern** unless the ceiling is the point. A 4
  typed in when there were four records silently caps the grid whatever the
  records' own flags say — and then two switches have to be found before the
  fifth card appears.
- **The same rule binds the sidebar.** A panel that listed every record, each a
  link to its own edit screen, reads well against five and is a wall of links
  against fifty: «то що ти все ж будеш кожен раз тут виводити нові книги». One
  link to the list screen plus a sentence naming the field costs the same
  whatever the catalogue grows to.
- Check the section's own **words** too: a band that says "Our Author" in the
  singular is copy the client now has to rewrite.
- **A rail cannot shrink while something inside it is expanded.** A card that
  grows makes the whole track as tall as itself and draws the next pair as empty
  ground. Anything that grows opens in a layer of its own.
- Check the empty state as well as N+1: a track with one item, a section with
  nothing picked, and a notice saying what happens when nothing is picked.

## Spacing arithmetic

- **Measure ink to ink** — painted edge to painted edge. Wrappers and the
  browser's highlight rectangles include padding and will certify a broken
  rhythm as correct.
- **The last item of a list drops its bottom margin**, and the section rhythm
  under it is the whole gap. Two margins nobody looked at together is what most
  "the design says 96 and we have 126" findings turn out to be.
- A repeated row's bottom padding is only right when something closes the list
  under it. Use `:last-child`, never a count.
- Spend the token, never a number. A page built by measuring the mock will not
  keep the rhythm — and "make the spacing consistent" afterwards changes pages
  the client already approved, which makes it a decision, not a fix.

## Overlays on photographs

A plate or scrim written for one line of desktop content sits on bare
photograph the moment the content stacks and wraps on a phone. Give the small
breakpoint its own deeper gradient, and re-check at 375px after **any** new line
on the plate.

A hairline drawn with `box-shadow: inset` paints above the background but
**below** the content, so it vanishes the instant a real image fills the slot at
`object-fit: cover`. It showed for months while every slot was an empty
placeholder. Move it to `::after` with `border-radius: inherit` — and expect the
same wherever a card has a designed empty state and a filled one. **The empty
state is not proof the filled one works.**

## Blending

An **opaque** ground does two jobs that look like one: it paints over whatever
sits behind, and it is the backdrop a `multiply` photo knocks its white out
against. Overlapping photographs each need their own box carrying the row's
colour. **Never add `isolation: isolate` to such a box** — it renders the image
as an isolated group composited *normally*, so `multiply` never fires and a
white-backed photo draws a visible white square; transparent cut-outs hide the
bug on half the pages. Any `opacity` below 1 is a stacking context too.
