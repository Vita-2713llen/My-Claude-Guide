# The regression catalogue — what shipped broken, and the rule that stops it

Every rule here was a defect somebody found **after** a port was called done. Each
one is written as the thing to do, with the failure that earned it and the proof
that it holds. Nothing here is a preference, and nothing here is new work: all of
it is cheaper in the edit that creates the thing than in the audit that finds it.

Open this file **twice**: once at Step 2, before the first block exists, and once
at Step 13, as the list the verification pass is measured against.

---

## 0. The law this whole file serves

**A thing and the admin surface it needs are one edit.**

Registering a post type, adding a screen, adding a field, adding a panel, adding a
block style, adding a REST route — none of these is finished when it works for an
administrator on a fresh install. It is finished when, *in the same edit*:

- the roles that may see it and the roles that may change it are declared;
- its labels read in the client's words, not WordPress's;
- what it should not offer is not registered, rather than hidden later;
- its address answers correctly for somebody who is not signed in.

Deferring any of those produces the largest class of defect in this catalogue —
not because each is hard, but because "we will tidy the admin at the end" means an
audit finds thirty of them at once, and each one then needs the context that was in
your head when you wrote the thing and is not there a week later.

The failure, measured: one port finished with an Author able to publish onto the
company's own pages, a Contributor able to embed any iframe, Editors able to save
over the global typography, a taxonomy answering on a public URL it had no template
for, a "Videos" menu shown to every role for a type with no entries, and an admin
screen that wrote post meta every time somebody looked at it. Not one of those was
a hard problem. Every one of them was a line not written on the day the thing was
registered.

**So: when the work touches the theme or wp-admin — access, labels, visibility,
styles — it is done at once, in that edit, or it is not done.**

---

## 1. Roles and capabilities

1. **Every registration names its roles.** A post type, taxonomy, meta key, REST
   field, admin screen, admin-bar node, editor panel and block style is written
   with the answer to two questions already in the code: *who sees this* and *who
   may change it*. "Administrator only" is an answer; silence is not.
2. **The capability matrix is tested, not reasoned about.** Before handover, sign
   in as each role the site actually has and walk the admin. A role that does not
   exist on the site is not tested; a role that exists and was never opened is an
   untested role.

   | Role | What the run proves |
   |---|---|
   | Administrator | everything intended is reachable |
   | Editor | sees the content screens; **cannot** reach global styles, export/import, theme or plugin files, or the theme's own developer screens |
   | Author | can write **only** the types the client agreed they write; cannot publish onto pages that speak for the company; cannot set the fields that place content in a page's furniture |
   | Contributor | cannot embed arbitrary markup — no `core/html`, no embed block that renders any iframe |
   | Subscriber / logged-out | sees nothing of the admin; every REST route below answers as it should |

3. **A meta key is registered with `sanitize_callback`, `auth_callback` and an
   explicit `show_in_rest`.** Defaults are the bug: a key registered without an
   auth callback is writable by anyone who can edit the post, and a key exposed to
   REST without thinking is readable by the world. One port returned a team
   member's private note to anonymous readers this way.
4. **A field the editor shows is loaded for the roles that may set it**, not for
   everyone with the editor open. Loading a panel for every role and hiding it in
   CSS is the same defect as not checking at all.
5. **REST is a door.** For every custom type and taxonomy, confirm as a signed-out
   reader: the collection route, the single route, `_fields`, and **search**. One
   port's search route, asked for a data-only type, returned every page on the
   site.
6. **Capability checks live on the capability, never on the role name.** `current_user_can( 'edit_others_pages' )`, not a comparison against `editor`.
7. **A type with its own `capability_type` gets `map_meta_cap => true`** — without
   it an administrator cannot edit the type at all, and the failure looks like a
   permissions bug in WordPress.
8. **A collection that is not the blog never borrows the blog's permissions.**
   Left out, `capability_type` defaults to `post`, so **anybody who can publish a
   blog post can publish every collection on the site**. That one default is the
   mechanism behind the worst role defect there is: one port shipped an Author
   able to publish all eight types, and the first anyone heard of it was a
   stranger's face on the About page, first in the order.

   So every type is one of two profiles, decided at registration:

   | Profile | What it is | Who writes it |
   |---|---|---|
   | **editorial** | writing with a byline and a date — blog, press, insights | an Author writes **their own**; whether an Author may *publish* is the client's call, asked out loud. The honest shape of "no" is Author writes, Editor publishes — which is what pending review is for |
   | **structural** | the site's own furniture — team, testimonials, FAQ, use cases, logos, navigation cards | **Editor and Administrator only.** This is not writing, it is the page |

   The capabilities are granted on the **role**, once, on theme activation — never
   computed per request. `templates/register-cpt.php` carries the cap map, the
   grant for both profiles, and the next line.
