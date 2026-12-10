---
name: wp-build-playbook
description: "The playbook for building a client's site as a WordPress block theme — usually with WooCommerce, from an approved design, for a client who edits every page themselves. Use it when starting such a project, when planning a phase of one (content model, store, store filters, imports, integrations, review passes, launch), when deciding who owns a number or a decision, and when a build repeats a mistake an earlier project already paid for. Triggers in Ukrainian too: «новий проєкт на вордпресі», «починаємо сайт», «з макета у вордпрес», «як ми це робили», «план проєкту», «що врахувати», «щоб не повторити помилки», «клієнт сам редагує», «магазин на вукомерс», «перенос зі старого сайту», «готуємось до запуску». It is the hub: the ten laws that cost real days, the phases in order with the decision each one needs, and a reference per subject — store, content model, layout, hosts and content sync, integrations."
---

# Building a client's WordPress site, from a design

This is distilled from a full build: a 60-product WooCommerce store ported from a
legacy CMS into a block theme, reviewed six times by the designer who owns the
design system, handed to a client with no developer. Everything here is a mistake
that was made once and cost between an afternoon and three days.

Read this file at the start of a project and at the start of each phase. Open the
reference for the subject you are actually in. Where a sibling skill owns a
subject, it is named — do not re-derive it here.

| When | Load |
|---|---|
| "it does not work" / before saying "fixed" | `wp-verify-change` |
| anything the client must be able to change | `wp-client-editable` |
| measuring the build against the design | `design-port-fidelity` |
| commit, push, migrate, go live | `wp-deploy-and-launch` |
| working a list of reported items | `references/process.md`, plus the project's own pass skill |
| regressions, git in a shared checkout, reporting | `references/process.md` |
| writing the client's handover guide | `wp-client-docs` |
| the first port of a static design | `html-to-wordpress` |
| products, prices, bundles, cart, checkout, filters | `references/store.md` |
| post types, imports, reviews, media, alt | `references/content-model.md` |
| spacing, rails, blending, rows, footers | `references/layout-laws.md` |
| local vs dev vs live, caches, content sync | `references/hosts-and-sync.md` |
| email, chat, reviews, payments, shipping platforms | `references/integrations.md` |

## The ten laws

**1. Verified means run, on the host it is claimed for.** Not read, not
`git diff`-ed, not reasoned about. On this build the font-size presets were
proved correct from `theme.json`, the settings payload, the generated CSS and
core's own constant — and the control was hidden by the panel's own stylesheet
and never appeared on any screen. *Correct data that reaches no screen is the
house failure of this kind of project.* Open the screen.

**2. wp-admin is half the build.** The client edits every page, so a section that
renders on the front end and has lost its layout in the editor canvas is broken,
not cosmetically imperfect. The designer asked twice before this was taken
seriously. The canvas has its own cascade, its own overlay and its own
pointer-events rules — `wp-verify-change` §4.

**3. One source for every number, every name, every threshold.** A free-shipping
figure typed into copy, a bundle price typed beside its members, a category name
typed into a button: each drifted within a fortnight. Copy writes a token
(`{free_shipping}`), prices are computed from members, the name is added at
render. Where a number must be a decision (a shipping ceiling for schema, a tax
rate), it is a **visible setting** with the client's figure in it, never a
constant in code.

**4. The design system is the authority, not the mock's pixels.** Buttons,
links, spacing steps and the section rhythm come from the style guide and are
real components (`register_block_style()` + custom properties), so a variant is
colours only and the client sees it by name. A page built by measuring the mock
will not keep the rhythm — and "make the spacing consistent" afterwards changes
pages the client already approved, which makes it a decision, not a fix.

**5. Everything repeated is tested at N+1 and at zero.** Clone the last row and
look; empty the list and look. A fixed width, a `+ ` separator, a missing
`flex-basis`, a last-child margin: all correct at the shipped count, all broken
when the client adds one. `references/layout-laws.md`.

**6. Content and settings do not travel with a code push.** The repository
carries code. Pages, block attributes, templates, products, reviews, menus,
uploads, redirects, plugin options, shipping and payment settings do not. Every
"done" names the host it is true on. `references/hosts-and-sync.md`,
`wp-deploy-and-launch` §2.

**7. The requirements document decides the scope; the client's live site is
evidence, not a brief.** A taxonomy their old site shows and the requirements do
not name is worth **reporting**, not building. The one exception is an address
their standing search traffic lives on — say so and ask. And when the brief is
met, **stop at the integration line**: email wording, discount percentages,
brand assets and a sending domain are the client's content, changed in the
platform's own UI. Flag a real contradiction once and leave it.

