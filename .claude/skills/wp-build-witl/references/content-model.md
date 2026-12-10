# Content model: types, fields, pages, media

## Post type or taxonomy — decide once, knowing the price

A collection of records that other records belong to can be either. On this
build "Collections" started as a post type and became a **taxonomy of books**
mid-port, by the designer's decision and with the cost stated first:

- A term has no featured image and no `menu_order`, so a cover becomes an
  attachment id in **term meta** with a `wp.media` picker, and ordering becomes
  a meta value written by its own drag handle.
- **No core block loops terms**, and `core/post-meta` binds post meta only — so
  every band that draws collections has to render its own markup. Reproduce
  what core emitted, class for class, taken off the rendered page; then
  remember what core's generated classes were doing (a `flex-wrap: nowrap` on
  a slider track, a selector a reveal script excluded) and state it yourself.
- `hierarchical => true` is worth it even with the parent control hidden: it
  gives a checkbox list instead of the free-text tag box, where a typo creates
  a new term.
- A term archive nobody designed must be refused explicitly — a Query Loop
  filtered by a taxonomy that fails `is_taxonomy_viewable()` silently returns
  **everything**. Close the row's View action, the admin bar, core's sitemap and
  the SEO plugin's.
- A term name is stored **kses-escaped**: `Study &amp; Group Resources`. Core's
  templates print it raw; a theme that escapes everything shows the entity.
  Decode once, in one helper, and escape like any other string.

Everything the client types, uploads or owns is registered where it survives a
theme switch. The theme keeps only what draws.

## The pattern is not the page

Pages are stored **expanded** in `wp_posts` and then cut into **synced
patterns**, one per section, with `core/pattern-overrides` bindings. So:

- Editing a pattern file alone changes nothing a visitor sees. Building a page
  is three steps: write `patterns/page-X.php`, seed the row, cut it into synced
  patterns. After the cut, the seeder **refusing** that page is the healthy
  answer, not a fault.
- Prove a cut by diffing the rendered `<main>` before and after: with no
  override values written it must be byte-identical.
- Any pass that moves a value must walk `patterns/`, **`parts/*.html`**
  (which no `patterns/` glob and no `--include=*.php` grep will find),
  `templates/`, the `wp_block` rows, the `page` rows, every CPT row, and the
  PHP that generates section markup. A pass that misses one of these reports
  "nothing to change" while writing the value somewhere else, and pattern and
  row drift apart until a re-seed silently drops the client's value.
- `get_posts( 'post_type' => 'any' )` **excludes** every type with
  `exclude_from_search` — which is `wp_block`, `wp_template` and
  `wp_template_part`, i.e. most of a block theme's saved markup. Name the types.
- Keep notes in the PHP file, never in the markup a pattern emits: any
  `<!-- … -->` that is not a block delimiter makes the block invalid, and block
  validation runs in JS, so PHP cannot find it.
- When hand-writing block markup to match what a pass produced, match the
  editor's own attribute order, or every later diff reports drift that is only
  shuffling. Equally: do not chase byte-identity against the editor's
  serialiser — that order is Gutenberg's internal business.

## A record's page, and the two safety nets it needs

When a CPT's page moves out of a template and into each record's own
`post_content` — which is what "the editor canvas must look like the front end"
costs — two things stop being optional:

- **`revisions` in the post type's `supports`.** The moment the page is the row,
  every client edit has no history. An edit was lost on this build with nothing
  to read it back from.
- **A seeder that cannot rewrite everything.** `FORCE=1` with no target rewrote
  all five books. It must name one record and call `wp_save_post_revision()`
  before overwriting.

And autosaves are not debris: deleting them "to tidy the editor banner" threw
away the only copy of an edit that had never been published.

The trade is real and should be taken knowingly: there is no single place to
restyle every record's page afterwards. A new section is added per record, or
re-seeded.

## Facts are fields; prose is the page

The decision is not taste, it is **what else reads the key**:

