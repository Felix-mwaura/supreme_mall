# Premium Dark Glass — implementation report

Branch `arena/070a7d25-supreme-mall` · pull request #11 · visual layer only.
Business logic, Supabase schema/auth/policies, navigation graph, models, routes
and providers are untouched.

---

## 1. What was implemented

### 1.1 Tokens (`lib/theme/app_colors.dart`)

Seven supporting tones were added underneath the six brand colours. The brand
palette itself is unchanged: Navy `#0B2D5B`, Ivory `#F8FAFC`, Royal Gold
`#D4A017`, Emerald `#27AE60`, Sky `#3498DB`, Charcoal `#4B5563`.

| Token | Value | Use |
| --- | --- | --- |
| `midnight` | `#061A33` | app background, top of the page gradient |
| `deepNavy` | `#0A2342` | glass card base, bottom of the page gradient |
| `glassBlue` | `#16416B` | glass card highlight, used translucent |
| `mutedText` | `#B8C7D9` | secondary text on dark |
| `glassBorder` | white 14 % | card hairline |
| `glassDivider` | white 10 % | dividers inside cards |
| `ambientGold` | gold 12 % | gold bloom behind icons, emerald note |

### 1.2 The glass recipe (`lib/theme/design.dart`)

```dart
glassSurface({double radius = Corners.card, bool selected = false, bool raised = false})
```

* Linear gradient, top-left → bottom-right: `glassBlue` at 78–86 % opacity into
  `deepNavy` at 90 % — the 70–85 % band the brief specifies, so what sits behind
  the card still reads through it.
* One hairline: white 14 %, or `gold @ 55 %` when `selected`.
* Radius comes from the shared scale (18–24 dp); no shadow — on a dark canvas a
  shadow is invisible work, the top-edge highlight does the lifting.
* `midnightBackground` is the single page gradient
  (`#061A33 → #04101F → #0A2342`), painted **once** per screen by the shell, never
  per card.
* `Glass.blurSigma = 14` is the documented blur budget. A real `BackdropFilter`
  is used on the bottom navigation bar only; every other translucent surface is a
  gradient fill, so no screen stacks blurs and the app stays smooth on an
  ordinary Android phone.

`darkSurface()` (`lib/widgets/dark_surface.dart`) now delegates to
`glassSurface()`, so every pre-existing dark card in the app inherited the new
look without a screen-by-screen rewrite.

### 1.3 Product cards — one widget, four variants (`lib/widgets/product_card.dart`)

`ProductCard` with `ProductCardVariant.standard / featured / compact / horizontal`,
plus `ProductCardSkeleton` for each shape.

| Element | Rule |
| --- | --- |
| Image | product photo when the merchant uploaded one, department-tinted placeholder otherwise |
| Discount badge | `-{discountPercent}%` **only** when `product.hasDiscount` (a real stored `compare_at_price`) |
| Out of stock | `OUT OF STOCK` in words; price drops to muted text — never colour alone |
| Wishlist | omitted — no wishlist exists in the data model |
| Rating | omitted — there is no `reviews` table |
| Add to cart | omitted — there is no cart table; the featured card's action is `View →`, which opens the real product page |
| Semantics | `button: true`, label `"<name>, KSh <price>[, out of stock]"` |
| Text scaling | clamped at 1.3× inside the card so a price can never break grid alignment |

### 1.4 Screens

* **Home** (`tabs/home_tab.dart`, rewritten): logo header with the notification
  sheet, time-of-day greeting with the saved delivery area, glass search field
  (keyboard-search wired, gold submit arrow appears only when there is text),
  service tiles for Shopping / Food / Fresh with **real** approved-merchant
  counts, the later services (Rides · Boda · Errands · Home) marked `SOON`,
  nearby merchants carousel, latest listings as compact cards, skeleton, error
  and empty states.
* **Browse / Categories** (`tabs/categories_tab.dart`): title and subtitle, live
  search with debounce, `All / Shopping / Food / Fresh` filters whose selected
  state is a gold outline on a translucent gold fill, merchants grouped by
  department with accurate counts, and the Coming later block.
* **Product page** (`catalogue/product_detail_screen.dart`): large image with
  glass overlay back control, glass "About this item" and merchant panels on a
  midnight gradient, and a new pinned glass price bar carrying the price plus an
  honest line about ordering. No quantity stepper and no "Add to cart", because
  there is no cart yet.
