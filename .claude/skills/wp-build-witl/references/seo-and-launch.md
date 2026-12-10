# SEO, and the switches that decide whether a launch is crawlable

`wp-deploy-and-launch` owns deploys generally. This is what an SEO plugin and a
launch cost on a site whose pages are pattern references.

## Activating an SEO plugin takes the whole head

A theme that prints its own description and social tags should stand down the
moment a plugin is active — correct, and the consequence is brutal on this kind
of site: the plugin reads its description off the excerpt and the content, and a
page's content here is **only synced-pattern references**. There is no prose to
read, so 7 of 8 pages lost `description`, `og:description` and
`twitter:description` the instant the plugin was activated. **The loss is
invisible** — the pages render fine and the titles are right.

So: **type the titles and descriptions, every one**, from what that page
actually says, with a re-runnable script that leaves a typed value alone and
treats a variables-only value as unwritten. Keep the home pair in step with the
plugin's own home fields. Then curl each page and grep for
`<meta name="description"`.

A bridge filter that feeds the plugin prose is a tempting repair and was
removed: it overrode the plugin's own templates for nothing once every entry had
a typed value, it cost a **second full render** of the page in the head, and its
fallbacks read the record with nothing asking whether the reader may see it — so
a password-protected page described itself in its own words.

What is worth keeping in the theme is only the guards: blank the description and
noindex an entry while a password is required.

## Three more things about such a plugin

- **Settings live in hyphenated options** (`…-options-titles`, `-general`,
  `-sitemap`). Writing the underscored name saves a row the plugin never reads.
- **Schema for a custom type does not auto-render.** The plugin whitelists
  Article-shaped types and returns false for anything else, so a post-type
  default of `book` or `person` prints no JSON-LD at all. This is not a
  free-vs-Pro difference. The answer is a **schema template** per post type,
  filled with custom-field variables and applied by a display condition —
  seedable, re-runnable, and reporting a hand-edited template as kept.
- **A custom-field variable is a raw meta read.** When a field becomes a
  relationship (a list of ids), the template silently loses it. Write a derived
  single-value key on save and point the template at that — and **read the
  JSON-LD back**, because schema fails silently and the page looks perfect.
  An empty variable makes the plugin drop the whole surrounding object, which is
  what you want: no broken author node on records with no author.
- **Records that cannot be indexed can still be published as 404s.** If a type's
  single pages are refused, no schema can attach to them and their sitemap
  section must be switched **off**, or the day the sitemap goes on it lists
  404s.

## Redirects

- **A redirect's destination is sent exactly as typed.** A relative `library/`
  becomes `Location: http://library/` — a host called "library". Build the
  destination with `home_url( '/…/' )` at the moment the rule is written, which
  also makes it right on whichever install created it. The **source** side is
  relative and correct that way.
- Delete any earlier relative rule for the same source before inserting.
- Load bulk redirects from a CSV with a loader, never by hand; and remember an
  attachment sharing a slug steals the address.
- Records the client wants kept but not sold become **drafts at their old
  slugs** plus a 301. A draft at a slug does not take the address away from the
  rule. Never publish one "to fix a 404".

## The sitemap, and the three switches

This was settled four times in four directions on one build, which is the
argument for writing decisions down:

- A plugin **does not honour `blog_public`**: activating it served a full
  sitemap index on a deliberately closed demo host, listing every page and
  record.
- Removing the module was the right call and the wrong mechanism — it reads as
  "the sitemap is missing" in QA, and nothing but somebody's memory would have
  switched it back on at launch.
- A theme guard that 404s every sitemap address while `blog_public` is 0 is the
  honest version. It was then deleted at a review's request, so the protection
  is a plugin setting again and nothing in the theme covers for it.

**The rule that survives all of that:** on any reachable host meant to be
invisible, the sitemap module is **out** — switching it on publishes the host's
full address list to any crawler. Decide with the exposure said out loud, and
record which way it went.

When switching it on, the **order matters**: module on, then Settings →
Permalinks → Save (without it the rewrite rules are not written and every pretty
URL still 404s), then a 301 from `sitemap.xml` to the index the plugin actually
serves, because that is the address an audit checks. Flush rewrites in a
**separate** command — a flush in the same run as the module toggle can fatal.
Then fetch anonymously, with a cache-buster **and** plain, and count what is
listed.

## Indexability at launch

- `blog_public = 1` in the database, **and**
- `define( 'WP_ENVIRONMENT_TYPE', 'production' )` on the production host, because
  an environment guard forces `blog_public` to 0 for every environment type that
  is not production and sends `X-Robots-Tag: noindex, nofollow` as well. Miss it
  and the launched site stays closed whatever the database says.
- Expect **no canonical** while the site is noindex — the plugin removes it on
  purpose. It comes back when the site is indexable; re-measure then rather than
  hunting a bug now.
- `robots.txt` is not the block: a current WordPress no longer writes
  `Disallow: /` for a closed site, so the protection is the header.

## What a deploy does not carry

Code travels. None of this does, and every item here cost a round:

- Plugin **options and modules** (SEO settings, breadcrumb separator, page-cache
  configuration), and the **redirect table**.
- **Menus**, and the **header and footer template parts** — they are real block
  markup in the database once saved.
- **Pages, synced patterns, CPT rows, terms and term meta**, block attributes
  typed into a pattern, and anything the client has edited.
- **Uploads**, attachment ids, and anything pointing at one (logos, covers,
  social images).
- **Form bodies and recipients.** The recipient lives in each form's own
  settings, so a form on the deployed host can be mailing the site admin while
  local mails the client. And a test submission through a live integration
  creates a contact in the client's CRM — mark the test in the name, not only in
  your summary.
- **Head/body code fields**, analytics ids, portal ids.
- A **class rename in the theme is a content migration on every host**: run it
  there too, over every place named in `references/content-model.md`.

Keep a running checklist file for this in the project, because the list is
discovered, not remembered — and at launch it is read by whoever is awake.