**8. A bug your own fix introduced is an item of its own.** Log it, with the
rule it yields, and promote the rule into the skill that owns the subject. Three
shapes count: something that worked before this turn no longer does; the fix
holds where you measured and fails on the other host / in the editor / signed
out / at N+1; the fix needed a second repair. `review-pass` →
"When the fix makes a new bug".

**9. You are not alone in the checkout, the database or wp-admin.** The designer
edits dev while you work; other sessions commit to the same working copy and
share the same local database. So: read a record before writing it, prefer the
narrowest call (a collection PUT is the whole collection, not a patch), never
`--amend`/rebase/`reset`/`commit -a`, and before pushing content re-render the
target page to see whether anything needs sending at all.

**10. Say what you did not check.** A report that reads "all fixed" and silently
omits wp-admin, the other host or the empty state is how the same list comes
back a week later with «і це теж не зроблено».

## The phases, and the decision each one needs

**0 — Intake.** Establish, in writing: what the requirements document is, what
the design system is, what the client's data file is, and **who decides what**.
On a typical build the designer owns the design, the look and the process; the
client owns copy, prices, brand assets, tax, courier accounts and anything with
a licence; you own the code and must not decide any of the other two's business.
Write this into the project's docs — it settles a dozen later arguments.

Also decide, at hour one, the language policy: **everything the client sees is
their language** (admin labels, help text, seed data, content), while your notes
and docs are in whatever language you and the designer speak, and **all code
comments are English**. A Ukrainian string in wp-admin is a defect to a US
client.

**1 — Tokens and the style guide.** Build `theme.json` from the design system's
own tokens, not from measurements. Every typographic step and spacing step is a
token. If the design system ships a style-guide page, it is the contract — read
it before changing any button or spacing value.

**2 — Content model.** Decide theme vs plugin **once**: everything the client
types, uploads or owns is registered in a **plugin** (it survives a theme
switch); the theme keeps only what draws. Review data that is not a post
(imported reviews with a source, a condition and tags) belongs in its own
plugin's tables, not a CPT. `references/content-model.md`.

**3 — Sections.** One block per section, not one block per page, so the client
can reorder, hide, duplicate and delete. Pages hold **synced patterns** with
overrides — which means any code reading `post_content` must follow `core/block`
refs or it silently sees nothing. Every data-driven section gets a hand-picked
list (draggable, never a token field) *and* a notice saying what happens when
nothing is picked. `wp-client-editable` is the full contract.

**4 — The store.** `references/store.md`. The client's product file is the
authority for prices, sizes, weights, SKUs and SEO — matched by SKU, never by
the IDs in it, and diffed against the **database**, not against the previous
version of the file.

**5 — Integrations.** `references/integrations.md`. Start them early: half are
blocked on the client's own credentials, and that blocking is the single most
common reason a launch date slips. Name each blocker in writing the day you find
it.

**6 — Import.** Imported copy is cleaned **on output**, never in the database,
and the untouched original is kept in a file. A legacy CMS leaves draft stubs,
duplicate names and integers where strings belong — `references/content-model.md`.

**7 — Review passes.** The project's own `review-pass` skill. Each pass ends in a
`docs/` file with one line per item: what was wrong, what changed, which host it
was seen on. Read the newest before starting the next — the state is written
down so the next session does not re-derive it.

**8 — Addresses and SEO.** Every old URL that has standing traffic gets a
redirect, loaded from a CSV by a loader, never typed in by hand; an attachment
sharing a slug steals the address. Permalink bases, metas and redirects live in
the SEO plugin's database and do not travel with a push.

**9 — Launch.** `wp-deploy-and-launch` §7. Expect the live site to need its own
accounts for anything SaaS — a dev store cannot simply be repointed.

**10 — Handover.** `wp-client-docs`. The client's guide and the activation
checklist are deliverables, not an afterthought; write them while the build is
fresh.

## How the knowledge is kept

Three places, with different lifetimes, and the distinction is what makes any of
this reusable:

- **`docs/*.md` in the project** — state: what was decided, what each pass
  closed, what is open, what the client must answer. Dated, append-only in
  spirit. The next session reads these instead of re-deriving.
- **`docs/REGRESSION-LOG.md`** — bugs this project made while fixing other
  things, newest first, each ending in a rule.
- **This skill and its siblings** — the rules themselves, generalized, with the
  project detail stripped. A rule that lives only in a project doc dies with the
  project.

When a project teaches something that would be true on the next one, it belongs
here. When it is only true of this client, it belongs in the project's docs.

## Reporting

Result first, in a sentence or two. Then what is open and needs a decision. Per
item, one line: what was wrong, what changed, **which host it was seen on**.
Leave out the investigation and the rejected approaches — offer them in one line
if they matter. The designer is reviewing the work, not reading a report.