9. **A tick that places an entry in a page's furniture is a decision, not a
   field.** "Show on About", "featured", "employee" — post-level permission is not
   enough, because anybody who may edit the entry may then set it. Restrict it on
   the **meta**, with an `auth_callback` naming the capability that may make that
   decision.

---

## 2. The admin screens

1. **A settings screen uses the Settings API** — `register_setting`, a section, a
   field, and `options.php` as the target. A hand-rolled form with its own `$_POST`
   branch has no nonce story, no capability story and no sanitising story, and
   every one of those has to be invented again.
2. **A GET never writes.** Not post meta, not an option, not a transient, not a
   cron event, not a generated image. Opening a screen, loading a page, or a
   crawler touching a URL must leave the database exactly as it was. Three
   separate ports broke this: a screen that wrote meta when viewed, a front-end
   page that generated and saved share images on first visit, and an upgrade
   routine that called `wp_update_post()` on `init`. Deferred work goes to a
   scheduled event, created by something that is already a write.
3. **Nothing in wp-admin is hidden with CSS.** If a screen, row, panel or field
   should not be there, do not register it, or remove it with the hook that owns
   it. CSS leaves the thing reachable by its own address, returns after any core
   update, and tells the next developer nothing.
4. **Every label is written.** A custom type whose labels still say "Post" tells
   the client they are editing a post. Write the full `labels` array, including
   `item_published`, `item_updated`, `not_found` and the admin-bar name — and the
   taxonomy's `labels` too, which is where generated wording is at its worst.
5. **A screen the theme adds lives where the client would look for it** — under
   Appearance for anything about how the site looks, under Settings for
   configuration, under Tools for a one-off job — and never as a new top-level
   item unless the client asked for one.
6. **The file editors are off**: `DISALLOW_FILE_EDIT` in `wp-config.php`. Removing
   the menu item leaves both screens open by address.
7. **Revisions are capped** (`WP_POST_REVISIONS`) before the client starts
   writing. One port handed over 1,439 revisions in 60 MB of table.
8. **Comments and pingbacks are off** where the site has no comments — in Settings
   → Discussion **and** on the existing entries, which keep whatever was set when
   they were created.
9. **The default category never comes back.** A site that does not use categories
   has its default renamed and its posts assigned deliberately; otherwise
   WordPress adds the default category to every post saved without one, and the
   cleanup lasts until the client next presses Update.

---

## 3. The editor and the page are the same value

This is the class that costs the most designer trust, because every instance looks
like the build is lying.

1. **A control accepts exactly what the server accepts.** One list of permitted
   units and functions, in one place, read by the panel and by the renderer. A
   control that offers `%`, `vw`, `pt` or `cqi` while the sanitiser drops them
   produces a canvas that shows a value and a page that does not — and the
   designer concludes the save failed. Where a unit is genuinely not allowed for a
   property, the control does not offer it.
2. **A numeric field is never `type="number"`** where the design may need
   `calc()`, `clamp()`, `var()` or `auto`. It is a text field with validation.
3. **The field parses what a person types.** `48` means `48px`; typing a unit
   after a number must not produce `4px8`.
4. **A value set at one screen is written at that screen and nowhere else.**
   Changing one side of the padding at one width must not write all four, and must
   not write the other six screens.
5. **An inherited value is shown as inherited** — as a placeholder, never as the
   screen's own filled value. A panel that shows the base value as though it were
   set at this width makes it impossible to see where a value actually lives, and
   makes "clear this screen" unusable.
6. **"Reset" names what it clears and clears all of it**, across every screen the
   panel wrote, and is offered whenever the panel has written anything at all.
7. **A panel hidden on some blocks is hidden by a declared condition**, block by
   block, and the condition is stated in the code. "Shows on every block" is the
   defect reported most often by designers: Layout, Position, Text and Border
   offered on a paragraph are four panels the designer must learn to ignore.
   Equally: hiding a panel must not take an unrelated one with it — one port hid
   Shadow by hiding Border.
8. **The editor sorts the way the page sorts.** A loop that orders by menu order
   on the site and by title in the canvas is the same defect as a wrong value.
