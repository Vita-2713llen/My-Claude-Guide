# Hosts, caches, and moving content between them

`wp-verify-change` covers proving a change landed; `wp-deploy-and-launch` covers
what a deploy carries. This file is what the hosts themselves do to you, and how
content travels when a push cannot carry it.

## Know which host, always

Three hosts hold **different code and different data**: local, dev/staging,
production. Every claim names one. A content-shaped defect — a count, a filter,
an empty state, an order — survives a fix proven against local data, because the
rows differ.

- **A staging host may report itself as production.** `wp_get_environment_type()`
  is whatever that host's constant says, and most hosts never set it. Never
  branch on it to decide "is this live?" — a test sign-up went to the client's
  real marketing audience behind exactly that assumption. Make it a **visible
  setting** that prints what WordPress reports beside it, so the disagreement is
  on screen.
- **A deploy pipeline can be automatic and slow.** Checking once and seeing old
  files proves only that the lag has not elapsed. Do not promise a change is
  live, do not arm a watcher: compare one changed file's md5 against the local
  one.
- **A verified "unchanged" from a sync tool, and the site's own REST API, both
  lie.** Verify dev by fetching the rendered page with `Cache-Control: no-cache`
  and reading the markup — the `<h1>`, not the `<title>`, which an SEO plugin
  writes.

## What the host does to your measurement

- **Object cache**: a setting saved in wp-admin can keep reading its old value
  everywhere, because autoloaded options live in Redis and nothing says so.
  Before believing "it does not save", open `/wp-admin/options.php` — that page
  reads the database past the cache. Then flush the object cache only.
- **Page cache / edge**: see `wp-verify-change` §2. If your own theme forbids the
  host's page cache, dev will look like a hosting problem that is actually yours
  — check `x-cache` after a deploy.
- **Rate limiting**: a burst of parallel requests gets the IP firewalled, for the
  whole host, for a quarter of an hour. `curl` then answers `000`, which reads
  exactly like a missing file. **Request sequentially, with a pause**, and before
  concluding anything is gone, re-fetch a file you know exists — if that is `000`
  too, the whole batch is void.
- **A noindexed staging site drops its canonical tag** (SEO plugins remove it on
  noindex pages), so a whole class of "missing head tag" findings is the robots
  setting, not a bug. Compare against local before reading it as one.
- **A saved template row outranks the theme's file forever.** A page can stay
  wrong on dev while the file is right, through every deploy, until the row is
  deleted. "It works on local" proves nothing about a host whose database holds a
  `wp_template` for that page.

## Reaching the sites at all

- **wp-cli against a Local-style install needs the MySQL socket passed
  explicitly** (`-d mysqli.default_socket=…`), or every command answers "Error
  establishing a database connection" while the site serves 200. Resolve the
  socket from the **site's own id**, never "the newest one": every such site's
  database is called `local` with the same credentials, so a wrong socket reads
  another project's database with no error at all. Make `option get siteurl` the
  first command of any session.
- wp-admin may hold its session only on the **port** address while the front end
  works portless; the portless admin URL then bounces to `reauth=1` forever.
- A browser extension driving the user's own Chrome often cannot reach a
  `.local` host at all — use the in-app browser pane, which has its own session,
  and ask the designer to sign in there.
- To see a signed-out page without losing the admin session: `curl` it to a file,
  serve that file from the site root over http, look, delete it. The same trick
  with a cookie jar registers and signs in a test account.
- To mint an admin session without the password, create **both** auth cookies
  from one session token — the logged-in cookie alone sends wp-admin to
  `reauth=1`. `wp-verify-change` §6 has the snippet.

## A content-sync tool: the rules it taught

If the project has a tool that pushes rows host to host (ours does; otherwise it
is export/import by hand), these are the failure modes:

- **Records are keyed on something stable, and a slug is not stable.** A rename
  used to create a twin on the far side; keeping the old-slug history in the key
  lookup fixes it, but anything renamed *before* that fix is still over there
  under its old key. Menus keyed by slug are a separate code path and a rename
  there duplicates the whole menu.
- **Sender and receiver must be the same version.** The record format and the
  engine move together; a newer sender writing into an older receiver is not an
  error, it is quietly wrong pages. Refuse to run on a mismatch, and name both
  versions in the refusal.
- **A narrowed push drops references** unless it looks them up on the far side
  first. After that fix, only "on neither site" means loss — and it has to be
  named in the report, not counted.
- **A dry run reports every reference to a not-yet-created record as dropped.**
  That number reads like the opposite of what it is. Check the ids against the
  run's own "created" list before believing it.
- **A record edited on the far side is a conflict** and is skipped; one with no
  stored fingerprint is **written blind** — that is the category to watch. Where
  computed meta drifts (prices, lookup tables), products conflict *every* time,
  so the only way to move them is a forced run, and a forced run drags the media
  with it. That is how a photo the designer had just uploaded was lost.
- **A parent needs its members in the same push** (a bundle, a variation's
  parent), or it arrives empty and out of stock.
- **Terms travel with the post types you chose.** Asking for no post types
  brings no taxonomies at all; a taxonomy can only be sent on its own if the tool
  offers it explicitly. Unsent term meta is deleted on the receiver.
- **Menu items with `object_id: 0`** render as a link to the home page and
  survive a whole-menu rebuild. Read the far side's menus through its REST API
  with `context=edit` and set them to draft rather than deleting.
- Replacing one image is a **forced push of that single attachment**, not a
  content push of the record that shows it.

## You are not the only writer

- **The designer edits the staging site while you work.** A REST `images` (or any
  collection) PUT is the **complete list, not a patch**, and silently drops
  whatever it does not name. Re-read before writing, prefer the narrowest
  endpoint, and for a series of edits on one record agree who is driving.
- **Parallel sessions share the working copy and the local database.** So another
  session's push can carry your rows to the staging host, and your `git log` can
  be stale by the time a command runs. Never `--amend`, rebase, `reset`,
  `commit -a` or `checkout .` — one amend landed on another session's commit and
  kept their tree.
- Before pushing content, **re-render the target page**: if it already matches,
  there is nothing to send, and a forced push would only overwrite someone's
  work.
