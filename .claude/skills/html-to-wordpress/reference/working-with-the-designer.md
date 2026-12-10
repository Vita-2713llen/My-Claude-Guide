# Working with the designer

Open this at the start of a project and again whenever a correction arrives.

None of it is about WordPress. All of it comes from mistakes that cost real time
on a real port, and most of them are mistakes of **reporting**, not of building.

---

## Keep the checklist, and keep it numbered

On one project the designer kept a numbered document, appended to it with dates
("New — Sep 29", "Sep 30"), and **that document is what held the project in
shape.**

**The skill should keep one itself:** numbered, dated, each item marked *done /
deferred / the client's decision*, and returned to before handover.

Some items hung for months precisely because they lived in the designer's document
rather than in the work — on one port, renaming 25 headings and about 380 field
labels was agreed and never done, because that item existed only on her list.

So: when a correction arrives, it goes into the numbered list **and** into the
work. A correction that exists only in chat has not been received.

---

## Eight mistakes and the rule each one produced

| What happened | The rule |
|---|---|
| "we don't need those styles" was read as "remove the different tile widths" — that is, the design itself, not the control | **When asked to remove a control, remove the control.** The design stays. If it is ambiguous, ask in one line rather than guessing |
| "done" was said from the state of the page while the editor was broken | **Check both surfaces before reporting** |
| the wrong elements were measured, and "21 discrepancies" was reported | **Prove the harness on a case known to be sound** before believing it |
| several "bugs" turned out to be a stale editor tab | **After any asset change, force a reload before measuring** — and say that you did |
| it was verified that the sections render, but not their width | **Verify what was asked about**, not the thing next to it |
| a Query Loop was argued against, when the theme already contained an identical pattern | **Before objecting, look at whether it is already done that way nearby** |
| `theme.json` was cited, where the link colour contradicted the theme's own CSS | **The source of truth is what actually applies.** Show the contradiction rather than quoting the more convenient side |
| a report said something that had not been measured | **Say what was measured.** If a claim is about behaviour, measure the behaviour — an `<a>` without `href` reports `tabIndex: 0` and still cannot be focused |

---

## Ask yourself the designer's question before she does

**"Why is this custom? Can it not be done with Gutenberg?"**

Usually it can, and the honest reason it is not is that the custom form was
**easier to port**. The full version of this, with the one thing core genuinely
cannot do, is in `reference/content-model.md`.

Its companion: **"why are you adding a custom field for something that is in the
styles panel?"** The answer is never "then keep the field".

---

## The client's words win

- **Field and section names are the client's words, not the developer's.**
- When the designer chooses wording you would not have chosen, explain the
  difference **once** and do as asked. That is the right order: explain briefly,
  do it, do not argue twice.
- A value the client calls "for posts" almost always means "for all posts" — see
  `reference/content-model.md`.

---

## Reporting

- **Report every exception and everything not verified, before being asked.**
- **Every check says how much it examined.** "0 differences" with no count behind
  it is not a result.
- **Nothing is removed as "invented"** without checking the source's interactions
  payload as well as its stylesheet — a missing `:hover` rule is a value, and so
  is an animation declared somewhere other than CSS.
- **A correction is applied on the block**, and written to **both** the pattern
  file and the page's stored content, with the occurrence count asserted before
  the write.

---

## One environment note that has cost two corrupted files

🔴 **Never write a theme file through the shell — including "just one line".** No
heredocs, no `echo >`, no `sed -i`. Quoting eats backticks, dollar signs, `!` and
braces, and the failure is not a visible error: it is a file that still parses, a
check that still passes, and a defect an hour later. Both times the damage showed
up as a **false pass**.