9. **The preview device and the panel's screen agree, or the mismatch is on
   screen.** Where the design has more breakpoints than core has preview devices —
   it always does — the panel says which screen the canvas is actually showing.
   Two controls that each remember their own screen is a defect; one shared
   choice is the fix.
10. **A newly inserted block looks like something.** A fresh Group that is a 0px
    box with no layout picker is a block the designer cannot start from.
11. **Prove it per screen, in the canvas and on the page, for every value class
    the panel writes.** Set, read back, compare — the pair, not the attribute.

---

## 4. Nothing decorative is an empty box

The single largest recurring class across every port. It is already a
non-negotiable in the main file; these are the measurements that keep it honest.

1. **Zero empty containers in content.** A Group with nothing inside it, drawn
   entirely by CSS — a tick, a bar, a sparkline, a switch, a face, a diagram
   centre, an icon — is invisible in the editor and uneditable by definition. One
   port went 450 → 174 → 44 over three audits and still shipped with 134 more
   inserted by its own patterns, which is the point: the count must be taken
   **after** inserting every pattern, not on the pages that happen to exist.
2. **A pattern never inserts an empty box.** Count what the inserter puts on the
   page, not only what is already saved.
3. **The drawing is chosen by a control, not by a class.** Where a block draws one
   of several marks, the mark is an attribute with a picker. A hidden class
   deciding which drawing appears means the panel shows "nothing chosen" for most
   instances — one port: 227 of 324.
4. **Zero classes in "Additional CSS class(es)", and zero hidden classes written
   by patterns or PHP.** When two thirds of the core blocks in the content carry a
   theme class, the content is markup again and the audit cannot tell a live class
   from a dead one. Measure: classes in content ÷ core blocks in content, and the
   number of class names used by no CSS, PHP or JS.
5. **Layout is the block's layout attribute, not a wrapper class.** A container
   named `*-inner`, `*-stack`, `*-grid`, `*-row` is CSS doing a block's job.
6. **A composite the design repeats is one block or one synced pattern** — a
   timeline, a slider, a marquee, a rail, a stat card, a chart, numbered steps. A
   stack of Groups with classes is not a component, and the share of Groups in the
   content is the measurement: a page that is 41% Groups has no components in it.
7. **A shared section is a synced pattern, not a copy.** Copies drift, and nobody
   finds out until the client changes one of them.

---

## 5. Nothing hides content

1. **No mechanism may leave content invisible with no way back.** Reveal
   animations, tabs, folds and filters all fail this the same way: something new
   that the mechanism does not know about stays at `opacity: 0` forever. Every
   such mechanism has a failsafe — a timeout, a `no-js` path, and a rule that an
   element never stays hidden if the script did not run.
2. **A reveal never matches by substring.** Matching class names by `indexOf`, or
   running `str_replace` over a subtree, catches blocks nobody meant and misses
   blocks that were meant. Match the exact attribute the block carries.
3. **Animation is opt-in on the block, with a page switch and a site switch**, and
   it is visible in the editor. A fade that runs on 128 of 129 pages with no way
   to turn it off is not a design decision anybody made.
4. **Limits are not hidden.** A reveal that stops after N blocks or N characters
   will meet page N+1; either the limit is removed or it is reported where the
   designer can see it.
5. **A stagger that cannot tell siblings apart does nothing.** Prove the delay
   differs between the first and the last item, in a real loop, on the page.
6. **Anything that moves has a pause control and passes contrast while moving.**

---

## 6. Performance is a budget with numbers

1. **An asset loads on a page that contains the thing it styles.** Every section
   stylesheet on every page is the default outcome of a port and is never
   acceptable. Count render-blocking links on the heaviest page; one port shipped
   54.
2. **The panel's own stylesheet is part of the budget.** One shipped at 86.5 KB
   with 616 `!important` and 833 attribute selectors, render-blocking on every
   page. A stylesheet generated per block is generated once and cached, never
   rebuilt for every block.
3. **No front-end request fetches anything external.** A job board, a feed, an API
   — each is a scheduled job writing a transient, and the page reads only the
   transient. A cold cache must never make a visitor wait on somebody else's
   server.
4. **Query budget per page, measured.** Header and navigation are the usual
   offenders: a per-item lookup inside a menu walk turns one page into dozens of
   queries. Cache the lookup for the request at minimum, and persistently where
   the data is stable.
