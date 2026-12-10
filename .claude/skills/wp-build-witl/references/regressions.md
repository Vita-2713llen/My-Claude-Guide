# Regressions: a bug our own fix made

Two things live here: **the loop** — what counts and what has to happen in the
same turn as the repair — and **the catalogue**, the regressions this build
already paid for, reduced to the rule each one yields.

Read the catalogue *before* a fix round, not after. It is sorted by the shape of
the trap, because the next regression will rhyme with one of these shapes long
before it repeats a specific bug.

## What counts

1. Something that worked before this turn no longer does.
2. The fix holds where it was measured and fails somewhere else — the other
   host, the editor canvas, signed out, at N+1 records, on a page finished
   earlier.
3. The fix needed a second repair. The first repair's own failure is the bug.

**Not** a regression: a slip caught before the file was saved, or anything that
never left the working tree. This is for defects that reached a rendering.

## The loop — in the same turn as the repair

1. **Write the entry** in the project's `docs/REGRESSION-LOG.md`, newest first,
   five lines and no more: what was being fixed · what broke and where it shows ·
   how it was found · the **rule**, phrased as an instruction · where that rule
   now lives.
2. **Promote the rule** into the skill that owns the subject (table below) and
   into a project memory. A rule that lives only in the journal is a rule nobody
   reads — the next session loads the subject skill, not the journal.
3. **Add a line to the catalogue below** when the rule would be true on the next
   project. If it is only true of this client, it stays in the journal.
4. **Say it in the report**, one line, beside the item it came out of. Reported
   silently as "fixed", the same shape returns a month later.

Deferring any of this to "the end of the round" is how it stops happening: by
then the measurement is gone and the entry becomes a guess.

| Subject | Where the rule goes |
|---|---|
| CSS/JS reaching a browser, caches, hosts, builds | `references/hosts-and-caches.md`, `wp-verify-change` |
| block styles, panels, labels, anything the client edits | `references/client-editing.md`, `wp-client-editable` |
| spacing, type, fonts, measuring against the design | `references/design-fidelity.md`, `design-port-fidelity` |
| types, fields, pages, migrations, media | `references/content-model.md` |
| specificity, bands, sticky, overlays | `references/layout-laws.md` |
| metas, schema, redirects, sitemaps, launch | `references/seo-and-launch.md`, `wp-deploy-and-launch` |
| rounds, access, git, reporting | `references/process.md` |

## The catalogue

### 1. The fix changed a shared selector and broke its neighbours

- **`overflow: hidden` on every section style** (there to clip decoration) makes
  each section a scroll container, so `position: sticky` inside one has **never**
  worked, front end included. *Rule:* give that one section `overflow: clip`,
  scoped with `:has()`, and prove the sticky by scrolling in steps and logging
  the rect top — a live one holds a number, a dead one moves by the full scroll.
- **A blanket `.thing > * { margin-block: 0 }`** written to beat core's block gap
  also beat the theme's own single-class rules for those very children: 40px over
  a button and 45/15 around two headings vanished, nothing errored, and the only
  tell was the section measuring 113px short. *Rule:* zero the margins on the
  **container**, let each child state its own as a shorthand.
- **A block style that pins one `font-size`** for a heading the client writes
  makes the level control do nothing — reported on two legal pages. *Rule:* size
  per tag from the tokens, never one size on the class alone.
- **Raising one rule's specificity** left every media-query override of the same
  property below it, so the desktop rule leaked into tablet and a footer verse
  sat 184px in from the left. *Rule:* raise the queries in the same edit.
- **Splitting the stylesheet** put two rules that used to tie in one file into
  two files, and file order lost a card title's 12px top margin; giving the split
  sheets a dependency on the theme then dragged the theme to fourth in the head
  and core's image margin started winning a tie it used to lose. *Rule:* keep
  rules that tie in one file, and state print order explicitly — a dependency
  cannot say "not after".

**The shape:** before changing a shared selector, count the nodes it really
matches and open two of them the item did not mention.

### 2. The fix was correct and the instrument still read the old number

- **A tap target grown with `::after`** answers a pointer at 24px and leaves the
  anchor's own box at 16.8 — the number the tool prints. The item came back
  twice, with «ти не виправив це на деві». *Rule:* grow the element's own box and
  give the layout the pixels back; never hide a target-size rule behind
  `pointer: coarse`.
- **A field boundary drawn with `box-shadow: inset`** reports `border-width: 0`,
  so the audit measured the fill against the section and reported 1.05:1. Three
  findings were answered three times with hand measurements before the value was
  moved to where the tool reads it. *Rule:* ask what the instrument reads, not
  whether the site is right.
- **A reveal class that sets `transition`** replaces the element's own hover for
  as long as it is on, so every hover measured as instant. *Rule:* animate the
  reveal with a keyframe `animation`, which has its own slot.

**The shape:** a fix is finished when the measurement the other side takes
agrees. Arguing that the instrument reads the wrong box costs a round trip and
reads as a refusal to fix.

