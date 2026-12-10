# Hosts, caches, builds, and moving content between them

## The file you edit is not the file that is served

- **The theme enqueues the minified twin.** Nothing enqueues the source, so
  editing a stylesheet and reloading shows no change at all — not a caching
  symptom, a different file. It reads as "the registered style isn't applying":
  the markup is right, the computed value is wrong, and the rule simply is not
  in the document. Run the build after **any** edit under the asset folders,
  before measuring anything. The minified files are not in git, so they are
  built on deploy — but locally nothing builds them for you.
- **Asset versions are the commonest lie.** A theme constant never moves, so
  every CSS/JS change reaches only browsers that have never visited.
  `register_block_type_from_metadata()` registers a `block.json` stylesheet with
  **no version**, so it is served stamped with the *WordPress* version and that
  URL does not change when the file does — a header submenu was restyled three
  times while the designer kept seeing the first version. Fix it once for every
  asset: filter `style_loader_src` / `script_loader_src` and rewrite `ver` to
  `filemtime()` for every URL under the theme. The tell that it regressed is a
  `?ver=` showing a WordPress version or `1.0.0` instead of a ten-digit number.
- **`add_editor_style()` is inlined server-side**, so editor-only CSS lands on
  the next editor load with no cache busting — unlike a block's editor script.
