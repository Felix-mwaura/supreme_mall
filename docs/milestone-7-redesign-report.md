# Milestone 7 — photo-first redesign

Branch `arena/070a7d25-supreme-mall`, PR [#13](https://github.com/Felix-mwaura/supreme_mall/pull/13).
References: `docs/design/app-screens.png`, `docs/design/product-cards.png`, and
the selected card mockup `docs/design/theme-navy-gold/07-cards-photo-first.png`.
Plan and honesty map: `docs/redesign-plan.md`.

## What changed

**Tokens and shared widgets**

- `AppText.cardPrice` (17, w800, ivory) and `AppText.sectionHeading`.
- `Corners.photoTop()` for a photo that meets the card's own top corners.
- New files, one widget each: `status_badge.dart`, `price_block.dart`,
  `skeleton_box.dart`, `supreme_search_field.dart`, `section_header_dark.dart`.
- `SupremeSearchField` replaces `DarkSearchField` and carries a real clear
  button that re-fires filtering, so clearing a search resets the list.

**Navigation**

- The selected tab is a solid gold pill with navy ink; its counter flips to
  navy-on-gold. Five tabs stay — the cart is live, so it keeps its own tab.

**Home**

- Deliver-to header: real chosen area, real cart count, notifications. The
  greeting is a single line instead of a two-line block.
- Brand hero panel (gradient + soft gold bloom), no photograph and no invented
  numbers.
- Services are a bento: Shopping and Food side by side, Fresh full width, each
  with its own accent and its real count of approved shops.
- Gold-bar section headers in Title Case with a gold "See all".
- Live-order strip: appears only when a real order exists, showing the order
  reference, the shop and the merchant-set status. There is no rider name
  because there is no riders table.

**Browse**

- Department groups use the same header with the department glyph in its own
  accent and a real merchant count. "Coming later" uses the same language.

**Product cards and detail**

- All four variants are photo-first: the image runs edge to edge and is clipped
  by the card, a circular gold `+` floats over the photo's top-right, one badge
  (a real `-N%` or a real out-of-stock) sits top-left, price is the loudest
  line and the name is a muted caption under it.
- The skeleton matches the new footprint, so nothing jumps when data lands.
- The product page price follows the card (ivory; gold stays on the button),
  and its stale "checkout is not open yet" copy is replaced with the real
  pay-on-delivery rule.
- `PromoCarousel` deleted: it rendered department taglines and nothing imported
  it.

## Deliberately not implemented

No ratings, reviews, review counts, wishlist, share, "Best seller", promo
banners or "100 OFF" pills. None of them has a table, and a card that invents
one is lying about a shop's offer. Each stays absent until the schema supports
it; the widgets that carry them take nullable data and render nothing.

## Verification

- `flutter analyze` and `flutter test` run on every push through
  `.github/workflows/flutter.yml`; the build job compiles a debug APK and a web
  bundle. All green on the final commit of this branch (run id in the PR).
- Flutter is not installed in the development sandbox, so the app was not run
  there. Rendering on device is confirmed from the CI APK.
- Widget tests updated only where a visible string genuinely changed
  (`SERVICES` → `Services`) and where the feed became lazier (scroll to a row
  instead of assuming a fixed offset).

## Not in this milestone

The merchant side: product CRUD, real photo uploads, and the order-status
buttons that move an order past `Received`. That is its own milestone and needs
schema and API work approved first.
