# Supreme Mall — Admin & Merchant Dashboards: Specification

**Status:** proposed, awaiting approval. No code has been written against this document.
**Date:** 2026-12-19
**Applies to:** `lib/`, `supabase/migrations/`, and the Supabase project `supreme_mall` (`gfqpjdtbhsipquvdfkfn`).

This document specifies everything required to build two new surfaces: the **Admin
dashboard** and the **Merchant dashboard**. It is written against the schema that
exists in `supabase/migrations/`, not against an imagined one, and it states plainly
where the current model cannot express the business.

---

## 1. Purpose

Supreme Mall is not a marketplace that brokers delivery. It is a **delivery operator
with a shopfront**:

- the platform takes the order,
- the platform delivers it with its own riders,
- the customer usually pays cash on delivery,
- the rider hands over the cash **after** the delivery,
- the platform owes each merchant the goods value **minus commission**.

Two dashboards follow from that:

| Dashboard | Who | Answers the question |
| --- | --- | --- |
| **Admin** | Supreme Mall staff | "Is the money right, and is anyone holding it?" |
| **Merchant** | Approved business owners | "What do I owe, what do I need to make, what must I hand over?" |

The admin dashboard is not a "verification screen with extras". Its core is a
**ledger**: commissions earned, riders holding cash, merchants awaiting payout.

---

## 2. Current state (verified in the repository)

### 2.1 What exists

| Table | Columns that matter here |
| --- | --- |
| `profiles` | `id`, `full_name`, `phone`, `role` (`customer` / `business_owner` / `admin`) |
| `businesses` | `owner_id`, `name`, `status` (`pending` / `approved` / `rejected`), `reviewed_by`, `reviewed_at`, `rejection_reason` |
| `business_documents` | metadata only — no upload, no storage bucket |
| `products` | `business_id`, `price`, `stock_quantity`, `is_active`, `image_url` |
| `orders` | `customer_id`, `business_id` (**required**), `status`, `delivery_area`, `subtotal_kes`, `delivery_fee_kes`, `total_kes` |
| `order_items` | quantity, unit price snapshot |
| `platform_settings` | a single row: `delivery_fee_kes = 100` |

Policies that already support the merchant dashboard:

- `products_insert_own`, `products_update_own`, `products_delete_own`
- `orders_update_merchant` — a merchant may advance **their own** order's status
- `guard_order_update()` restricts updates to the status column, forward-only

### 2.2 What is missing

| Missing | Consequence today |
| --- | --- |
| Commission of any kind | The platform earns nothing that it can account for |
| A rider, assignment or delivery table | Nobody records who delivered, or when |
| A remittance / settlement table | Cash a rider holds is invisible — the platform cannot know who owes it money |
| An order kind (`goods` / `errand` / `ride`) | `business_id` is `NOT NULL`, so errands and rides **cannot be represented** |
| A merchant payout record | A merchant's balance is a spreadsheet, not a number |
| `businesses` admin update policy | **Approval is impossible from any client.** `businesses_update_own` requires `owner_id = auth.uid()`, so the `is_admin()` escape hatch inside `guard_business_update()` can never be reached |

That last row is the single most quoted limitation in this document: an admin
dashboard cannot approve anything until a policy or an RPC exists.

### 2.3 A structural bug worth fixing before real orders exist

`place_order()` creates **one order per merchant** and charges
`delivery_fee_kes` on each. A two-shop cart therefore:

- charges the customer KES 200 for one trip,
- creates two "deliveries" that a single rider makes at once,
- produces two commission rows for one journey.

The product tagline is "One order. Multiple shops." The money model must either
charge one delivery fee per **trip** (a `trips`/`fulfilments` grouping), or state
explicitly that delivery is per merchant. This is cheap to change now and
expensive after balances exist.

---

## 3. Operating model

### 3.1 Roles

| Role | Sees | Can |
| --- | --- | --- |
| Customer | own orders, catalogue | order, pay on delivery |
| Merchant (`business_owner`) | own business, own orders, own products | accept/pack orders, manage products, view earnings |
| Rider | assigned deliveries | mark picked up / delivered, record cash collected, view own owed balance |
| Admin | everything | verify businesses, set commission, assign riders, confirm remittances, run payouts, adjust with reason |

