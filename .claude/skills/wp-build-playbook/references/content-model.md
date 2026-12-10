# Content model, imports, media

## Theme or plugin

Asked "theme or plugin?" about anything the client types, uploads or owns, the
answer is **plugin**: post types, taxonomies, their fields and their admin
screens survive a theme switch there. The theme keeps only what draws.

Data that is not really a post stays out of the post table altogether. Imported
reviews carrying a source, a rating, a condition, tags and a pre-approval flag
are rows in their own plugin's tables — a CPT would have meant a taxonomy per
column and no way to filter honestly.

Anything repeated record by record belongs in one place instead: an author's
photo and credentials on the user, a standing disclaimer in one function, a read
time **counted** rather than typed. The client was updating an author photo on
every single post before this was noticed.

## Fields the page reads must have a labelled box

Every meta key a template draws needs a field the client can see and edit. One
build drew "Other Info" from two keys and only one of them had a box — the other
was filled by an import and invisible to everyone, so nobody could correct what
the page printed. When you remove such a key, keep the reader as a fallback (an
import can write straight to that row again) and re-check it after every import.

`wp-client-editable` §5 is the full field-or-content decision.

## Importing from a legacy CMS

- **Clean imported copy on output, never in the database.** Keep the untouched
  original in a file in the repo. A cleaning pass that rewrites rows cannot be
  undone, and the client's own wording is evidence.
- A boilerplate paragraph that about a third of the records end with (a legal
  note, a disclaimer) is **stripped on output and printed once** from a function
  the client can override in one place. A new phrasing of it needs a pattern
  added, so check for stragglers after each import.
- A legacy export leaves **draft stubs**: records with the client's own names and
  nothing else. They are exactly the names a client file uses, so a naive name
  match prefers them over the canonical posts — and linking one makes the content
  vanish from the page. Build lookups from **published** records only, then fall
  back to a short, hand-written alias map.
- Names in the client's file and names in your records do not line up by
  themselves ("Honey" vs "Honey — Organic"). Matching needs that alias table, and
  the symptom of not having one is a section that silently shows nothing.
- An import that writes an id array writes **strings** (`array_map('strval',…)`),
  or every `LIKE`-based reader goes blind (`references/store.md`).
- A name the client lists but you have no page for still gets a record, with its
  flags off, so the row can print the name as plain text and nothing else
  changes. Do not leave a gap and do not invent a page.
- Design-seeded placeholder posts are **not** the client's content. Once the real
  export lands, the seeds are a liability: each later audit proposes deleting
  them and someone has to decide again. Decide once, write it down, keep them as
  drafts if the designer says so.

## Withdrawn records

Products and pages the client wants kept but not sold become **hidden drafts with
their old slugs**. A draft at a slug does not take the address away from a
redirect rule — a signed-out request 404s and the rule fires. Never publish one
"to fix a 404".

## Reviews, testimonials and user-generated content

- Two sources (a review platform's feed and letters that arrived by email) are
  one body of data with a `source` column, and **which source a section shows is
  one setting in the plugin**, never a second control in the theme.
- A star floor ("show 4 and 5 only") has to account for records with **no**
  rating: emailed letters carry 0, which means "no stars given", not "zero
  stars". They must pass the floor.
- A public endpoint that honours a hand-picked list must **sign** the list, or
  invented ids become a way to read anything; unsigned requests fall back to the
  floor.
- "Featured" is a lead, not a gate: once everything is reachable, a featured flag
  that also filters hides the rest of the corpus. Decide which it is and say so
  in the admin.
- Tags and conditions detected from the text are a convenience, not a truth — let
  the client edit the row, and never let the detector undo an edit.
- Which records get a page of their own is decided by **source**, not by a
  visibility flag: a platform review opens in its card, an emailed letter gets a
  page.

## Before/after and other photo sets

A paired-photo set is its own record type, shared by products and condition
pages. Two things cost a day each: **half the client's photographs need a crop or
a split before they are usable** (strips of three, portraits with the wrong
aspect), and a preview row must show the **first, middle and last** photograph —
slicing the first three showed three identical "before" shots the moment the sets
grew.

## Ordering

Terms order by a meta value, a post type by `menu_order`, and both are dragged in
the admin — two mechanisms, two files, both renumbering from 1. Remember that the
order is **data**: it does not travel in a commit.

## Media

- If the theme converts uploads to WebP, the attachment's file record must point
  at the **WebP the metadata describes**, or core refuses to build a `srcset` at
  all (it will not mix formats in one set). An import that replaces a file has to
  update the record, including `original_image`.
- **`og:image` must be an original PNG/JPEG**, served by a filter — no social
  scraper renders WebP, and none renders SVG.
- An **email** header image must be the original PNG too: Outlook renders neither
  WebP nor SVG.
- **Alt text lives in two places** — the media library field and the markup inside
  `post_content` — and the markup wins on output. Audit both, then re-fetch a
  page and read the rendered alt.
- Decorative marks beside their own heading keep `alt=""` **on purpose**. Write
  that down, or the next alt audit fills them and doubles every subheading for
  the people alt text is for.
- A one-shot backfill (icons, alts, normalised fields) runs on `admin_init`
  behind an option flag, so each host fills itself once after deploy. To redo it,
  delete the option.

## Admin wording and seed data

Everything on the client's screens is in the **client's** language: labels, help
text, empty states, and the test rows you leave behind. Give a seed row a name
that says what it is (`QA Test (2 stars)`) and a body that says what to do with
it. `wp-client-editable` §9.
