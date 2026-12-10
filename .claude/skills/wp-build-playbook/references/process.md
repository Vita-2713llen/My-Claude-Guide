# Process: passes, regressions, git, and what gets written down

Project-agnostic version of how the work is run. A project may have its own
skill with the paths and hosts in it; this is the part that is true everywhere.

## Working a list of reported items

A designer's numbered review, a client letter, a QA list, a requirements audit:
all the same shape, and all have the same failure — **an item reported closed on
the strength of the code**.

- **Before reading any item as a defect, ask whether the code is even on the host
  the reporter is looking at.** Three "still not fixed" lists on one project (13,
  then 5, then 17 items) were mostly already fixed, in commits sitting unpushed.
  `git rev-list --count origin/main..HEAD` first, every time.
- An item is closed when it has been **run**, on the host it is claimed for, and
  "done" includes: the front end signed out as well as in; **wp-admin**, where
  the client lives; the pages finished earlier (nothing regressed); clickables
  **hit-tested** with `elementFromPoint`, not `element.click()`; spacing measured
  ink to ink; rows at N+1; and the empty state.
- Items whose fix is **data or settings** are not closed by a commit. Say which
  host they are true on.
- One line per item in the pass's own `docs/` file: what was wrong, what changed,
  which host it was seen on. Open questions for the client go in **one** file so
  they travel as one letter instead of one at a time.
- Read the previous pass's file before starting the next. The state is written
  down precisely so the next session does not re-derive it.

## A bug your own fix made

Keep a **regression journal** in the project (`docs/REGRESSION-LOG.md`), newest
first, five lines per entry: what was being fixed, what broke, how it was found,
the **rule**, and where that rule now lives. Then promote the rule into the skill
that owns the subject — a rule that lives only in a journal is a rule nobody
reads, because the next session loads the subject skill, not the journal.

Three shapes count as a regression:

1. Something that worked before this turn no longer does.
2. The fix holds where it was measured and fails somewhere else — the other host,
   the editor canvas, signed out, at N+1 rows, on an earlier page.
3. The fix needed a second repair; the first repair's own failure is the bug.

Not logged: a slip caught before the file was saved, or anything that never left
the working tree. The journal is for defects that reached a rendering.

Say it in the report, one line, beside the item it came out of. A regression
reported silently as "fixed" is how the same shape returns a month later.

## Git, when you are not the only writer

- **Never commit or push without being asked in that turn.** Showing `git status`
  or a diff is fine; writing to history is not. Offer commit and push as two
  steps.
- Find out the project's branch policy and keep it (this one: straight to `main`,
  no feature branches, short subject lines).
- **Never `--amend`, rebase, `reset`, `commit -a` or `checkout .`** where several
  sessions share one working copy: an amend sent minutes after a commit landed on
  the *next* session's commit and kept their tree. Only `git add <paths> &&
  git commit`. A message that needs correcting is corrected in the next commit.
- Keep the repository's boundary in mind: if it is `wp-content`-shaped, a path
  check from inside the theme needs the `themes/<theme>/` prefix or every file
  reports missing.
- No attribution footers, and nothing in the repo that names the tools you used,
  if the designer delivers this work as their own.

## What gets written down, and where

| Lifetime | Where | What |
|---|---|---|
| this project | `docs/*.md` | decisions, per-pass detail, open questions, client-facing guides |
| this project | `docs/REGRESSION-LOG.md` | bugs we made, each ending in a rule |
| every project | these skills | the rules, generalized |
| this session | nowhere | investigation, rejected approaches |

A decision the designer or client made — especially one that **reverses** an
earlier decision — is written down with its date and its consequence. On one
build the same arrangement was turned over four times because nobody recorded
that it had been settled; each new audit proposed the old shape again.

## Reporting

Result first, in a sentence or two, then what is open and needs a decision. Leave
out the investigation. Name what you did **not** check. One line per item, with
the host. No headers on a short answer.