A rider is **not** a new `profiles.role` value if it can be avoided — riders are
staff. Prefer a `riders` table with `profile_id` plus `is_active`, and keep
`profiles.role` unchanged (`customer` / `business_owner` / `admin`), so existing
RLS and the auth gate keep working untouched.

### 3.2 The three money flows

```
Customer ──(cash on delivery, via rider)──► Rider ──(remittance)──► Platform
                                                                      │
                                                     (goods − commission)
                                                                      ▼
                                                                  Merchant
```

Every flow must be a **ledger entry**, never a mutated column. A column can be
overwritten; a ledger row cannot, and money questions are always "what happened".

### 3.3 Order kinds

| Kind | Has merchant? | Has items? | Has rider? | Priced by |
| --- | --- | --- | --- | --- |
| `goods` | yes | yes | yes | item prices + delivery fee |
| `errand` | no | no (free-text task) | yes | quoted amount |
| `ride` / `boda` | no | no | yes (rider is the service) | quoted amount / distance |

Consequence: `orders.business_id` becomes nullable, `orders.kind` is added, and
`order_items` is only required for `goods`.

---

## 4. Data model additions

The DDL below is a specification sketch, not a migration to copy blindly. Every
table gets RLS on, an `updated_at` trigger where mutable, and no client write path
to money columns.

### 4.1 Commission

```sql
alter table public.departments
  add column commission_rate numeric(5,4) not null default 0.10;   -- 10 %

alter table public.businesses
  add column commission_rate numeric(5,4);                        -- optional override

-- Snapshot: the rate applied to THIS order, so changing a rate never rewrites history.
alter table public.orders
  add column commission_rate  numeric(5,4) not null default 0,
  add column commission_kes   numeric(12,2) not null default 0,
  add column merchant_payable_kes numeric(12,2) not null default 0;
```

Rules:

- The rate is resolved at placement: business override, else department rate.
- `commission_kes = round(subtotal * rate, 2)`; `merchant_payable_kes = subtotal - commission_kes`.
- Delivery fee is **not** commissionable — it is the platform's courier revenue.
- Commission must be computed inside `place_order()` (server-side), never by the phone.

### 4.2 Order kinds

```sql
create type public.order_kind as enum ('goods', 'errand', 'ride');

alter table public.orders
  alter column business_id drop not null,
  add column kind public.order_kind not null default 'goods',
  add column task_description text,        -- errands
  add column quoted_kes numeric(12,2);     -- errands / rides without items

alter table public.orders
  add constraint orders_goods_needs_business
    check (kind <> 'goods' or business_id is not null),
  add constraint orders_service_needs_quote
    check (kind = 'goods' or quoted_kes is not null);
```

### 4.3 Riders and assignments

```sql
create table public.riders (
  id            uuid primary key default gen_random_uuid(),
  profile_id    uuid not null unique references public.profiles (id) on delete restrict,
  vehicle       text not null,             -- 'boda' | 'car' | 'bicycle' | 'on_foot'
  phone         text not null,
  is_active     boolean not null default true,
  cash_cap_kes  numeric(12,2) not null default 0,   -- max cash they may hold at once
  created_at    timestamptz not null default now()
);

create table public.delivery_assignments (
  id             uuid primary key default gen_random_uuid(),
  order_id       uuid not null unique references public.orders (id) on delete restrict,
  rider_id       uuid not null references public.riders (id) on delete restrict,
  assigned_at    timestamptz not null default now(),
  picked_up_at   timestamptz,
  delivered_at   timestamptz,
  cash_collected_kes numeric(12,2),
  rider_fee_kes  numeric(12,2) not null default 0,
  assigned_by    uuid references public.profiles (id)
);
```

`delivery_assignments.order_id` is `unique` because one order is one trip — the
multi-shop question in §2.3 has to be settled before this is relaxed.

### 4.4 The ledger

One immutable row per money movement. Everything an admin screen displays is a
query over this table, not a stored total.

```sql
create type public.ledger_kind as enum (
  'sale',            -- customer owes/paid the order total
  'commission',      -- platform's cut of a sale
  'merchant_payable',-- what the platform owes the merchant
  'rider_fee',       -- what the rider keeps
  'rider_remittance',-- cash the rider hands back
  'payout'           -- money paid out to a merchant
);

create table public.ledger_entries (
  id           uuid primary key default gen_random_uuid(),
  kind         public.ledger_kind not null,
  order_id     uuid references public.orders (id) on delete restrict,
  business_id  uuid references public.businesses (id) on delete restrict,
  rider_id     uuid references public.riders (id) on delete restrict,
  amount_kes   numeric(12,2) not null,     -- signed: positive = platform receives
  method       text,                       -- 'cash' | 'mpesa' | 'bank'
  reference    text,
  note         text,
  created_by   uuid references public.profiles (id),
  created_at   timestamptz not null default now()
);

create index ledger_entries_business_idx on public.ledger_entries (business_id, created_at desc);
create index ledger_entries_rider_idx    on public.ledger_entries (rider_id, created_at desc);
```

