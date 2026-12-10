# The store

WooCommerce on a build where the client edits the catalogue themselves. Every
rule below is a defect that shipped once.

## The client's product file is the authority

- Prices, sizes, weights, SKUs, meta titles and descriptions come from the
  client's own sheet. **Match on SKU** (or a stable legacy id) — the ids in such
  a file are the old site's and mean nothing here.
- A second, "re-reviewed" version of the same sheet is **diffed against the
  database**, never against the previous CSV: most of it is already loaded, and a
  file-to-file diff reports dozens of changes that do not exist. The real delta
  is usually small.
- Read what each column means before trusting it. On one sheet the "new price"
  column was the **final** price — which for a bundle is a discount, not a price
  — and the "concern" column held ingredient names on one row and two different
  spellings of one taxonomy term on others.
- Name spellings are the client's, accents included. Replace whole words only
  (`\bCr[eèê]me\b`), or a sweep renames things it was not meant to touch.

## A product save deletes what the request does not carry

- A meta-box handler that loops its own field list and deletes every key missing
  from `$_POST` is normal and correct — and it means **any partial POST wipes
  data silently**. The save returns nothing, the notice says "Product updated",
  and the page simply renders fewer rows. To test such a path: snapshot
  `wp_postmeta` for that post first, put it back afterwards, and use a trashed
  test product.
- **Run the theme's product save at priority 30** on
  `woocommerce_process_product_meta`. At the default 10 WooCommerce registers
  afterwards and overwrites anything you store through the CRUD — up-sells and
  cross-sells came back unchanged with no error at all.
- A checkbox that means "opt out" must store **only the negative** and ride with
  a hidden marker field, or saving a product whose screen never drew the tick
  reads as an opt-out.

## Variations

- Size pills built in JS from WooCommerce's own `select` need the variation data
  from `data-product_variations`, and the headline price copied up from the
  hidden variation line — otherwise two prices sit on one page and disagree.
- **A variation whose term is missing from the parent's attribute options shows
  as "Any Size…" in the editor and loses its size on the next save.** Add the
  term first.
- Once a term is on the parent, WooCommerce offers it **even with no priced
  variation behind it**. A size with no price must not be offered: filter the
  options, do not rely on the client noticing.
- A variable product's schema is `ProductGroup` with `hasVariant`; code that
  writes top-level `offers` reaches nothing. Hook the finished JSON-LD graph and
  walk it, and always test a variable product, never only a simple one.

## Bundles and sets

- A set is a **bundle product**, one id, sold by one Add to Bag. The arrangement
  it replaced — a list of member ids plus a typed price plus a negative cart fee
  — put the price in two places, and they drifted until a landing row sold three
  products for $146 while the shop sold the same three for $133.
- Give the bundle a **discount amount, not a fixed price**: with a fixed price
  the plugin skips its pricing branch and the page prints one number, so the
  saving is invisible. With a discount it prints the members' sum struck through.
  Both `_regular_price` and `_price` then hold the discounted figure, and the
  struck-out sum is computed from the members at run time — so never read
  `_regular_price` to work out a saving.
- To move a bundle to price P: sum `get_price() × qty` over its members, write
  `discount_amount = sum − P`, set both price fields to P, clear the product
  transients. **Refuse when the sum is ≤ P** — there is no saving to draw.
- **A set is only what its one button can add.** A variable or out-of-stock
  member is dropped by the cart, so a section that prices it anyway promises a
  saving the basket never gives. Price what can actually be added, and hide the
  section when the owner itself is unsellable.
- A bundled size works only if the bundle plugin is told to accept variable
  members; check that before promising sizes inside sets.

## Cart and checkout

- Decide **once** whether the basket is a page, a block or a drawer, and write it
  down. If the design has a slide drawer and no cart page, the drawer is printed
  on `wp_footer` — not a block — and every basket change goes in that one file.
  The instinct to build a cart page is wrong on such a design.
- Print discounts and savings from the **real fees and real coupon lines**, not
  from arithmetic in the template.
- Restyle the block checkout's **appearance only**. Its padding and label sizes
  carry the floating-label mechanics; a "styling" change there is a broken form.
  Check every form change at 390 as well as 1440.
- Fixed and sticky panels need the admin-bar offset computed in JS; core makes
  the bar `position: absolute` under 783px, so a fixed header leaves a bare strip
  for logged-in viewers only — which arrives as "there is a strange gap".

## Shipping, free shipping, tax

- **The free-shipping threshold is read from the WooCommerce zone** and written
  into copy as a token. It was once typed in three places (Woo, a drawer setting,
  the words) and they drifted: the zone gave free shipping at $50 US / $100 CA
  while every sentence promised $99.
- Where zones disagree, a page can print only one of them — either level the
  zones or name the country in the copy.
- Whether the threshold is measured before or after coupons is a **decision**,
  not a bug; put it behind a setting so switching it needs no deploy, and record
  which way the requirements went.
- Anything that changes a rate's cost on `woocommerce_package_rates` must
  **recompute that rate's taxes**: the cost and the tax array are separate and
  nothing re-syncs them. A handling fee escaped the tax entirely this way.
- **Tax is the client's accountant's decision, never yours.** Write down the
  three configurations (none / home state only / automated multi-state) and the
  exact fields for each, ask, and wait. The same holds for a shipping figure
  Google wants in schema: ask for the number, put it in a setting, never
  hard-code a courier price.
- A missing courier service at checkout is usually the **box type**, not the
  account — carrier-branded boxes suppress their own ground service.

## The shop: filters and facets

- **A facet row counting 0 against the current selection is not drawn**; a ticked
  row always is. A row that leads to an empty grid is a dead end, not a filter.
  If a term must be offered where it has no products, give it products.
- **Test the absence of a parameter with `isset()`, never against a threshold.**
  A missing `max_price` read as 0 and recognised by `$asked < $floor` worked
  until one published product sat at 0.00 — then the floor was 0 too, every facet
  link on the page carried `max_price=0`, and each one landed on an empty grid.
  A bundle whose `_price` meta is an empty string does this as well, and also
  sorts itself to the front of "price: low to high".
- Woo sorts by its own lookup table, which is only rebuilt when the regular or
  sale price is edited. Any code that writes `_price` directly (a bundle plugin,
  an import) must rebuild that row, or the shop sorts a $135 set above a $5 book.
- A meta array of ids must be stored as **strings**: four readers used a `LIKE`
  for the quoted number, an import wrote integers, and 54 of 61 products became
  invisible to the ingredient filter while the facet counts — which unserialise —
  stayed right. A count beside a filter that disagrees with the page it leads to
  is always this shape.
- Offer only the product types the shop actually sells. Woo prints "Downloadable"
  and "Virtual" with no filter between them, so they have to be removed from the
  control on the page.

## The product screen and the admin list

- Give every column in the product list a width, and clamp long taxonomy lists
  to a few lines; a table cell cannot take a maximum height, which is why the
  clamp needs a wrapper of your own — and WordPress prints a taxonomy column with
  no wrapper and no filter to catch it.
- SEO plugins style bare `div.form-field`, so panel padding rules lose unless
  they carry three classes; `hidden` on such a field needs
  `display: none !important` to beat your own `display: block`.
- Ask the panel how a picture sits (contain / cover) — never decide a fit in the
  stylesheet, because the right answer differs per record.

## Before calling a store change done

1. Run it in a browser, signed out as well as signed in.
2. Put the thing in the basket and read what the checkout charges.
3. Open the product screen in wp-admin and press Update once.
4. Look at 390 as well as 1440 for anything in a form.
5. Shipping, payment, tax and permalink settings never travel with a push — say
   which site you changed.
