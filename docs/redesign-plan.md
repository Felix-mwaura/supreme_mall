# Premium redesign — findings and file-level plan

Branch: `arena/070a7d25-supreme-mall` (base `5610dd7`), 2026-11-13.
References: `docs/design/app-screens.png`, `docs/design/product-cards.png`
(committed from your uploads) and your selected card mockup
`docs/design/theme-navy-gold/07-cards-photo-first.png`.

This document is the report you asked for before large changes. Progress is
tracked at the bottom under **Status**.

## Status (PR #13)

- [x] **Step 1 — tokens and shared widgets.** `cardPrice`, `sectionHeading`,
      `Corners.photoTop`; `StatusBadge`, `PriceBlock`, `SkeletonBox`,
      `SupremeSearchField` in their own files. `SupremeSearchField` gained a
      real clear button that re-fires filtering. No visual change.
- [x] **Step 2 — navigation shell.** The selected tab is a solid gold pill with
      navy ink and the counter flips to navy-on-gold, as in the reference.
- [x] **Step 3 — Home (first half).** Deliver-to header (real area, real cart
      count, notifications), brand hero panel, gold-bar section headers in
      Title Case, greeting reduced to one line.
- [x] **Step 5 — product cards and detail.** Photo-first in all four variants
      plus the matching skeleton; product page price follows the card and its
      stale "checkout is not open" copy is replaced with the real
      pay-on-delivery rule.
- [ ] Step 3 (second half) — Shopping/Food side-by-side, Fresh full width.
- [ ] Step 4 — Browse filters, grouping, coming-later block.
- [ ] Step 6 — welcome and sign-up alignment.
- [ ] Step 7 — merchant side (styling only until the dashboard exists).