Derived balances (views, not columns):

- **Merchant payable** = Σ `merchant_payable` − Σ `payout` for that business.
- **Rider owes** = Σ `sale` (cash collected) − Σ `rider_fee` − Σ `rider_remittance`.
- **Platform commission** = Σ `commission` over a period.

Writing to `ledger_entries` is **admin-only** and **RPC-only**; there is no insert
policy for any client role.

---

## 5. Security requirements

Non-negotiable, because every one of these is money:

1. **No money math on the phone.** Commission, payable, rider fee and totals are
   computed in `security definer` functions invoked from the app, or by triggers.
   The client sends quantities and addresses, nothing else.
2. **Approval needs a policy or an RPC.** Add one of:
   ```sql
   create policy businesses_update_admin on public.businesses
     for update to authenticated
     using (public.is_admin(auth.uid()))
     with check (public.is_admin(auth.uid()));
   ```
   or a `security definer` `approve_business(p_business_id uuid, p_approve boolean, p_reason text)`.
   Prefer the RPC: it can require a rejection reason and stamp `reviewed_by`/`reviewed_at`
   in one transaction.
3. **Ledger is append-only.** No `update` or `delete` policy for anyone. Corrections
   are a second, opposite entry with a `note` — that is what makes the books auditable.
4. **Riders see only their own assignments**, via a policy joining `riders.profile_id = auth.uid()`.
5. **Merchants never write to `orders`** except the status column, and only forward
   (`guard_order_update()` already enforces this).
6. **The first admin is promoted by hand** with the service role once, because
   `guard_profile_update()` blocks role changes from clients. Document that in
   `README.md` when this ships.
7. **Service-role key never leaves CI.** Existing rule; restated because payouts
   tempt shortcuts.

---

## 6. Admin dashboard — specification

Entry point: an admin session lands on its own shell (`AdminHomeScreen`), not the
customer tabs. Navigation: Overview · Verify · Orders · Money · Riders · Settings.

### 6.1 Overview

**Answers:** what needs me right now?

| Block | Data | Rule |
| --- | --- | --- |
| Pending verifications | `count(businesses where status='pending')` | tap → queue |
| Orders today | `count(orders placed_at >= today)` split by status | tap → board |
| Cash held by riders | Σ per-rider owed balance | tap → settlements |
| Commission this month | Σ `commission` entries MTD | tap → ledger |
| Merchants awaiting payout | Σ merchant payable − paid | tap → payouts |

Empty state: "Nothing needs you — no pending businesses, no unremitted cash."
Error state: per-block retry; one failing query must not blank the screen.

### 6.2 Verification queue

List of `businesses` where `status = 'pending'`, newest first:

- business name, owner name and phone (from `profiles`), departments, area
- submitted date, document count
- tap → business detail

**Business detail:**

- full profile: name, description, area, departments, owner contact
- documents list with viewer/download (requires the storage bucket from §4.5)
- **Approve** → `status='approved'`, `reviewed_by`, `reviewed_at`
- **Reject** → requires a typed reason, stored in `rejection_reason`
- both actions confirm in a dialog and show the resulting status

Acceptance criteria:

- approving flips the business into the customer catalogue immediately
- rejection without a reason is impossible (button disabled + server rejects)
- a non-admin session gets a 403, not an empty list

### 6.3 Orders board

Cross-merchant list, filterable by **kind** (goods / errand / ride), status, area,
rider, and date. Each row: order ref, kind, merchant (or "—" for errands),
customer, area, total, status, rider, age.

**Order detail:** items, customer notes, delivery area, money breakdown
(subtotal · delivery · commission · merchant payable), assignment controls
(assign rider, reassign), status history, and the ledger entries for the order.

Constraints:

- an errand or ride must render without a merchant and without items
- long merchant names and multi-item orders must not overflow at 360 dp
- assigning a rider already at their `cash_cap_kes` warns and requires confirmation

