# Measuring against the design, and the instruments that lie

`design-port-fidelity` is the general skill. This is what this build added.

## Which rendering is the authority

- **The design viewer, not the export folder.** The same file does not render
  the same in both: a heading with `white-space: nowrap` lets the text decide
  the column widths, and font loading and hinting differ between machines.
  Measured on one split: 645/415 in the desktop copy, 613/447 in the viewer.
  Building to the desktop copy put a card 32px too narrow and the designer
  caught it.
- **Never write a nowrap-derived number into CSS as a measurement of one
  rendering.** State the ratio instead, so the columns hold whatever the words
  are and a long heading wraps rather than pushing the page sideways. And keep
  the tenths: at exactly the natural text width, `text-wrap: balance` prefers
  two lines when the fit is within a pixel, so whole-number `fr` values can flip
  a one-line heading to two.
- **The viewer has its own reveal.** Un-revealed elements carry a −15px
  `translateY` straight off a transform, with no class to search for, so
  positions read ~15px low — which looks exactly like a real fidelity gap in the
  build. Clear every element whose computed transform is that matrix before
  measuring any position. Heights, font sizes and horizontal measurements are
  unaffected.
- **The viewer can also be wrong.** One card title was allowed to overflow its
  own padding there (a flex item with no width cap, bleeding into both
  gutters); WordPress constrains it and wraps to two lines, which makes the card
  taller. Do not chase a card-height match that comes from this — compare
  step-by-step gaps instead.

## The export's own files disagree with each other

- **Per-page "token floor" files are stale fallbacks.** The real values are in
  the design system's own stylesheet, loaded last. Measured on one page: the
  floor said 65 / 100 / 130 where the system says 60 / 80 / 120, and 60 / 80 /
  120 is what renders. A grep over the page's CSS folder finds the floor first
  and reads convincingly wrong.
- **The export can declare one property twice inside the same media query.**
  One component carried `padding: 30px` then `padding: 24px`, both under the
  same breakpoint, so 24 renders and 30 applies nowhere. An earlier port read
  the first and invented a step for the second. Read every rule the extractor
  returns, **in order**, and let the last one win.
- **An `em` width copied from the export drifts.** Export components set a 17px
  root on themselves, so every `min(100%, Nem)` resolves against 17 while the
  same element inherits 18 here — about 6% too big. One photo drew 324×405 where
  the viewer draws 306×383. Convert to px, unless the element sets its own
  font-size on both sides.

## Fonts: a weight change is a request, not a result

- **The declared `@font-face` range clamps.** A variable font's axis may run
  200–800 while the stylesheet declares a narrower band; anything outside it is
  pulled to the edge. Widen the declaration before using a new weight — and only
  as far as needed, because raising the top makes every `bold` heavier.
- **A static family has no axis.** Asking 500 of a family that ships 300 / 400 /
  700 falls back and renders a lie.
- Both failures **look like success**: the computed style shows the number you
  typed while the glyphs are unchanged. The proof is ink: draw the same string
  twice on a canvas and sum `255 - pixel`; 300 against 400 should land near
  83–86% of the ink. Equal totals mean one file is serving both. Check the loaded
  faces and their weights too.
- **Optical sizing can be the whole discrepancy.** The design asked the font
  service for weights only, and for such a request it serves one file with the
  optical-size axis **pinned at 14**; the theme shipped the two-axis file, so
  `font-optical-sizing: auto` tracked the font size and every big heading
  rendered ~5% narrower than the design's. Verified by fetching the exact URL
  the design uses and comparing advance widths over every codepoint. Match the
  design's instance; do not "restore" the richer file.

## The reveal corrupts every measurement

On a site with a scroll reveal, an element below the fold is held at
`opacity: 0` and offset until it plays. Nine of 27 findings in one QA report
were this, not the site:

- The reveal class sets `transition` on purpose (doubled, so a card's own hover
  cannot replace it), and the script removes it at `transitionend`. Measure
  before that and **every hover on the page reads as instant**.
- `document.hasFocus()` is false in a headless or background pane, so `:focus`
  and `:focus-within` match **nothing**, while `element.focus()` still moves
  `activeElement` — which is how a script concludes that focus lands on
  fourteen invisible things.
- With motion on, a tab walk with no pause flags two dozen "invisible" controls
  that are simply in the first frame of a fade. `getComputedStyle` returns the
  animated value.

**So:** run the browser with reduced motion requested — a well-written reveal
returns before marking anything, which removes the whole class of artefact at
the source — or clear the reveal class and wait, or pause ~900ms after each Tab.
An element still at `opacity: 0` after a full scroll is a **bug**, not a state.

## An audit reads computed values

Three findings came back **three times** against code that was visually right,
each answered with a hand measurement in a document. The reports kept coming.

Ask what the instrument **reads**, not whether the site is right, and move the
value to where it is read:

- A boundary drawn with `box-shadow: inset` reports `border-width: 0`, and the
  tool then measures the fill against the section behind it. Use a real `border`
  and give the pixels back in the padding — a border on an auto-height field
  adds 2px whatever `box-sizing` says.
- `color-mix()` computes to `color(srgb …)`, which contrast checkers skip with a
  regex for `rgb()`/hex. For anything an audit reads, write the flat hex and put
  the arithmetic in the comment.
- A focus ring over a transparent header resolves against the page, not the
  photograph behind it. An opaque background on the focused element is the same
  look and is readable.
- **Growing a tap target with `::after` satisfies the standard and not the
  audit:** the anchor's own box still measures 16.8, which is the number the tool
  prints, the designer quotes, and the next report carries. Grow the
  **element's own box** and give the layout the pixels back
  (`display: inline-block; padding-block: 4px; margin-block: -4px`), so both
  readings agree and nothing moves. Never put a target-size rule behind
  `@media (pointer: coarse)` — the audit measures with a mouse.

Where the tool is genuinely wrong and the fix would change the approved design,
say so **with the measurement** — and re-measure it yourself rather than quoting
the last session.

## Deliberate deltas, written down

Keep a list of known gaps that are decisions, with the reason, or each audit
re-reports them and somebody re-litigates:

- Values where the **house guide** beat the export (line heights, a rhythm step)
  and which therefore make a banner taller than the design on every inner page.
  That is correct and must not be "closed".
- Values still unmatched site-wide and left alone until asked.
- Artefacts of the viewer itself (see above).

And when a fix of ours reverses an approved value — removing a photographic
treatment because it erased a product shot — that is a **decision**: make it,
flag it as a deviation in that round's doc, and record the two lines that
restore the original.
