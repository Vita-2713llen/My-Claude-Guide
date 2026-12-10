# Process: rounds, who decides, access, git, reporting

## Working a list of reported items

A designer's numbered review, a client's fix sheet, a QA run, a requirements
audit: all the same shape, and all have the same failure — **an item reported
closed on the strength of the code**.

- **Before reading any item as a defect, find out which host the reporter is
  looking at.** Three "still not fixed" lists on this build (13, then 5, then
  17 items) were mostly already fixed — in commits sitting unpushed. The fourth
  time the hypothesis was run correctly and was still wrong: the user said
  «я це все дивлюсь тільки на локалці», where the code already was. So ask, or
  infer from what they name. Then count the unpushed commits anyway
  (`git rev-list --count origin/main..HEAD`), because it tells you what the
  deployed host is missing.
- An item is closed when it has been **run**, on the host it is claimed for.
  "Done" includes: the front end signed out as well as in; **wp-admin**, where
  the client lives; the pages finished earlier (nothing regressed); clickables
  hit-tested rather than `.click()`-ed; spacing measured ink to ink; bands at
  N+1; and the empty state.
- Items whose fix is **data or settings** are not closed by a commit. Say which
  host they are true on.
- One line per item in the round's own `docs/` file: what was wrong, what
  changed, which host. Open questions for the client go in **one** file so they
  travel as one letter instead of one at a time.
- Read the previous round's file before starting the next.

## A client's fix sheet is a content source, not a brief for new work

- **Name the authority for every fact.** On this build two documents disagreed:
  a package PDF and a newer facts sheet. The sheet's prices won, the PDF's
  wording won, and saying which is which in the write-up stopped the question
  coming back.
- **Where neither source says anything, the field is left EMPTY.** A row that
  draws nothing while empty is the designed empty state; inventing a value to
  fill it is content work nobody asked for.
- **Anything defensible but unlisted is backed out and written down.** Mid-round
  the PM said «ми не все змінюємо зі списку» — so the shipped change is the
  listed scope, and everything else goes into the file as a line for the next
  round. Shipping extra work is not generosity, it is an unreviewed change.
- **Codes mean nothing without their screens.** One "duplicate date label" item
  turned out to be four different fields in four slots; one of them was
  information and had to be left alone. Find which field draws the string before
  deciding it is a repeat.
- A sentence the client quotes may carry **non-breaking spaces**. An exact-match
  edit then finds nothing while the "before" looks identical in a dump. Grep
  with `cat -v`, or `json_encode` the region, and keep whatever binding was
  there — it is the designer's widow prevention, not noise.

## Who decides what

The designer owns the design, the look and the process. The client owns copy,
facts, prices, brand assets, legal pages, and anything with a licence or an
account behind it. You own the code, and decide neither of the other two's
business — but you do have to **name a contradiction once** and then stop.

Two consequences that came up repeatedly:

- A field, a band or a page the client's old site has and the requirements do
  not name is worth **reporting**, not building.
- Asking the same settled question again is a cost. When a decision has been
  made twice ("follow the guide, not the export"), stop asking and record it.

## Access: what you can actually reach

- **The client's cloud links are not yours.** A Drive link in a task is a
  reference: the connector, an anonymous fetch and the user's own signed-in
  browser were all refused on this build. Use the copy attached to the chat,
  say which copy you used, and do not request access on anybody's behalf.
- **There may be no shell on the deployed host.** Then every instruction that
  ends in `wp eval-file` is a dead end, and proposing one is proposing that
  somebody goes and finds a person at the agency. Say that out loud instead of
  writing it as a step. What does work: the logged-in browser (the site's own
  REST API, the plugin's own routes, admin screens) and anonymous HTTP.
  `references/hosts-and-caches.md` has every proven route.
- **Never probe `/wp-admin/` to test whether somebody is logged in.** Logged
  out, it redirects to `wp-login.php?…&reauth=1`, which *clears* the auth
  cookies — a real login can be destroyed between one message and the next.
  Probe the front end for the admin bar instead.
- A pasted admin session expires mid-round. A long run of writes may need the
  user to sign in again partway through; plan the batches so a dropped session
  loses nothing.

## Git, when a push is a release

- **Never commit or push without being asked in that turn.** Showing `git
  status` or a diff is fine; writing to history is not. Offer commit and push
  as **two steps, in two messages**: on this build «так, закомітити» meant
  commit only, and the push that followed fired a deploy to the host the client
  was looking at.
- A push here deploys within seconds, so whatever is committed goes out
  **alone**. Before committing one file out of a dirty tree, check that no
  committed file calls what the change removes.
- **Before deleting a function, grep outside the repository too.** A deleted
  helper had its only caller in a `tools/` tree that is on nobody's server and
  in no commit, and the fatal landed at the very end of a migration — after
  every write.
- **Never `--amend`, rebase, `reset`, `commit -a` or `checkout .`** where
  several sessions share one working copy. A message that needs correcting is
  corrected in the next commit.
- Keep the repository's boundary in mind: if the root is `wp-content`, a path
  check from inside the theme needs the `themes/<theme>/` prefix or every file
  reports missing.
- No attribution footers, and nothing in the repo naming the tools you used, if
  the designer delivers this work as their own.

## What gets written down, and where

| Lifetime | Where | What |
|---|---|---|
| this project | `docs/*.md` | decisions, per-round detail, open questions, client-facing guides |
| this project | `docs/REGRESSION-LOG.md` | bugs we made, each ending in a rule |
| every project | these skills | the rules, generalized |
| this session | nowhere | investigation, rejected approaches |

## Reporting

Result first, in a sentence or two, then what is open and needs a decision.
Leave out the investigation. Name what you did **not** check. One line per item,
with the host. No headers on a short answer.