### 6.4 Money — commission ledger

Period selector (today / 7 days / 30 days / custom), grouped by merchant:

| Column | Source |
| --- | --- |
| Merchant | `businesses.name` |
| Gross sales | Σ `orders.subtotal_kes` |
| Commission rate(s) applied | distinct `orders.commission_rate` |
| Commission earned | Σ `orders.commission_kes` |
| Paid out | Σ `payout` entries |
| **Owed to merchant** | payable − paid |

Footer totals across all merchants, plus a platform-commission total for the period.
Export: CSV of the current filter (the one admin operation worth a file download).

### 6.5 Money — rider settlements

Grouped by rider, one row per settlement day:

| Column | Source |
| --- | --- |
| Rider | `riders` + profile name |
| Deliveries | count of assignments with `delivered_at` that day |
| Cash collected | Σ `cash_collected_kes` |
| Rider fee earned | Σ `rider_fee_kes` |
| **Owed to platform** | collected − fee |
| Remitted | Σ `rider_remittance` |
| **Outstanding** | owed − remitted |
| Action | **Record remittance** (amount, method, reference) |

This is the screen that answers "who is holding my money". It must be correct to
the cent and it must show negative/overpaid amounts rather than clamping them to zero.

### 6.6 Riders

List of riders with active status, vehicle, phone, current outstanding balance and
`cash_cap_kes`. Actions: add rider (from an existing profile), deactivate, edit cap.
A deactivated rider keeps their outstanding balance visible until settled.

### 6.7 Settings

- `delivery_fee_kes` (single row today)
- commission rate per department, and per-business overrides
- payout schedule (manual / weekly) — metadata only, no scheduler yet

Every change writes an audit row (`updated_by`, `updated_at`) and requires confirmation.

---

## 7. Merchant dashboard — specification

Entry point: `business_status_screen` becomes the merchant shell once
`status='approved'`. Navigation: Orders · Products · Earnings · Business.

### 7.1 Orders

Columns of `orders` where `business_id` = own business, newest first, grouped by
status with a count per group. Each card: ref, customer area, item count, total,
merchant net (payable), current status, time.

**Order detail** (read-only money): items and quantities, customer note, area,
`merchant_payable_kes`, and a single action: **Advance status**
(Received → Preparing → On the way → Delivered) — the transition
`orders_update_merchant` already allows.

Rules:

- advancing is forward-only; the guard trigger rejects anything else
- a merchant cannot mark Delivered before the rider does, if the platform's delivery
  is authoritative — decide in §10, decision 7
- sold-out items are flagged in the detail so the merchant can fix stock

### 7.2 Products

List: photo, name, price, stock, active toggle, department. Actions: create, edit,
archive. Form fields: name, description, price, previous price (optional), unit,
stock quantity, category, active.

Validation mirrors the database: price > 0, stock ≥ 0, name 2–80 chars.

**Photos** require the storage work in §4.5. Until then the product form shows the
existing placeholder and says photos are coming — it must not silently accept an
image and drop it.

### 7.3 Earnings

Read-only, merchant-scoped:

- gross sales, commission deducted, **net payable**, paid to date, balance
- per-order breakdown for the current period
- **no** payout initiation from the merchant app: payouts are an admin action

### 7.4 Business profile

Name, description, area, departments, phone — editable while `status='approved'`.
Review fields (`status`, `reviewed_*`, `rejection_reason`) are shown as read-only
status, never editable, and the guard trigger enforces that server-side.

---

## 8. Shared requirements

- **Design system:** reuse `SupremeGlassCard`, `Gaps`, `Corners`, `Shadows`,
  `AppText`, `LightRibbons`. No new colours, no new dependencies.
- **Money formatting:** one helper (`lib/utils/money.dart`) for every amount,
  including negative and zero.
- **States:** loading skeleton, empty explanation, retryable error — for every
  screen, matching existing patterns.
- **Accessibility:** 4.5:1 minimum on all text, 48 dp touch targets, correct at
  1.3× text scale on a 360 dp viewport.
- **Performance:** lists paginate at 40 like the storefront; ledgers paginate by
  date range, not by page number.
- **No fabricated data:** if a figure has no source, show "—" and a reason, never
  a plausible-looking placeholder.

---

## 9. Build order

