# Milestone 5 — the cart (and temporary demo photos)

Branch `arena/070a7d25-supreme-mall`.

---

## 1. What shipped

### 1.1 Database — `0004_cart`

`public.cart_items`, one row per `(customer_id, product_id)`:

| Column | Notes |
| --- | --- |
| `customer_id` | `profiles.id`, cascades on delete |
| `product_id` | `products.id`, cascades on delete |
| `quantity` | `1…99`, checked |
| `created_at` / `updated_at` | `updated_at` maintained by the existing `set_updated_at()` trigger |

RLS is on, with four policies and no back door:

- `select` / `update` / `delete` — `customer_id = auth.uid()` only. Staff cannot
  read what someone is about to buy.
- `insert` — the customer's own row **and** the product must be active, in stock,
  and sold by an approved business. The UI's check is a courtesy; this is the
  guarantee.

Deliberately **not** built: orders, payments, delivery fees, discounts. A cart
row is intent, not an order.

### 1.2 App

| File | What it does |
| --- | --- |
| `lib/models/cart.dart` | `CartLine` (price read live from the product, never copied) and `Cart` (item count, subtotal, lines grouped by merchant) |
| `lib/repositories/cart_repository.dart` | the only cart SQL: `lines`, `add` (tops up an existing line), `setQuantity`, `remove`, `clear` |
| `lib/services/cart_service.dart` | `ChangeNotifier` singleton — the shell, the badge, the product page and the cart tab all listen to one object. No state-management package added |
| `lib/screens/home/tabs/cart_tab.dart` | lines grouped by shop, quantity steppers, remove, subtotal, empty / error / skeleton states |
| `lib/widgets/product_card.dart` | optional `onAdd`: gold add control on the standard, featured and horizontal variants; hidden when the product is out of stock or the cart is not available |
| `lib/screens/catalogue/product_detail_screen.dart` | quantity stepper plus a real **Add to cart** in the pinned price bar, with the price multiplied by the chosen quantity |
| `lib/widgets/glass_bottom_nav.dart` | `NavTab.cart` added in the centre: Home · Categories · **Cart** · Orders · Profile |
| `lib/screens/home/customer_home_screen.dart` | cart tab in the stack, live badge from `itemCount`, cart loaded on sign-in and dropped on sign-out |

The order badge that used to show a hard-coded `1` is gone — it was invented. The
only badge now is the cart count, which is a real number of rows.

Checkout is **not** a button: the cart says "Checkout opens with the next
milestone" in a plain panel, because a gold button that cannot place an order is
the dead control this project keeps removing.

### 1.3 Temporary demo photos

The brief for this milestone was explicit: *add pictures now, remove them at
go-live*.

- Twelve of the seventeen demo products now carry a photograph, generated for
  this project and committed under `supabase/seed-assets/` (640×640 JPEG, ~700 KB
  for the set), served from the public repository.
- Applied by product name in `supabase/seeds/demo_catalogue.sql`, idempotently,
  and only to listings owned by the demo merchant account. A real business's
  listings are never touched.
- `supabase/seeds/remove_demo_images.sql` strips them in one statement, keyed on
  the URL prefix. After that the cards fall back to the department-tinted
  placeholder, which is the honest state until a merchant uploads a real photo.
- Five Fresh items (sukuma wiki, potatoes, bananas, avocado, dry maize) still use
  the placeholder — the image budget for this turn ran out before they were
  generated.

---

## 2. Verification

| Check | Result |
| --- | --- |
| `flutter analyze` | see the CI comment on the pull request |
| `flutter test` | new `test/cart_test.dart` (11 cases) plus the shell test updated to five tabs |
| Database | migration applied through the Supabase connector; `cart_items` exists with RLS enabled and four policies; `12 / 17` demo products now have `image_url` |

---

## 3. Known limitations

1. **Checkout does not exist.** No order is created, no delivery fee is quoted,
   nothing is charged.
2. **Stock is checked when adding, not when checking out.** Two customers can
   both hold the last item in their cart; resolving that belongs to checkout,
   where the order is created and stock is decremented in one transaction.
3. **One cart per customer, across all merchants.** The cart shows the per-shop
   split that checkout will use, but a single "pay" action does not exist yet.
4. **Five demo products still have no photo** (see above).
5. The cart badge counts items, not lines — three of the same item shows `3`.