### 3. The fix held on the one rendering that was measured

- **Sticky in the editor canvas:** Gutenberg forces `position: relative`, so the
  offset became a downward shift and the section's `overflow: hidden` sliced 63px
  off a table — «секція обрізана… не видно взагалі нічого». Correct on the front
  end the whole time, and visible only on the records whose other column was
  shorter than the offset. *Rule:* an editor-only `top: auto` for every sticky,
  measured in the canvas iframe.
- **Editor inertness** was declared done against a selector that matched nothing;
  the synced-pattern overlay made the page canvas inert anyway and hid the
  failure. *Rule:* count the nodes the selector matches in the canvas, and
  measure in a place with no overlay — the pattern and the parts.
- **A column-count fix measured against four cards** shipped as four columns over
  three on four of five record pages, because the two hosts' databases differ.
  *Rule:* a claim about records names the host it was counted on.
- **A stylesheet edit measured on Local** was never served: the theme enqueues
  the minified twin and nothing had built it. *Rule:* build, then measure; and if
  the rule is missing from `document.styleSheets`, suspect the build before the
  cascade.

**The shape:** name the rendering in the claim. "Fixed" with no host, no
signed-out read and no canvas is three unmeasured renderings.

### 4. The fix was written to a copy nobody renders

- **A form's body is the plugin's own property**, not `post_content`. The
  migration replaced the sentence in the row, reported the edit, and the page
  went on saying it. *Rule:* write through the plugin's object; a `$wpdb` sweep
  over `post_content` will miss every form and report success doing it.
- **An SEO plugin's description is not in `wp/v2`.** The call returns 200, the
  field reads back empty, the head is unchanged. *Rule:* use the plugin's own
  route, then re-read the rendered head.
- **A field read only at seeding time:** a new biography was written to meta on
  all five records, the migration reported five clean edits, and not one page
  changed — the prose had been `post_content` since the day the page moved into
  the row. *Rule:* facts are meta, prose is the page; ask when the key is read,
  not just whether the write succeeded.
- **A migration over the patterns** left the five record rows carrying the old
  class, because a record's page is its own `post_content`; `post_type => 'any'`
  then skipped the synced patterns and templates as well. The reported symptom
  was exactly the one the change was meant to remove. *Rule:* name the post
  types and walk every place markup is stored — `parts/*.html` included, which a
  `patterns/` sweep and a `--include=*.php` grep both miss.
- **A push step that skips an upload when a file of that name exists** re-pointed
  a term at the host's own stale photograph, so the slide looked exactly like the
  complaint that had just been fixed. *Rule:* check filesize and date of whatever
  a sync step calls "already there".

### 5. The fix was right at exactly the count that shipped

- A band drawn for one record stacked full-width banners with no gap the day the
  client added a second, and swallowed the third. A `howMany` typed into a
  pattern when there were four records silently capped the grid afterwards — and
  **two** switches had to be found before the fifth card appeared. *Rule:* test
  at one, at the design's count, and at three times it; never pin a count in a
  pattern unless the ceiling is the point.
- A sidebar that listed every record, each a link to its edit screen, is a wall
  of links at fifty. *Rule:* anything a sidebar draws from records gets the same
  question as a band.

### 6. The fix quietly reversed something approved

- A photographic treatment from the design (grayscale over a gradient) is right
  for stock lifestyle shots and made the **product photograph invisible**; the
  client reported the slider as "still stock photos" with the real picture
  already in it. Removing the two lines fixed the complaint and deviated from the
  approved design. *Rule:* a fix that changes an approved value is a decision —
  make it, flag it as a deviation in the round's doc, and record the two lines
  that restore the original.
- The unwritten state of a record page was "fixed" by hiding its headings and
  collapsing its grid, which the designer reported twice; the design's own empty
  page had the headings and both columns all along. *Rule:* check a change
  against a written record **and** an unwritten one, and read the design's empty
  state before inventing one.

### 7. The fix overwrote work somebody else did, or took something away

- **A control moved into a block** to satisfy "edit it in one place" became
  unreachable from the two other screens that show the same value; the designer
  asked where it was twice. *Rule:* when a control moves, give every other screen
  a route back — a named field plus a direct link, not a sentence. "On the
  record" is not a location.
- **A seeder's `FORCE=1` with no target** rewrote all five record pages; it was
  run that way to restore one. And the post type had no `revisions`, so an edit
  was lost with nothing to read it back from. *Rule:* a destructive flag names
  its target and saves a revision first; autosaves are not debris.
- **Deleting four functions nobody called** killed a migration script that lives
  on a desktop and in no commit, at the very **end** of its run — after every
  write. *Rule:* grep outside the repository before deleting a function.
- **A `git --amend`** minutes after a commit landed on another session's commit
  in a shared working copy. *Rule:* only `git add <paths> && git commit`; fix a
  message in the next commit.
- **One commit pushed out of a dirty tree** deploys alone. *Rule:* check that no
  committed file calls what the change removes, and treat commit and push as two
  decisions.
