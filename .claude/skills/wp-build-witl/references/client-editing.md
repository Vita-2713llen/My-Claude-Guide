# The client's editing surface

The client edits every page themselves, so this is the deliverable, not a pass
at the end. `wp-client-editable` is the general contract; what follows is what
this kind of build cost on top of it.

## No hardcoded classes — the rule and the two ways round it

A look is carried by a **registered block style**, a **panel value**, or a
**block**. Never by a raw class written into pattern markup: a hardcoded class
is invisible to the person editing the page — they cannot see it, switch it or
discover it — and it means markup and stylesheet are kept in step by hand.

- `is-style-*` in markup is only honest if the style is actually **registered**.
  An `is-style-` prefix on an unregistered class is a hardcoded class in
  disguise.
- There is no "structural hook" exemption. On this build a private attribute
  carried 56 structural classes (inner wrappers, heads, grids, splits) with no
  name in any list and no control; a review called it a second, invisible
  channel for classes, and all 56 became registered block styles. A Group's
  Styles tab is long as a result, and that is the accepted price.
- Check before claiming compliance: count `register_block_style()` calls and
  `styles/*.json` variations against the `is-style-*` classes actually used.
- The style token stays visible in **Additional CSS class(es)**, and that is
  settled. The picker and the field are the same `className` attribute, so the
  field cannot be hidden while the picker works. Answer the complaint by showing
  the Styles tab with the style highlighted — and check the sidebar is scrolled
  to the top, which is what hid it in the screenshots both times.

## One style per block, so a second family is an attribute

WordPress allows a block exactly **one** `is-style-` token. A second family of
modifiers — backgrounds, surfaces, "on paper / on ink / on night" — written as
block styles means every section carries two tokens, the Styles tab shows only
the first, the second is visible solely as text in Advanced, and switching the
style leaves the old background behind.

So that family is a **block attribute** (an array of slugs) with its own sidebar
panel, turned into `is-style-…` classes at render, in the canvas, and in the
saved markup. The CSS selectors do not change; what must never happen again is
two `is-style-` tokens in `className` — a pattern or a migration that writes
them re-creates the fault. A new modifier is one entry in the list that the
server and the editor both validate against, and nothing else.

## Check the panel before quoting CSS

A per-breakpoint dimensions panel usually already states what a "new look"
needs: width / min / max, height, aspect ratio, object-fit, object-position,
margin, padding and all four radii, per screen. On this build a photograph slot
was quoted at ~2 hours for a registered style plus CSS at three breakpoints,
and the estimate had to be withdrawn: an ordinary core Image plus panel values
was the whole job — an editor action, not a build.

Reach for a block style only when the look cannot be written as per-element
values: a pseudo-element, a hover, or a rule about **children**.

Two details that make such a slot work rather than merely render: the radius
has to land on the `img`, not the figure, so a `cover` crop is clipped without
`overflow: hidden`; and the breakpoint where the card folds to one column needs
its own cap or the picture runs the full width. A seed pattern carries such a
slot with **no attachment id** — an id names one database only.

## Type is tokens, and the scale belongs to Global Styles

- No stylesheet rule for a styled element holds a literal `font-size` or
  `font-weight`. Each becomes a `--type-<style>-size` / `-fw` token, written per
  screen exactly as the stylesheet behaved, and each is registered as an element
  of the type-scale panel so the client has a field for it. Before this, Styles
  moved the palette and two families and nothing else, while a card title, a
  price and a wordmark were numbers in a stylesheet with no interface anywhere.
- An element may declare which of size / line-height / tracking / weight it
  owns, so the panel never offers a field that writes a token nothing reads.
- **Sizes inside a styled element stay in the stylesheet on purpose** — the
  `h3/h4/h5` variants of a row title, `strong` inside a paragraph, `li` of a
  checklist. They are the component's anatomy, and the heading variants are what
  make the level control keep working.
- **A heading the client writes must change size when its level changes.** A
  block style that pins one size for every tag makes the sidebar control do
  nothing, which reads as a broken build. Size per tag from the tokens; tag plus
  class outranks the global element rule and still loses to a size chosen in the
  sidebar, which is right. Role headings (a hero, a page title, a footer column)
  may keep a fixed size — there the size *is* the role.
- Keep the scale in `settings.custom` of the **user Global Styles post**, not in
  an option, so it rides Global Styles revisions, "Reset to defaults" and
  Export. Two traps that cost real time: the theme-json data object **merges**,
  so removing a key by handing it data without that key leaves it exactly where
  it was (return a fresh object instead); and the resolver **strips**
  `settings.custom` for anybody without `unfiltered_html`, so read the raw post
  content, never the resolver.