Decisions taken from your answers: ivory price with the gold `+` and gold CTA;
no `cached_network_image` (Flutter's in-memory cache is enough for now);
`SectionHeader` kept, `PromoCarousel` still to be removed.

---

## 1. What the app is today

**Stack.** Flutter (`sdk: ^3.13.7`), dependencies are only `supabase_flutter`
and `cupertino_icons`. There is **no** `cached_network_image`, no
`flutter_bloc`/provider — state is `StatefulWidget` + singletons
(`CartService.instance`). Images are `Image.network` with a `frameBuilder`
fade and an error fallback in `lib/widgets/catalogue_image.dart`.

**Roles and routing.** `lib/screens/auth/auth_gate.dart` listens to
`onAuthStateChange` and renders exactly one of:

| session | screen |
| --- | --- |
| signed out | `WelcomeScreen` |
| profile role `customer` | `CustomerHomeScreen` |
| profile role `business_owner` | `BusinessStatusScreen` (pending / approved / rejected) |

There is no admin screen and no role bypass. Supabase RLS is the real gate; the
client never queries without a session.

**Navigation shell.** `CustomerHomeScreen` holds five tabs
(Home, Categories, Cart, Orders, Profile) and `GlassBottomNav` is already the
floating glass bar with a gold pill for the active tab, real cart/order
badges, and `Gaps.navClearance` bottom padding so content never hides behind
it. Pushes (storefront, product detail, checkout) go through `Navigator`.

**Screens that already use the dark language.** Home tab, Categories tab,
Cart tab, Orders tab, Profile tab, Storefront, Product detail, Checkout,
Welcome, sign-in/up, Business status. Colours come from `AppColors`,
spacing/radii/glass from `lib/theme/design.dart`.

**Data that exists (public schema).**
`departments`, `product_categories`, `products` (`price_kes`,
`compare_at_price`, `unit`, `stock_quantity`, `is_active`, `image_url`),
`businesses` (`status`), `business_departments`, `business_documents`,
`profiles`, plus cart (`cart_items`), orders (`orders`, `order_items`,
`place_order`) and `platform_settings`.

**Data that does not exist.** ratings/reviews, wishlist, promotions/banners,
riders, merchant logos, merchant product CRUD. Nothing renders them anywhere
in the app today; this redesign keeps it that way.

---

## 2. What already matches the references

- Dark bento canvas, glass cards, gold reserved for CTAs/active states/prices
  (`AppColors` + `glassSurface` + `midnightBackground`).
- Floating glass nav with a gold active pill and real counters.
- Department bento tiles with accent colours (Shopping `sky`, Food `gold`,
  Fresh `emerald`) and a "Soon" treatment for Rides/Boda/Errands/Home.
- Merchant cards with a verified badge driven by `businesses.status`
  (`VerifiedBadge` is rendered only for approved merchants).
- Product cards with grid / featured / compact / horizontal variants,
  skeletons, real stock and real discount badges, and a working add-to-cart.
- Product detail with a price bar, quantity stepper and add-to-cart.
- Real loading / empty / error states on every data screen.
- Welcome + sign-up screens already in the dark account-creation layout.

## 3. Where the app still diverges from the references

1. **Product cards are text-first, not photo-first.** The photo sits inside a
   padded box with rounded corners on all sides; name is above price; the add
   button is a rounded square in an info row. Your selected mockup
   (`07-cards-photo-first.png`) is the target: full-bleed photo clipped to the
   card's top corners, **price above name**, price the loudest text, one
   circular gold `+` floating over the photo's top-right, one badge tucked into
   the photo's top-left.
2. **Section headers are small upper-case labels** (`DarkSectionLabel`,
   `'SERVICES'`), not the reference's gold vertical bar + glyph + bold Title
   Case title + gold "See all ›".
3. **Home header is a greeting**, not the reference's "Deliver to ⟨area⟩ ⌄" row
   with a basket shortcut.
4. **Home has no hero panel** (tagline over gradient); the reference leads with
   one.
5. **`SectionHeader` (light, navy text) is dead code** — nothing imports it.
   `PromoCarousel` is also dead code (its slides are department taglines, not
   offers, but nothing renders it).
6. **Small stuff:** `<` styles drift in a few places (ad-hoc `withValues` in
   `glassSurface`/product detail), no `StatusBadge`/`PriceBlock`/
   `QuantityStepper`/`EmptyState`/`ErrorState` files of their own, and
   `SupremeSearchField` is called `DarkSearchField`.

## 4. Honesty map for every element in the two references

| Reference element | Decision |
| --- | --- |
| Price, struck-through old price, `-N%` | Real: `price_kes`, `compare_at_price`. |
| In stock / Out of stock | Real: `is_active` + `stock_quantity`. |
| Unit ("per kg") | Real: `unit` (product detail). |
| Verified merchant | Real: `businesses.status = 'approved'`. |
| Circular gold action on a card | Add to cart — the cart exists. Same optimistic flow as today. |
| Name, merchant line | Real. |
| ★ 4.8 (1.2k reviews) | **Not rendered.** No ratings table. No placeholder. |
| Best seller | **Not rendered.** No sales aggregate. |
| Wishlist / share / quick actions | **Not rendered.** No tables. "View" stays as opening the product. |
| Promo carousel, "100 OFF", "2 for 600+" | **Not rendered.** No promotions table. |
| "Order #SM-1042 · rider Brian" strip | Only with a real order and its real status; **no rider name** (no riders table). Optional in step 3. |
| Merchant photos / logos | Department-tinted icon tile fallback, as today. |
| Three-tab/4-tab nav in `app-screens.png` | **Keep five tabs** — Cart is live, and your rule said not to add a Cart tab *until* a cart exists. |
| Cards entering with the photo cropped thread | We keep the selected mockup's clean photo block (no fake texture). |

## 5. Plan — file level, in your order

### Step 1 — Tokens and shared widgets (no behaviour change)
- `lib/theme/app_text.dart`: add `cardPrice` and `sectionTitle` roles only if the
  existing `price` / `cardTitle` cannot carry the new hierarchy; no new fonts.
- `lib/theme/design.dart`: add `withValues`-free const tokens for the two glass
  alphas actually needed and a `cardPhotoRadius` helper (top-only radii) so
  cards stop inventing numbers.
- New files, one widget each:
  - `lib/widgets/status_badge.dart` — moved out of `product_card.dart`.
  - `lib/widgets/price_block.dart` — price + struck old price + saving.
  - `lib/widgets/quantity_stepper.dart` — extracted from the product detail bar.
  - `lib/widgets/supreme_search_field.dart` — rename of `DarkSearchField`.
  - `lib/widgets/section_header_dark.dart` — gold bar + glyph + title + action.
  - `lib/widgets/skeleton_box.dart`, `lib/widgets/empty_state.dart`,
    `lib/widgets/error_state.dart` — thin wrappers over what exists today.
- Delete the dead `lib/widgets/section_header.dart` (or leave it; your call).
- Gate: `flutter analyze`, `flutter test` (all 8 suites green), no visual change.

### Step 2 — Navigation shell
- `lib/widgets/glass_bottom_nav.dart`: keep five tabs and the gold pill; match
  the reference's spacing, icon size, and label weight. No `BackdropFilter`
  change (budget is already one).
- `lib/screens/home/customer_home_screen.dart`: keep tab state, add the
  cart-shortcut callback the header needs.

### Step 3 — Home (`lib/screens/home/tabs/home_tab.dart`)
- `SupremeHeader`: brand mark, "Deliver to" + real chosen area + chevron
  (opens the existing `AreaPickerSheet`), basket icon with real cart count.
  Keep the strings the tests tap: `Choose area`, `Search shops, food, produce`.
- Hero panel: gradient + tagline, no art asset, no invented claims.
- Section headers switch to the new gold-bar style, Title Case
  (`Services`, `Near you`, `Latest listings`).
- Service bento tiles: keep live/soon logic; tighten radii and type.
- Live-order strip: only when a real order exists, with its real status and a
  real "Track" action into the Orders tab.
- "Near you" merchant row and "Latest listings" carousel get the new cards.
- **Test impact:** `test/home_screen_test.dart` asserts `'SERVICES'`; it becomes
  `'Services'` in the same commit, with the comment updated.

### Step 4 — Browse (`lib/screens/home/tabs/categories_tab.dart`)
- Search field, department filter chips (selected = gold), merchants grouped by
  department with counts, "Coming later" list with real "Soon" states.

### Step 5 — Product cards and detail
- `lib/widgets/product_card.dart` — rebuild all four variants photo-first:
  photo full-bleed to top corners, badge top-left (real data only), circular
  gold `+` top-right, price above muted name, merchant line only where the card
  asks for it. One `Semantics` node per card, text clamped at large scales, no
  layout shift on image load.
- `lib/widgets/catalogue_image.dart` — accept top-only radii so the photo meets
  the card edge exactly; keep the placeholder and fade.
- `lib/screens/catalogue/product_detail_screen.dart` — price block, savings
  line (only with a real previous price), stock state, stepper and gold
  add-to-cart, matching the reference card-for-card.
- `lib/screens/catalogue/storefront_screen.dart` — grid extent retuned for the
  taller photo-first card, plus header/search consistency.
- **Test impact:** `test/product_card_test.dart`, `test/storefront_test.dart`,
  `test/home_screen_test.dart` expectations updated only where the visible
  string genuinely changed (`View`, `-25%`, `OUT OF STOCK`, `KSh 200` stay).

### Step 6 — Welcome and sign-up
- `lib/screens/welcome_screen.dart`: service chips row, two account cards,
  verification note (already close; align type/spacing/accent usage).
- `sign_in_screen.dart`, `customer_signup_screen.dart`,
  `business_signup_screen.dart`, `signup_result_screen.dart`: shared scaffold,
  no logic change.

### Step 7 — Merchant side
- There is **no merchant dashboard yet** — `BusinessStatusScreen` is the only
  owner screen. This step is styling that screen and the status steps only.
  Product CRUD, real photo uploads and order-status buttons stay the next
  milestone (they need schema/API work and your approval).

## 6. Decisions I need from you before Step 1

1. **Price colour.** Your selected mockup shows an ivory bold price. The card
   board shows gold. I plan ivory for the price with gold kept for the `+`
   button and the discount badge. Say the word if you want gold prices.
2. **`cached_network_image`.** The brief asks for a cached network image; the
   app has none and every image is `Image.network`. Adding the package is a
   dependency change — approve it or I keep `Image.network` (Flutter's own
   in-memory cache already covers a session).
3. **Dead code.** Delete `lib/widgets/section_header.dart` and
   `lib/widgets/promo_carousel.dart`, or leave them?
4. **Scope per PR.** One PR for steps 1–5 (tokens → cards), then a second for
   6–7? Or a single PR? I do not merge anything without you asking.

## 7. What I cannot verify from this sandbox

- Flutter is not installed here, so `flutter analyze` / `flutter test` /
  running the app happen on CI (the workflow is wired and has been green). I
  will report the run id and result honestly, and flag anything I could not run.
- Real device rendering at 360 dp / 430 dp and 1.3× text scale. I will keep the
  layouts `LayoutBuilder`/`MediaQuery` driven and clamp text, but visual
  confirmation will come from your screenshots.
- The five Fresh listings still have no photo, so their cards show the designed
  placeholder; that is real, not a bug.