* **Orders** (`tabs/orders_tab.dart`): dark glass empty state with a labelled
  tracking preview. Still no invented orders.
* **Registration** (`welcome_screen.dart`, `widgets/role_option_card.dart`): navy
  canvas, brand hero, two glass role panels, **one** gold primary action
  (customer path) with the business path gold-outlined, emerald verification
  note, gold sign-in link. All copy, fields, validation and navigation preserved.
* **Sign-up result** (`auth/signup_result_screen.dart`): dark glass steps panel
  and gold primary action.
* **Shell** (`home/customer_home_screen.dart`): midnight canvas, single page
  gradient, always-light status bar.
* **Navigation** (`widgets/glass_bottom_nav.dart`): glass bar, gold active icon
  and label with a 14 % gold pill, muted inactive labels, tabs
  **Home · Categories · Orders · Profile**.

### 1.5 Colour discipline

Gold is used for: the active nav tab, primary CTAs, important prices, the
selected-filter outline, and focus. Service identity is Sky = Shopping,
Gold = Food, Emerald = Fresh — on icons and tints only, never a full gold card.
Navy family is the foundation everywhere else.

---

## 2. Files changed

```
lib/theme/app_colors.dart                     + 7 supporting tones
lib/theme/design.dart                         glassSurface, midnightBackground, Glass
lib/widgets/dark_surface.dart                 darkSurface now delegates to glass;
                                              DarkSearchField gains onSubmitted +
                                              an optional trailing action
lib/widgets/product_card.dart                 four variants + skeletons
lib/widgets/glass_bottom_nav.dart             glass bar, gold active tab
lib/widgets/role_option_card.dart             glass role panel, gold/outline action
lib/screens/home/customer_home_screen.dart    midnight shell, single gradient
lib/screens/home/tabs/home_tab.dart           rewritten
lib/screens/home/tabs/orders_tab.dart         dark glass empty state
lib/screens/welcome_screen.dart               dark registration screen
lib/screens/catalogue/product_detail_screen.dart  glass panels + pinned price bar
lib/screens/auth/signup_result_screen.dart    dark glass
test/product_card_test.dart                   new — 12 cases
test/home_screen_test.dart                    labels updated to the new shell
```

No package was added. No model, route, provider, table, policy or auth flow was
renamed or changed.

---

## 3. Verification (GitHub Actions, this branch)

| Job | Result |
| --- | --- |
| `flutter analyze` | **pass** — no errors, no warnings (infos only, from the Flutter 3.50 `package:flutter/material.dart` deprecation notice and from `anonKey`) |
| `flutter test` | **pass** — full suite green, including 12 new product-card cases |
| Build debug APK + web bundle | **pass** |
| `flutter-apk.yml` release demo APK | **pass** — artifact `supreme-mall-demo-apk`, 52.7 MB, run 48592953637 |

`dart format` was **not** machine-run: this workspace has no Flutter/Dart SDK and
the sandbox cannot reach `storage.googleapis.com` to install one. The code is
written to the project's 100-column style by hand; the analyzer gate in CI is
clean.

---

## 4. Known limitations

1. **No cart, checkout or orders.** There is no `orders` or `cart` table in the
   schema, so there is no add-to-cart button, no quantity stepper and no live
   order tracking panel. The product page and Orders tab say so instead of
   showing a dead control.
2. **No ratings.** There is no `reviews` table; no star row is rendered anywhere.
3. **No wishlist.** Not implemented, so not drawn.
4. **Blur** is a real `BackdropFilter` on the navigation bar only. Elsewhere the
   translucency is a gradient fill — cheaper on mid-range GPUs and visually
   indistinguishable at these opacities.
5. **Sign-up forms** (`SignupScaffold`, customer and business forms) keep their
   ivory field panels under the navy header. The fields, validation and inline
   error styling were left exactly as they are; moving Material text fields onto
   a dark fill would have risked input contrast for no functional gain. This is
   the remaining light surface in the flow.
6. **`config_missing_screen`** stays light — it is the developer-only warning
   shown when `env.json` is absent and never appears to a customer.
7. Merchant photography is whatever merchants upload; the cards never substitute
   a stock photo for a missing one.
