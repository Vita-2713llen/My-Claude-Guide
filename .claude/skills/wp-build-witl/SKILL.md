---
name: wp-build-witl
description: "The playbook for building a client's CONTENT site as a WordPress block theme from an approved design export — a publisher, catalogue or practice site with no store, whose client edits every page themselves, reviewed round after round by the designer who owns the design system and by the client's own fix sheets. Use it when starting such a project, when planning a phase (tokens, content model, sections, the editing surface, forms, content rounds, SEO, deploy, launch), when deciding whether a value is a field or content, and when a build is about to repeat a mistake this one already paid for. Triggers in Ukrainian too: «новий проєкт на вордпресі», «з макета у вордпрес», «як ми це робили», «план проєкту», «що врахувати», «щоб не повторити помилки», «клієнт сам редагує», «сторінки з патернів», «раунд правок», «фікс-шит», «залив на дев», «готуємось до запуску», «зламалось після фікса». It is the hub: the ten laws that cost real days, the phases in order with the decision each one needs, and a reference per subject — process, content model, client editing, layout, design fidelity, hosts and caches, SEO and launch, regressions."
---

# Building a client's content site, from a design export

Distilled from one full build: a publisher's site — five books, a collections
taxonomy, thirteen designed pages, four forms, no store — ported from an
approved design export into a block theme, reviewed by the designer who owns the
design system and then by the client's own fix sheets, round after round, and
handed to a client with no developer. Every line below is a mistake that was
made once and cost between an afternoon and three days.

Read this file at the start of a project and at the start of each phase. Open the
reference for the subject you are actually in. Where a sibling skill owns a
subject, it is named — do not re-derive it here.

| When | Load |
|---|---|
| "it does not work" / before saying "fixed" | `wp-verify-change`, then `references/hosts-and-caches.md` |
| anything the client must be able to change | `references/client-editing.md`, `wp-client-editable` |
| measuring the build against the design | `references/design-fidelity.md`, `design-port-fidelity` |
| a bug one of our own fixes made | `references/regressions.md` |
| working a designer's review or a client fix sheet | `references/process.md` |
| post types, taxonomies, fields, pages, media | `references/content-model.md` |
| spacing, specificity, bands, sticky, overlays | `references/layout-laws.md` |
| Local vs dev, caches, builds, content pushes | `references/hosts-and-caches.md` |
| metas, schema, redirects, sitemaps, going live | `references/seo-and-launch.md`, `wp-deploy-and-launch` |
| the client's handover guide | `wp-client-docs` |
| the first port of a static design | `html-to-wordpress` |
| a store, prices, filters, cart | not this playbook — `wp-build-playbook` |

## The ten laws

**1. The pattern is not the page.** Pages are stored expanded in `wp_posts`, and
then cut into **synced patterns** with overrides — so a page row can be nothing
but `<!-- wp:block {"ref":N} /-->` per section. Editing `patterns/home-*.php`
alone changes nothing a visitor sees. Building a page is three steps (write the
pattern, seed the row, cut it into synced patterns), and any pass that moves a
value must walk `patterns/`, `parts/*.html`, `templates/`, the `wp_block` rows,
the `page` rows, every CPT row, **and** the PHP that generates section markup.
`references/content-model.md`.

**2. A look is a registered block style, a panel value, or a block — never a
class.** This was the client's stated main rule and it held for the whole build:
a hardcoded class is invisible to the person editing the page. Also: a block may
wear exactly **one** `is-style-` token, so a second family of modifiers
(backgrounds, surfaces) is an **attribute** with its own panel, not a second
class. And before quoting new CSS, check whether the panel already says it —
crop, ratio, radius, width per breakpoint usually already exist.
`references/client-editing.md`.

**3. Facts are fields; prose is the page.** The test is not taste, it is **what
else reads the key**. One reader — move it onto the page. Two — leave it on the
record and make the route to it obvious. A meta write to a field that is read
only when a page is *seeded* reports five clean edits and changes nothing a
reader sees; that cost a whole text round. `references/content-model.md`.