- One reader → the value can move onto the page as ordinary blocks.
- Two or more → it stays on the record, and the route to it is made obvious
  instead. On this build the facts table had to stay fields because another
  page's band reads the same keys; a value typed in two places drifts the first
  time the client corrects one.
- A field that is read **only when a page is seeded** is a seed, not content.
  Writing it reports clean edits and changes nothing a reader sees — that cost a
  whole text round. Facts read live; everything with a heading above it is
  blocks on the page and needs its own pass.
- **A control that moves into a block disappears from every other screen that
  shows the value.** Do not duplicate the control (a card belongs to a different
  record, so no control in that band could set it anyway): give each other
  screen a named field plus a direct link to the record's edit screen. "On the
  book" is not a location.
- Every meta key a template draws needs a **labelled box**. A key an import
  fills and no screen shows is a value nobody can correct.
- Before deleting a field, ask what READS it — and remember that a generic
  reader (`get_post_meta( $id, $key )` where `$key` came from a list the client
  dragged) makes a key look dead to a grep. A `required` flag on a field nothing
  shows is a defect, not a preference: it nags the client about a value that
  appears nowhere and teaches them to ignore the column.
- Mark `optional` everything that hides cleanly when empty, so the "needs
  attention" list names only what a page genuinely looks unfinished without.

## The unwritten state is a design, not a gap

An unwritten record's page must look like the design's empty state. On this
build the opposite was shipped for a day and a half — headings hidden, a panel
hidden, a grid collapsed to one column — and reported twice by the designer.
The design's own empty page was the answer all along: the headings stay, the
panel stays with its verse, the grid keeps two columns, and only the empty
paragraph is hidden.

So: seed pages with headings over **empty** paragraphs (never placeholder
sentences — whatever is seeded is live until someone rewrites it), and check
every change against both a written record and an unwritten one.

## Media

- A **cover does not travel with its record.** An attachment id means one host's
  database; on another host the same term points at whatever was there before.
  Any push that moves a picture must walk the records, ask the target by
  **name** whether it already has the file, upload what is missing and re-point.
- A sync step that skips the upload when a file of that name exists re-points
  the record at **stale bytes**. Check filesize and date of whatever it reports
  as "already there", and re-slug the superseded attachment so a later run
  cannot match it again.
- An image compressor on the target host re-compresses on upload, so the byte
  counts differ at the same dimensions. A size mismatch is not a wrong file.
- **A cover for a fixed aspect ratio must be authored at that ratio.** A 3:2
  product shot in a 21:9 plate loses 61% of its height; `contain` would letterbox
  the design. The fix is a file at the right size, never a CSS change. And
  where an overlay sits on the picture, every product must stand clear of it —
  the scrim's own start and depth are the measure.
- Alt text lives in two places — the media field and the markup inside
  `post_content` — and the markup wins on output. Audit both, then re-fetch the
  page and read the rendered alt.
- Decorative marks beside their own heading keep `alt=""` **on purpose**. Write
  that down, or the next alt audit fills them and doubles every subheading for
  the people alt text is for.
- Compute a responsive `sizes` from the photograph's own ratio against the
  slot's: `cover` paints a 3:2 file nearly twice the width of a 4:5 slot, so a
  slot-width `sizes` makes the browser fetch a candidate far too small.

## Admin wording

- **One word per thing.** A person's picture is *photo*, a book's is *cover* —
  in the post type's labels, the list column and every block description.
- **Name a box by the label that screen shows.** The featured-image panel is
  titled from the post type's own `featured_image` label, so it reads "Cover" on
  one type and "Photo" on another — never "Featured image".
- **A control's twin elsewhere sets the wording.** The same control reads the
  same on every block, and a list offered in two blocks is one list, same words,
  same order.
- Two labels are **not** free to reword: a field whose label is reused as a
  public row name, and a post type label (it also titles the featured-image
  panel and the list column).
- Audit labels against the **live site** — the registered objects through
  `wp-load.php` — not against the source.