And a specific one worth knowing: **a heredoc in this environment collapses `\\`
into `\`.** Inside a heredoc, `\\n` becomes a real line break in a JavaScript
literal. If a script has to contain a backslash, write the file with a
file-writing tool, not with the shell.

The full rule, with the structural checks that replace counting braces, is
non-negotiable 11 in `SKILL.md`.

## Three habits that saved or cost a day

**Find the client's own words before deciding from your notes.** A summary of a decision is
a decision you made once and forgot making. One run: a note recorded the client's rule
accurately and folded away a single sentence of theirs — and that sentence, found by
searching the transcripts, reversed which side of the problem needed fixing. If a decision
is about to change behaviour for real people, go and read what they actually wrote.

**Unused is not useless.** Asked to remove everything unused, check what each thing is *for*
before removing it. The inserter and the Styles tab are the **client's toolkit**: a pattern
offered and not yet placed is a capability, not a leftover; a block kept deliberately so a
removed feature can be restored in one line is documented, not dead. What is dead is what
nothing can reach and nobody can choose. Say which is which, and let them decide the rest.

**Name the decisions that are not yours.** Anything about money, policy, or who somebody is
goes to the client — drafted in their language so it can be forwarded as it stands. The
tell is a fix that would change what a real person can see or pay for; that is not resolved
in code because code was the tool at hand.

## Before building a page "the design does not cover", grep the source for it

One page was built from scratch on the belief that the design had nothing for it.
It did — a file of that name declared the whole page: the field's height, padding
and `flex` basis, the focus rule, the empty state, and the result card's border,
radius, padding and two type sizes. The invented version had a date, a bigger
title and no card, none of it the source's.

The miss happened because the file list was searched for the word in a page
**name**. The file was right there; what was missing was its look.

**The one rule a port runs on is that nothing exists which the source does not
declare — and its mirror, that everything the source declares has to be ported,
fails silently.** An invented page looks finished and passes every check, because
the check is against itself.

So before writing a line of a page, grep the source's HTML for the page's own
words **and for its elements' classes**, not just for a filename. Inline CSS
lives in each HTML file, not in `css/`, so a grep over `css/*.css` alone finds
nothing and looks like proof of absence. If the search really comes up empty, say
so in the pattern's header.

## One value per screen, and the design will not agree

Three things a designer asked for at once, which work together:

- **An in-between width is not a new screen.** 1024 belongs to the base
  breakpoint. The number of screens does not grow.
- **One value per screen.** A breakpoint cannot hold two sizes; a size differs
  *between* breakpoints only.
- **No `calc()`.** Said outright.

This matters because **the design disagrees with the panel.** One design used
1024/1025 in 25 places — its third most common breakpoint — and sized fluidly
inside bands the panel treats as one: a header logo running 299 → 282 → 266 →
228 → 213 between 1440 and 1025, cards 424 → 377 → 324. So inside the base screen
the design often changes its mind and the port cannot follow it.

**When the design differs at 1024 and at 1100, the base takes the value at the
width the designer checks** — 1024. Say the deviation out loud in the pattern's
comment with both numbers; do not hide it and do not split the band.

For *sharing a row*, use the panel's flex controls rather than a width: `grow: 1`
over `basis: 0` makes equal columns, `basis: 100%` forces an item onto its own
line, and `shrink: 1` with `minw: 0` lets a fixed-width column give rather than
wrap. None of these is a `calc` and none states a size twice.

### A settled deviation is not a finding

A designer may knowingly choose a simpler system than the design draws — one
flat gutter and a fixed container against a design that steps its gutter at four
widths. Both then agree at the largest width and diverge below it, so every
measurement sweep in that band reports the port a little wider. **Write the
decision down with its measured band**, and report afterwards only the
differences that this does not explain.

## Fix one page at a time, and in a fixed order

When a page comes up:

1. **First** put your own open questions for that page in front of the designer —
   the choices you made that need confirming, the content the client has not
   supplied, the slugs you guessed.
2. **Then** take their corrections for that page.
3. Finish that page before opening another.

A backlog that arrives all at once is unusable; tied to the page being worked on,
each question is a decision they can make in a second. And asking before they
review saves them reporting something you already know about. Keep the per-page
list, and the detail in each pattern's own header.

## "Editable" means in the block editor, on the blocks

A designer who says they must be able to change something means **in the editor,
on the blocks themselves**. An admin screen, a settings page or a sidebar field
is not an answer, however tidy — a link on a card is the main thing, not a
detail. The line one designer drew: details may live in the panel, but the
substance stays in the blocks.

So a section whose content they must change becomes a **synced pattern**, not a
post type with a picker. The page keeps a one-line reference, so its other
sections stay pattern references and the page does not detach; selecting it
offers *Edit original*, and there every block is theirs — text, link, colour and
spacing.

## A design page can carry its spacing in an attribute

One design kept three rules keyed on a `data-flow` attribute, which change
spacing without changing anything visible in the markup:

```
[data-flow]                  { --hero-y-end: calc(var(--section-rhythm) / 2); }
… [data-flow]) + [data-flow] { --section-y-top: var(--section-rhythm); }
[data-flow]:last-child       { --section-y-bottom: var(--section-rhythm); }
```

So a hero on a marked page ends on **half** the rhythm; a marked band following
another marked band starts on half too; a marked band following an unmarked one
gets the full rhythm. Two pages that look identical are not — one hero ends on 60
and the other on 30, for no reason you can see in either page's markup.

**Count the attribute in the page before writing its hero**, and check whether it
sits on the section or on a sibling: on one page it was on a band that was not
the hero, so the hero kept the full rhythm. Then measure both sides' real
padding rather than reasoning about it.
