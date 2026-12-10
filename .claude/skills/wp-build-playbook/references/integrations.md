# Third-party platforms

Half of these block a launch and none of them are code problems. Start them in
the first third of the project, not the last.

## The integration line

**Finish the integration and stop.** Email wording, a discount percentage, a
coupon mechanism, a sending domain, brand assets inside a third-party template:
all of that is the client's content, changed in the platform's own UI. Connect
the thing, report in a few lines what is content-side, flag a real contradiction
**once** (the site promised a code the platform generates itself), and leave it.
Do not open a third-party admin to tune what nobody asked about.

## Anything with a credential is a blocker, in writing

Payments, couriers, CAPTCHA keys, analytics, a review platform's feed: each needs
the client's own account, and that is the most common reason a date slips. The
day you find one, write it down as a named blocker with who owns it. A warning on
a settings screen that cannot be fixed in code (a form needing CAPTCHA keys) is
**not** a bug to chase — it is a request to the client.

Also check **licences**: a paid plugin's key may be one site only, and a key
taken from another project's build already has its seat used. A sandbox plugin
can hold no seat at all. Know, per plugin, whose licence it is and how many sites
it covers — before go-live needs it.

## Email: the store's own, and the marketing platform's

- WooCommerce's transactional emails are **dressed with the styles filter, never
  a forked template**. Colours, logo and footer wording stay the client's in the
  store settings; only the clothes live in the theme. Emails are the only part of
  the site that arrives uninvited in somebody's inbox, and they look like an
  afterthought until someone opens one.
- The header image must be the **original PNG** (Outlook renders neither WebP nor
  SVG), and it is an upload, so it travels with the media, not with code.
- If a sync tool carries email appearance between hosts, the **from-address and
  footer wording are deliberately left behind** — they are the store's identity,
  not the design.
- A marketing platform (newsletter, abandoned cart) needs a **new store for the
  live domain at launch**; a dev store cannot be repointed, and it is billed
  separately. Its built-in double opt-in does not cover forms you render
  yourself.
- Before calling a flow done, open the **email body in the platform** and read
  it: a template's own trigger filter can silence a flow that the dashboard shows
  as active.

## A review platform's widget is their CSS, not yours

- **Whether their popup opens is their answer, not a setting of yours** — their
  widget decides from their feed. Do not build a per-product switch for it; print
  on the admin screen which branch is running and why.
- Their submit button **is** their spinner: they add a class and rotate it, with
  `!important` on its background. Style that state explicitly or your whole
  styled bar spins, emptied.
- Their dialog's close mark belongs to the **dialog**, scrolling with it —
  `fixed` and `sticky` both read as "it rides over the form". Add
  click-the-backdrop yourself, since their dialog does not do it; Escape usually
  works already.

## Chat, consent, analytics

- Know the free plan's limits before promising the feature (one agent, a handful
  of conversations a month), and that **dashboard colours can be per account, not
  per site** — repainting one site repaints every site on that account id.
- A consent banner and anything it gates is a legal decision: the client's.

## Couriers and payments

See `references/store.md` for the WooCommerce side. The platform side: carrier
accounts are the client's real, in-use accounts and are connected by the client
signing in himself; a missing service is usually a box-type setting; a payment
gateway in sandbox may accept one card brand by default, which reads as a broken
checkout.

## Go-live, per platform

Write a one-page activation list for the client, per integration: what to create,
what to switch, what to re-enter on the live domain. Expect every SaaS to need
re-authorising there. `wp-deploy-and-launch` §7.