| Step | Deliverable | Blocking reason |
| --- | --- | --- |
| 0 | Promote the first admin by hand; confirm `is_admin()` returns true | nothing else works without it |
| 1 | Migration: commission fields + snapshot in `place_order()` | money model must exist before any ledger |
| 2 | Migration: order kinds, riders, assignments, ledger, views, RLS | admin screens read from these |
| 3 | RPCs: `approve_business`, `advance_order`, `assign_rider`, `record_remittance`, `run_payout` | keeps money math server-side |
| 4 | Admin: verification queue and business detail | cheapest visible value |
| 5 | Admin: orders board with kind filter | needed to assign riders |
| 6 | Admin: rider settlements + remittances | the "who holds my money" screen |
| 7 | Admin: commission ledger + merchant payouts | requires steps 1–3 |
| 8 | Merchant: orders + status advance | policy already exists |
| 9 | Merchant: products (no photos) | policies already exist |
| 10 | Storage bucket + product photos + business documents | the risky infra step, done last on purpose |
| 11 | Rider flow: assign, pick up, deliver, remit | makes the ledger move |

Each step is reviewed before the next begins, per `AGENTS.md`.

---

## 10. Open decisions (owner input required)

1. **Commission basis** — flat platform %, per department, or per business override?
   (Recommendation: department default 10 %, per-business override, snapshot per order.)
2. **Delivery fee split** — of KES 100, how much is the rider's? Is the rider's fee a
   fixed amount or a percentage?
3. **Cash vs M-Pesa** — if customers can pay to a Till in advance, riders stop holding
   cash for those orders; does that start now or after the pilot?
4. **Rider float policy** — postpay only with a `cash_cap_kes`, or a prepaid float for
   trusted riders?
5. **Multi-shop carts** — one delivery fee per trip or per merchant? This changes
   `place_order` and must be answered before order data exists.
6. **Errand pricing** — fixed tariff per type, or a quote the admin/rider approves?
7. **Who marks Delivered** — rider, merchant, or both (with the platform arbitrating)?
8. **Payout cadence** — manual per request, or a weekly run? Who confirms?
9. **Commission on delivery fee** — confirm it is platform revenue only (recommended),
   not commissionable.
10. **Rider identity** — do riders sign in with the same Supabase auth as customers?

---

## 11. Acceptance checklist

Before either dashboard is called done:

- [ ] A non-admin session cannot read another merchant's orders, and cannot approve
      anything (403, verified by test)
- [ ] Approving a pending business makes it appear in the customer catalogue without
      an app restart
- [ ] `place_order()` stores the commission rate and amount, and the merchant payable
      equals subtotal − commission to the cent
- [ ] An errand order renders correctly with no merchant and no items
- [ ] A rider's outstanding balance equals collected − fee − remitted, including a
      partial remittance and an overpayment
- [ ] Ledger rows cannot be updated or deleted by any client role
- [ ] The commission ledger totals equal the sum of order commissions for the period
      (no double counting after payouts)
- [ ] Every screen has loading, empty and error states, and none overflow at 360 dp
      with 1.3× text
- [ ] `flutter analyze` clean, `flutter test` green, CI build passes

---

## 12. Appendix — where this code will live

| Concern | File |
| --- | --- |
| Admin shell + routes | `lib/screens/admin/` (new) |
| Merchant shell | `lib/screens/business/` (extend existing) |
| Rider flow | `lib/screens/rider/` (new) |
| Repository calls | `lib/repositories/admin_repository.dart`, `merchant_repository.dart`, `rider_repository.dart` (new) |
| Money helpers | `lib/utils/money.dart` (existing) |
| Models | `lib/models/ledger.dart`, `rider.dart`, `admin_stats.dart` (new) |
| Migrations | `supabase/migrations/0006_money_model.sql`, `0007_riders_ledger.sql` |
| Reused widgets | `supreme_glass.dart`, `section_header_light.dart`, `status_badge.dart`, `light_ribbons.dart` |

### Glossary

- **Payable** — what the platform owes a merchant for delivered goods.
- **Remittance** — cash a rider hands back to the platform after a delivery.
- **Settlement** — the reconciliation of a rider's day against what they hold.
- **Snapshot** — a value copied onto an order at placement so later edits cannot
  rewrite history.

---

*Nothing in this document has been implemented. It exists so the model can be
approved before any money table is created, because migrating real balances is the
one change on this project that cannot be done quietly.*