- **Local hides all of this.** Local's nginx sends `no-cache,
  must-revalidate`, so a local browser revalidates every load. A real browser,
  an edge cache or a page-cache plugin does not. Never trust a local check of
  anything cacheable; read the `?ver=` on the tag instead.

## CSS split per block: print order decides the look

Once the stylesheet is split — a file per block, a file per page family for
bands built on core blocks, a file per panel property — every sheet holds
single-class rules that **tie** with core's own. Where a sheet prints then
decides the look.

The obvious repair is wrong: giving each split sheet the theme's handle as a
**dependency** drags the theme forward, because WordPress emits a handle's
dependencies ahead of it. Measured: the theme went from nineteenth in the head
to fourth, ahead of all of core's per-block styles, and core's image margin
started winning a tie it used to lose. **A dependency says "not before"; it
cannot say "not after".** State the order explicitly instead, as one group after
the theme.

And **file order cannot reproduce line order**: two rules that tied inside one
file can land in different sheets, and then the file order decides. Keep rules
that tie in **one** file.

Prove such a change two ways: statically, that every rule of the old single file
whose classes are present on a page is still in the set that page loads
(compare per **selector** — splitting breaks selector lists apart); and in the
browser, snapshot every computed property, swap the split back for the single
file **in its original head position**, snapshot again, diff. Expected noise:
the reveal, a spinner's rotation, inline transition delays, and minified value
spelling.

## Two hosts, and the databases are not synced

The code is one tree; the content is not. A fix proven on the local copy is
proven against local **data**:

- One record's flag was absent locally and empty on the deployed host, so the
  same catalogue listed a different number of cards on each — and a
  column-count fix measured against four cards shipped as four columns over
  three.
- A boolean field registered with `'default' => false` shows the toggle **off**
  for a record that has no row at all, and one plain Update writes that "off"
  into the database.
- Attachment ids are per host. Options naming an attachment must **not** be
  pushed either way, or the other host has no logo.

**So:** when a change reads records — a count, a filter, an empty state, an
order — ask what the same query returns on the other host before calling it
done; where it matters, write that host's value into the local row, reproduce
the defect, fix under it, and put local back. After deploying, re-check the
deployed pages themselves, one per shape.

## The cache stack, outside in

On a typical managed dev host there are three caches and they fail differently:

1. **The edge cache** (Varnish-shaped). A plain fetch answered `x-cache: HIT`
   with nearly two-hour-old HTML; `?nocache=` did not defeat it, a **logged-in
   cookie** did, and later a plain `?cb=12345` did too. Nothing in WordPress
   invalidates it unless a post is saved — so a settings write, a term write or
   a plugin option reaches no visitor at all. Where there is shell access it can
   be purged per URL; where there is not, the page-cache plugin's "clear and
   preload" sometimes clears it and sometimes does not. **Do not plan around
   either as a certainty**: clear, then re-read the plain URL and see.
2. **The page-cache plugin.** It optimizes only **anonymous** HTML, so the
   logged-in-cookie trick turns it off and you measure a page nobody is served.
   Its `?nowprocket=1`-style bypass sets a **session cookie**, so every later
   request from that browser is unoptimized too — which reads as "my change did
   nothing". And a deploy does **not** refresh its minified copies: the theme
   files were new, every page was 200, and the served stylesheet was still the
   pre-deploy bundle. Clear the minify cache *and* the page cache, then fetch
   each page once anonymously so the bundle is rebuilt, then grep **the bundle**
   for a marker of the change.
3. **The browser**, which is `?ver=` above.

**The two-read rule.** A check on the deployed host is not done until the same
page has been read **twice**: with a cache-buster (what the code renders now)
and plain, with no query string (what a visitor gets). On this build every
`?cb=` read was correct and the plain read returned the **pre-fix** page on two
legal pages and the old share card in the head of ten of thirteen — because
those changes were not post saves, so nothing purged. Strip both to text and
diff per page; it takes one script and it is the only thing that catches this.

Also: the host may intermittently return a truncated or empty body while the
same URL answers 200 with 90KB a second later. Re-fetch before believing a page
is broken.

## Driving a host you have no shell on

Everything below was proven on a Cloudways-shaped host with no SSH and no panel
access, from the **logged-in browser**:

- **The site's own REST API writes what the editor writes.** Take
  `window.wpApiSettings.nonce` off any admin screen, then `POST
  /wp-json/wp/v2/<type>/<id>` with `meta`, or `/wp-json/wp/v2/blocks/<id>` with
  `content`. A REST content write needs no `wp_slash()` — that trap belongs to
  `wp_update_post()`.
- **The nonce goes stale on every navigation**, and `wpApiSettings` is not on
  every screen. Re-mint it at the top of each batch from
  `admin-ajax.php?action=rest-nonce`. A 403 `rest_cookie_invalid_nonce` means
  only that, not a lost login.
- **Not every plugin's meta is in `wp/v2`.** An SEO plugin's title and
  description are not: the call returns 200, the field reads back empty and the
  head is unchanged. Use the plugin's own route — and then re-read the rendered
  head, because a stored value is not proof.
- **A retired field is no longer registered for REST**, so a write to it returns
  200 and changes nothing, forever. Check that the field still exists.
- **A form plugin may render from its own properties**, not from `post_content`.
  Editing the row reports success and changes a copy nobody reads. Go through
  the plugin's object so both are written.
- **A React settings screen with no `<form>`** swallows `el.value = x`. Use the
  native value setter plus `input` and `change` events, then click Save.
- **Local files can reach the host without an upload dialog:** serve them from
  `127.0.0.1` with permissive CORS (including the private-network header), then
  `fetch` them in the host's tab and POST the blob to the media route. Nine
  files went over in two calls. **Never** base64 the bytes through the
  conversation — a megabyte of covers is ~190k tokens and this costs none of
  them. Kill the server and delete the staging folder afterwards.
- **Do not paste a 35KB batch through the conversation either**: serve the
  script from the same localhost server and run it in the tab with
  `new Function('return (async () => {' + src + '})()')` — a plain `eval` cannot
  take top-level `await` — then read a global it leaves behind.

To drive a **local** site's admin without anybody's password, mint **both** auth
cookies from a PHP script against the site and set them with `document.cookie`.
Setting only the logged-in one sends wp-admin to `reauth=1` with no explanation,
because `auth_redirect()` on a non-SSL admin validates the other cookie. Delete
them when the check is done.

## A content push, made re-runnable

The shape that worked, after the first attempt had to be repaired:

1. **Nothing is addressed by id.** Ids differ the moment a row is new on the
   target. Key every call by **slug**, look the slug up on the target, create
   only what is missing, and leave placeholders in page markup that the runner
   replaces with the target's own ids. Run any file twice and the second run
   changes nothing.
2. **Compare before writing.** Hash every row on both sides and name only what
   differs. That found three patterns and five records the previous push had
   left behind. Before overwriting, read each row's `modified_gmt`: if every one
   sits inside your own push window, the client has edited nothing and the
   overwrite costs none of their work.
3. **Normalise the escapes before hashing**, or every row holding a CSS variable
   in a block attribute reads as different for no reason. Expect the returned
   content to be ~10 bytes longer per such attribute: that is the block parser
   having read the markup and written it back — evidence the blocks are valid,
   not corruption.
4. **`wp_update_post()` unslashes what it is given**, so content must go in
   through `wp_slash()`. Without it a JSON escape inside a block comment loses
   its backslash and two block titles read `Mission u0026 Vision`.
5. **Covers and relationships do not travel with the row.** Walk them
   explicitly — see `references/content-model.md`.