**4. wp-admin is half the build, and the canvas lies in its own ways.** The
client edits every page, so a section that renders on the front end and has lost
its layout, its preview or its ink in the editor is broken, not imperfect.
`position: sticky` becomes a real downward shift there; a synced-pattern overlay
makes every page canvas inert whatever the theme does; a PHP block reads the
database, so unsaved values must be sent to the render or the client watches
nothing happen as they type. Measure in the page, the CPT post, the pattern and
both parts. `wp-verify-change` §4, `references/layout-laws.md`.

**5. The file you edit is not the file that is served.** The theme enqueues
`.min.css`; an edit does nothing until the build runs. A `block.json` stylesheet
is versioned against the WordPress version, so edits never reach a warm browser
until every asset is stamped with `filemtime`. CSS is split per block and per
page family, and **where a sheet prints decides the look** — a dependency cannot
fix print order. `references/hosts-and-caches.md`.

**6. Editor-side wiring is this kind of theme's invisible defect.** An admin
panel enqueued from a path nothing serves, a localised object under a different
name, a zero-byte `editor.css`: every one of them leaves the front end looking
perfectly normal while the client has no controls at all. When the designer says
"the admin is broken", check the wiring of the editor's own JS and CSS first,
and check that every asset's `?ver=` is a ten-digit number.

**7. Two hosts, three caches, and no shell on the one the client looks at.** The
code is one tree; the databases are not synced. A claim about records names the
host it was counted on. On the deployed host a check is not done until the same
page has been read **twice** — with a cache-buster (what the code renders now)
and plain (what a visitor gets) — because a page cache can still hold pre-fix
HTML after a settings write that no post save invalidated. And every "done"
names the host it is true on. `references/hosts-and-caches.md`.

**8. Everything record-driven is tested at one, at the design's count, and at
three times it.** The design draws one author; the client adds a second the
first week. A pinned `howMany` in a pattern silently caps a grid whatever the
flags say. This binds the **sidebar** too: a control whose height grows with the
catalogue is the same defect as a band that only looks right at the design's
count. `references/layout-laws.md`.

**9. The guide outranks the export, and a deviation is a decision said out
loud.** The house style guide wins over a per-project export value; name the
conflict in one line and take the guide's number. The other way round, a fix
that changes an approved value — removing a photographic treatment, making
spacing consistent across pages already signed off — is a **decision**: make it,
flag it as a deviation in that round's doc, and write down the two lines that
restore the original. `references/design-fidelity.md`.

**10. A bug your own fix introduced is an item of its own, written down in the
same turn.** Three shapes count: something that worked before this turn no
longer does; the fix holds where you measured and fails on the other host / in
the canvas / signed out / at N+1; the fix needed a second repair. Each gets an
entry in `docs/REGRESSION-LOG.md`, its rule promoted into the skill that owns
the subject, and one line in the report beside the item it came out of.
`references/regressions.md` — read it **before** a fix round.

## The phases, and the decision each one needs

