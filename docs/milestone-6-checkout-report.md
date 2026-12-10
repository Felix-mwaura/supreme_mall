# Milestone 6 — checkout and orders

Branch `arena/070a7d25-supreme-mall`. Builds on `0004_cart` (Milestone 5).

---

## 1. Database

### `0005_orders`

| Object | Purpose |
| --- | --- |
| `platform_settings` | one row holding `delivery_fee_kes` (100). The fee is a platform decision read by the app and applied by the server, not a constant in the app |
| `order_status` enum | `received → preparing → on_the_way → delivered`, plus `cancelled` |
| `orders` | one row per merchant per checkout; snapshots subtotal, delivery fee and total; `check` constraint proves `total = subtotal + fee` |
| `order_items` | name, unit price and line total **as they were when the order was placed** |
| `place_order(p_area, p_note)` | the only way an order is created |

`place_order` runs as its owner (`security definer`) and does, in one transaction:

1. rejects a signed-out caller, a blank area, or an empty cart;
2. locks every product in the cart (`for update of p`) and rejects anything no
   longer active, sold by an unapproved merchant, or short of stock — with a
   plain sentence the app can show ("Only 2 left of Tomatoes");
3. creates one order per merchant, with the fee applied per order;
4. copies each line into `order_items` with its price snapshot;
5. decrements stock and deletes the cart rows it consumed.

RLS afterwards: customers read their own orders; merchants read the orders placed
with them and may only move the status forwards (enforced by `guard_order_update`,
which also freezes money, ownership, area and timestamps). There is no insert
policy at all — the app has no path to forge an order or a price.

---

## 2. App

| File | What it does |
| --- | --- |
| `lib/models/order.dart` | `OrderStatus` (label + ladder position), `OrderItem`, `PlacedOrder` — amounts read from the row, never recomputed |
| `lib/repositories/order_repository.dart` | `deliveryFee()`, `history()`, `place()` (single RPC call) |
| `lib/screens/checkout/checkout_screen.dart` | delivery area + note, per-shop subtotal, fee, total, and a gold **Place order** button |
| `lib/screens/home/tabs/orders_tab.dart` | real orders: merchant, reference, items, amounts, delivery area, and the four-dot ladder at the order's true position |
| `lib/screens/home/tabs/cart_tab.dart` | the "checkout opens next milestone" panel is now a real **Checkout** button |
| `lib/screens/home/customer_home_screen.dart` | opens checkout, then switches to Orders and rebuilds it after a placement |

Honesty rules kept:

- If the delivery fee cannot be read, the total is **not** guessed: the fee says
  "Checking…" and the Place order button stays closed, because `place_order` adds
  its own fee and a total shown here must be the total charged.
- The ladder only fills up to the status the merchant has actually set.
- Nothing in checkout quotes a payment method that does not exist: the copy says
  pay-on-delivery, because card payment is not connected.

---

## 3. Verification

| Check | Result |
| --- | --- |
| Database | `orders_checkout` + `place_order_function` migrations applied through the connector; `orders`, `order_items`, `platform_settings` exist with RLS and policies |
| `place_order` end-to-end | exercised inside a transaction with a real customer's JWT claims: one order created, subtotal 300, fee 100, total 400, 2 units on 1 line — then rolled back (0 orders, 0 cart rows, no negative stock afterwards) |
| `flutter analyze` / `flutter test` / build | CI on the pull request |
| Tests added | `test/orders_checkout_test.dart`: status mapping, ladder positions, order parsing (including a dropped nameless line), and the checkout arithmetic with a fake fee |

---

## 4. Known limitations

1. **No payment.** Orders are pay-on-delivery; no gateway is connected and no
   money moves in the app.
2. **No merchant UI yet.** The database lets a merchant advance their own order,
   but the dashboard that does it is the next milestone, so orders sit at
   `Received` until then.
3. **No cancel path for customers.** `cancelled` exists in the enum and is
   rendered, but nothing sets it yet.
4. **One delivery fee per order**, flat from `platform_settings`; zones, weight
   bands and free-delivery thresholds are not modelled.
5. **No order detail screen** — each card lists up to three lines with a count of
   the rest.