5. **The pattern list is not evaluated eagerly.** Registering patterns that each
   run a query at registration time is how a port reaches 141 queries and 1.58 MB
   of JSON on every editor load. `numberposts => -1` anywhere near a pattern is a
   defect.
6. **Every visitor gets the same build.** Checking whether the built CSS is stale
   only for administrators, or only under `WP_DEBUG`, means administrators and
   visitors see different pages — and the person who could notice is the one who
   cannot.
7. **A script is enqueued where it runs.** Translation runtimes and hook libraries
   loaded for scripts that never call them are render-blocking for nothing.
8. **A page-level transient is keyed on something bounded.** A transient per
   requested path is a cache an attacker fills.
9. **The build runs after every change to theme CSS or JS**, and the built file is
   what the page loads. A theme with no build step is minified only by the caching
   plugin, which means not at all on any environment where that plugin is absent.

---

## 7. The head belongs to the SEO plugin

1. **The theme writes no SEO.** No `inc/seo.php`, no title map, no meta
   description, no schema, no sitemap filter, no robots filter. Where the theme
   must add something the plugin cannot, it adds exactly that one tag and says so
   in the handover.
2. **The theme never overwrites a value a human typed into the plugin.** A filter
   that fills a description "when empty" must prove the field is empty, not assume
   it.
3. **The head is assembled once.** Rendering the page inside `wp_head` to look for
   something in it — an FAQ, a heading, an image — costs a second render per
   request and breaks any output buffer it did not open. Collect from the page's
   own render instead, and print on a later hook.
4. **A buffer is closed only if it is yours.** Compare the nesting level you
   opened at; closing whatever is on top corrupts whatever else opened one.
5. **Every indexable address has a title and a description**, read off the
   rendered page. Every non-indexable one — thank-you pages, gated pages, data-only
   types, parent pages with no content — carries its own `noindex`, not an
   environment-wide switch that will be turned off at launch.
6. **A refused page leaks nothing.** The 404 of an entry somebody may not read
   must not carry its title, its description or its canonical URL.
7. **Schema is complete or absent.** An Organization with a wordmark instead of a
   square logo, no `sameAs`, an empty telephone or a legal name typed into PHP is
   worse than none, because it validates.
8. **The social image has a real default**, and the type and dimensions in the
   markup describe the file that is actually served.

---

## 8. Output escaping and untrusted input

1. **Escape at output, with the function for the context.** `esc_attr` for an
   attribute, `esc_url` for a URL, `esc_html` for text, `wp_json_encode` for JSON —
   and **`esc_attr( wp_json_encode( … ) )` is not safe for a JSON blob in an
   attribute**, because an existing `&quot;` in the data is not re-encoded. That
   is a stored XSS a Contributor can reach; one port shipped it twice.
2. **Never `innerHTML` in an editor script.** The editor runs with the full
   capabilities of whoever opened it.
3. **A style attribute is not a free-text field.** CSS injected through a value
   reaches every visitor; an unclosed comment in one value wipes every rule after
   it. Parse the value, do not pass it through.
4. **SVG is accepted only through a sanitiser**, and the sanitiser is tested
   against the known bypasses — XML-RPC and other non-admin upload paths, nested
   escapes, `@import`, attributes on the root element, UTF-16 encodings. "Allow
   SVG for administrators" is not sanitising. Two ports shipped a sanitiser that
   passed its own tests and failed all five of those.
5. **Never trust a host from the request.** Rewriting content URLs using the
   requested host lets any visitor control what the page stores or serves.
6. **A binding or a field reader never takes an arbitrary key.** Bind to a named
   allow-list; a reader that accepts any meta key reads keys other plugins own.
7. **Security headers survive the cache.** A page served by the caching plugin
   exits before the hook that sends headers, so a signed-in developer sees all of
   them and a visitor sees none. Prove them on a cached response, signed out.

---

## 9. Content holds no addresses, colours or state

1. **No absolute URL in content, ever** — not the production domain, not the
   development host. The site's own pages through `home_url()`, theme files
   through `get_theme_file_uri()`, images by attachment id. Check the database
   after the port, not the templates: one port stored three development URLs in a
   single post and wrote a fourth on every insert.
2. **No root-relative path in markup, PHP or a block attribute.** It resolves only
   while the site is at the server root, and the failure is a 404 the client finds.
3. **No brand colour literal in CSS, SVG or content.** Tokens in `theme.json`,
   `currentColor` in marks, and the token name in content. An alpha hex written by
   PHP into post content is the same defect wearing a different hat.