**0 — Intake.** Establish in writing: which rendering of the design is the
authority (the viewer, not the export folder on anyone's desktop), what the
house style guide is, what the client's content sources are, and **who decides
what**. Typically the designer owns the design, the look and the process; the
client owns copy, prices, brand assets, legal pages and anything with a licence;
you own the code and decide neither of the other two's business. Write down
what is **out of scope and stays out** — a blog the export switches off, a shop
page drawn as "coming soon" — or every later audit proposes building it again.

Decide at hour one: everything the client sees is in **their** language (admin
labels, help text, seed rows, content), your notes are in whatever language you
and the designer speak, and all code comments are English.

**1 — Tokens and the style guide.** Build `theme.json` from the design system's
tokens, not from measurements. Record which side each value came from. Every
typographic and spacing step is a token; so is every size and weight that a
block style states, or the client has an interface to the palette and to nothing
else. `references/design-fidelity.md`.

**2 — Content model.** Decide **once** whether a collection is a post type or a
taxonomy, knowing the price: a taxonomy means term meta, a term screen, and
bands that draw their own markup because no core block loops terms. Everything
the client types, uploads or owns is registered where it survives a theme
switch. `references/content-model.md`.

**3 — Sections and pages.** One block per section, not one per page. Pages hold
synced patterns with overrides — so any code reading `post_content` must follow
`core/block` refs or it silently sees nothing. Decoration the client can move is
a **block**, not a pseudo-element: fix an editor symptom with a better block,
never by taking the block away. Seed pages with headings over **empty**
paragraphs, and make the unwritten state look like the design's empty state
rather than like a page with pieces missing.

**4 — The client's editing surface.** Not a later pass: the panel, the styles,
the labels and the live previews are the deliverable. Every meta key a template
draws needs a labelled box; every control that moves into a block needs a route
back from the other screens that show the same value; every admin label names
the thing the screen actually shows. `references/client-editing.md`.

**5 — Forms and integrations.** Every form is a **block with a form picker**,
never a shortcode in content. Start the integrations early: half are blocked on
the client's own credentials, and that is the commonest reason a launch date
slips. Name each blocker in writing the day you find it. A form's body lives in
the plugin's own properties, not in `post_content`.

**6 — Content rounds.** The client's fix sheet is the authority for facts and
wording; where no sheet says anything, the field is left **empty**. Prices and
copy in an older package PDF are stale against a newer facts sheet — say which
source won. Anything defensible but unlisted is backed out and written down,
not shipped. `references/process.md`.

**7 — Review passes.** Each pass ends in a dated `docs/` file with one line per
item: what was wrong, what changed, which host it was seen on. Read the newest
before starting the next. Know your instruments: on a site with a scroll reveal,
a QA tool measures mid-animation and invents hover, focus and contrast bugs.
`references/design-fidelity.md`, `references/regressions.md`.

**8 — SEO.** Activating an SEO plugin hands it the whole head — and on a site
whose pages are pattern references there is no prose for it to read, so every
inner page's description disappears silently. Type the titles and descriptions,
every one. `references/seo-and-launch.md`.

**9 — Deploy to dev.** Code travels; content, settings, menus, plugin options,
uploads, redirects and block attributes do not. Write every content push as a
re-runnable script keyed by **slug**, never by id, that compares before it
writes. `references/hosts-and-caches.md`, `wp-deploy-and-launch`.

**10 — Launch and handover.** The indexability switches are not all in the
database — an environment constant can out-vote `blog_public`. The client's
guide and the activation checklist are deliverables, not an afterthought.
`references/seo-and-launch.md`, `wp-client-docs`.

## How the knowledge is kept

Three places, with different lifetimes, and the distinction is what makes any of
this reusable:

- **`docs/*.md` in the project** — state: what was decided, what each round
  closed, what is open, what the client owes. Dated, append-only in spirit. The
  next session reads these instead of re-deriving.
- **`docs/REGRESSION-LOG.md`** — bugs this project made while fixing other
  things, newest first, each ending in a rule, written as the repair is made.
- **This skill and its siblings** — the rules themselves, generalized. A rule
  that lives only in a project doc dies with the project.

A decision the designer or the client made — especially one that **reverses** an
earlier decision — is written down with its date and its consequence. On this
build the sitemap question was settled four times in four directions because the
reasoning was in chat and not in a file.

## Reporting

Result first, in a sentence or two. Then what is open and needs a decision. Per
item, one line: what was wrong, what changed, **which host it was seen on**.
Name what you did **not** check. Leave out the investigation and the rejected
approaches — one line each if they matter. The designer is reviewing the work,
not reading a report.