## One link pair, and dark surfaces re-point it

`styles.elements.link` is a single pair for the whole site, and core prints it
with `:where()` selectors that gain no specificity. A pair drawn for pale paper
is a disaster on a dark band: on this build the hover colour was the background
colour, so the link vanished under the cursor — the designer saw it as «ховериш
на лінк а він зникає».

Both values are **tokens**, and every dark surface re-points them at the dark
pair. A custom property inherits, so a link the **client** types into any dark
paragraph is carried — which a per-section selector could never do — and no
selector gains a point, so buttons and arrow links keep winning exactly as
before. Adding a dark surface means adding its class to that list.

When auditing link contrast, compare against the first non-transparent
background **above** the element: starting at the element itself reads a
button's own fill and invents failures.

## Decoration, forms and motion are blocks

- **Decoration is a block.** Empty `core/group` blocks used as rings and scrims
  render WordPress's own layout picker in the canvas at whatever size it likes —
  760×760 **in flow** on one banner, which made the page unusable. Moving them
  to CSS pseudo-elements fixed the canvas and took away the client's ability to
  move or delete them. The answer is a third option: one `decor` block with
  variants, absolutely positioned so it inflates nothing and drawn properly in
  the canvas. The general rule outranks the tidiness instinct: "it carries no
  text, so it should be CSS" is not good enough. Fix the editor symptom with a
  better block.
- **Every form is a block with a form picker**, never a shortcode in content. A
  shortcode id is a number the client cannot read, cannot change safely, and
  that points at a different form on the next install. The block keeps the id in
  attributes, shows a name, and lets the theme say which layout the fields take.
  Seed the id from a theme setting so a fresh install wires itself up.
- **Motion must be refusable.** A baseline reveal that plays on everything makes
  the animation panel's "None" a lie. Give the panel a real None that writes a
  class the reveal script refuses — the block **and everything inside it** — and
  give the site one switch that stops enqueuing the script at all. A block that
  chose its own arrival still gets one, because that is motion.

## A dark band the client can insert into needs three rules

Nothing is locked, so a list or a heading dropped into a navy panel renders at
the theme's default ink — on this build measured as near-black on near-black.
Not dim: invisible. Only paragraphs had been styled, because only paragraphs had
been foreseen.

State the ink **once** and let it inherit; **name headings** explicitly (a
theme.json element rule colours them, so inheritance never reaches them); and
name the tags that carry their own colour — lists, quotes, tables, separators.
Then a block type nobody thought of is at least readable. This class of fault
cannot be seen by reading the CSS: insert a list and a heading and read the
computed colour.

## The editor side is where the invisible defects live

Every one of these left the front end looking perfectly normal:

- A panel enqueued from `panel/assets/x` while the files live at
  `assets/panel/x` — 17 paths across 7 files. The stylesheet that turns the
  panel's per-screen properties into real CSS had 404ed since the theme was
  built, so **anything the client set in the panel did nothing**, and nothing
  errored visibly because the rules are attribute-scoped and simply never match.
- Three collections localising their field list under a different object name
  than the editor script reads — one of them not even a legal JS identifier — so
  three post types had **no details panel at all**: nowhere in wp-admin to type
  a role or a biography, while the front end rendered whatever meta existed.
- A zero-byte `editor.css` loaded by `add_editor_style()`, so nothing
  editor-only had ever applied.
- Panel scripts versioned with the theme's constant, which never moves, so an
  edit was served from cache.

**So:** when the designer says "the admin is broken", check the wiring of the
editor's own JS and CSS first. On any theme that ships such a panel, check its
asset paths before anything else.

## A PHP block must preview unsaved values

`ServerSideRender` refetches on **attribute** changes and `get_post_meta()`
reads the database, so a block that draws record values shows the saved text
while the client types. That is reported as the section "breaking", not as a
stale preview.

Send the unsaved values with the render request and prefer them server-side,
guarded three ways: REST render only, the editing capability on that record, and
a size cap. Verify that a visitor passing the same parameter to the front end
changes nothing. **Every** such block needs it, not just the first one — and
rows the client types into a list must read live too.

## And a rule about where helpers live

A block's `render.php` is included **once per block instance**. A `function` (or
a `const`) declared there is a white screen the second time that block is drawn
on a page — measured two minutes after it was written, because one band draws
two records. Helpers go in the file that owns the subject and `render.php` calls
them. Never `if ( ! function_exists() )` as a patch: it hides the fact that the
file runs repeatedly, which is also why nothing expensive belongs there.