4. **No state class in content.** A class the JavaScript toggles — `is-on`,
   `is-open`, `is-active` — saved into a block's markup is a state the client can
   leave behind and nobody can explain.
5. **Nothing a client must change is a constant in PHP.** Portal and form ids,
   job-board links, a legal name, the words at the end of an entry, a CTA
   destination — each is an option, a field, or content. A change that needs a
   deploy is a change the client cannot make.
6. **Code never looks a term up by its name.** Names get edited. Use the slug or
   the id.
7. **Order is a field the client controls.** A new entry must not land first
   because `menu_order` defaults to zero; give the type an order and a way to drag
   it, or order by something meaningful.
8. **Text and its link agree.** A link whose words name one page and whose href
   points at another is a defect no validator catches.

---

## 10. Theme territory ends where the client's work begins

1. **A plugin's job is not the theme's.** Tracking and consent, redirects,
   accounts, a job board, custom code injection, an SEO panel — each belongs in a
   plugin or a plugin's settings. In the theme they are lost at the next theme
   change and invisible to anyone auditing the site.
2. **One registration place per kind of thing**, named in the handover.
3. **No dead code at handover** — no filters for a plugin that is not installed, no
   helper nothing calls, no second version of a helper that exists. One port
   finished with 36 copies of one call, 17 generic render filters and two version
   helpers.
4. **A comment says what the code does and why.** No date, no person's name, no
   client name, no audit or ticket reference — that history belongs in the commit
   message. CSS and JS comments are served to every visitor, and a comment that
   names a client in a stylesheet is a disclosure, not a note.
5. **Comments are true at handover.** A comment naming a file that was removed, a
   plugin that is now installed, or a state that has changed is worse than no
   comment.
6. **Translations are regenerated with the last string.** A `.pot` missing the
   strings added this week means another language is missing them permanently.
7. **The README and handover notes exist** and name: what is deliberate, what a
   core update can undo, every screen the theme adds, every capability it changes,
   and every scheduled job it creates.

---

## 11. The leftovers

Walked list by list in wp-admin before handover, each with its count written down:

- trashed entries of every type, auto-drafts, orphaned rows whose type was cut
- entries that are published and empty — one port shipped 54 of 76 press pages
  with no text and no link, all of them listed on a public index
- revisions, and the cap that stops them coming back
- term counts that no longer match, and terms nothing uses
- media attached to nothing, and media attached only to trashed entries
- templates and template parts saved in the database over the theme's own files
- patterns registered and used nowhere, and patterns whose section no longer exists
- scheduled events left by a job that no longer exists
- a template the site can never show, still offered in the Site Editor
- queued pingbacks on entries that should not have had comments open

---

## Proof sheet

A rule with no measurement is a rule that will be believed and wrong. One line
each; run them from the project root with WP-CLI where it exists.

| Rule | Measurement |
|---|---|
| §1.2 roles | sign in as each role; list every screen, panel and field reached |
| §1.5 REST doors | fetch collection, single, `_fields` and `?search=` signed out, per type |
| §2.2 GET never writes | hash the relevant tables, fetch every public URL twice, hash again |
| §3.1 units | set each permitted and forbidden value; compare canvas computed style with the served attribute |
| §3.5 inherited | set one screen only; read every other screen's field and its placeholder |
| §4.1 empty boxes | count `<!-- wp:group … --><div …></div><!-- /wp:group -->` across all content, then again after inserting every pattern |
| §4.4 hidden classes | classes in content ÷ core blocks in content; and each class name grepped in CSS, PHP, JS and the database |
| §4.6 composites | share of `wp:group` in all blocks, per page |
| §5.5 stagger | computed delay of the first and last item of a real loop |
| §6.1 assets | count render-blocking `<link>` on the heaviest page |
| §6.4 queries | queries per page for the header alone, uncached |
| §7.5 titles | every sitemap address: title and description read off the rendered page |
| §7.8 social image | fetch the image named in `og:image`; compare its real type and size with the markup |
| §8.7 headers | fetch a cached page signed out; list the security headers present |
| §9.1 absolute URLs | search the database for every host the project has ever used |
| §9.3 colours | grep CSS, SVG and content for hex and `rgb(` literals in the brand set |
| §10.4 comments | grep CSS and JS comments for dates, names and client words |
| §11 leftovers | the counted walk above, written into the handover |
