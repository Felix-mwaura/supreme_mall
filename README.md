# Supreme Mall

[![Flutter CI](https://github.com/Felix-mwaura/supreme_mall/actions/workflows/flutter.yml/badge.svg?branch=main)](https://github.com/Felix-mwaura/supreme_mall/actions/workflows/flutter.yml)

**One app. Multiple services. Endless solutions.**
A Flutter app for Supreme Solutions Ltd — an integrated marketplace and service-booking
platform launching in Nyeri, Kenya.

### Install the latest build

**[Download the demo APK](https://github.com/Felix-mwaura/supreme_mall/releases/latest/download/supreme-mall-demo.apk)**

That link never changes: it always serves the newest build from `main`, published
automatically by the *Flutter APK* workflow. The release title and notes state the
version and commit, so you can tell which build you are holding. Every build stays
listed under [Releases](https://github.com/Felix-mwaura/supreme_mall/releases).

The APK is signed with the Android **debug keystore**: for testing only, it cannot
replace a Play Store build. Requires Android 5.0 (API 21) or newer. If the link
reports *Not Found*, no build has been published since this was written — run the
*Flutter APK* workflow on `main`.

---

## For AI agents and contributors

If you are an automated agent (Codex, Claude Code, Cursor, Copilot) or picking this
up cold, read **[`AGENTS.md`](AGENTS.md)** first. It carries the run commands, the
hard rules (brand, no invented data, no new dependencies, no milestone hopping), the
database and Flutter pitfalls this project has already hit, and the definition of
done for a change.

The short version: run `flutter analyze && flutter test` before claiming anything
works, never fabricate catalogue or order data, reuse the widgets in `lib/widgets/`,
and stop for review at the end of each milestone.

---

## What is built so far

**Milestone 1 — Home screen and account paths (customer + business sign-up).**

| Screen | File | Notes |
| --- | --- | --- |
| Home | `lib/screens/welcome_screen.dart` | Brand hero, the seven department pills (Phase 1 live / later-phase "soon"), and the two account paths: **Sign up as a customer** and **Sign up as a business** |
| Customer shell | `lib/screens/home/customer_home_screen.dart` | Floating glass nav over an `IndexedStack` of five tabs; each tab keeps its own scroll position |
| Home tab | `lib/screens/home/tabs/home_tab.dart` | "Bento" grid: hero Shopping + medium Food/Fresh + four "soon" tiles, active order card, nearby merchants |
| Categories tab | `lib/screens/home/tabs/categories_tab.dart` | Directory of businesses grouped by department, search + filter chips, "coming soon" block |
| Orders tab | `lib/screens/home/tabs/orders_tab.dart` | Active order with a Received → Preparing → On the way → Delivered ladder, plus history |
| Profile tab | `lib/screens/home/tabs/profile_tab.dart` | Real identity from `profiles`, account/support rows, working sign out |

**Milestone 2 — Supabase foundation and real authentication.**

| Screen | File | Notes |
| --- | --- | --- |
| Auth gate | `lib/screens/auth/auth_gate.dart` | Root widget. No session → welcome screen; customer → dashboard; business owner → business status |
| Customer sign-up | `lib/screens/auth/customer_signup_screen.dart` | Creates a Supabase user (email + password), profile row via trigger; email is required now |
| Business sign-up | `lib/screens/auth/business_signup_screen.dart` | Creates the user, then the `businesses` row (`status = 'pending'`) and its `business_departments` link |
| Sign in | `lib/screens/auth/sign_in_screen.dart` | Real `signInWithPassword`, password reset by email, inline error mapping |
| Business status | `lib/screens/business/business_status_screen.dart` | Reads its real status; can pull to refresh. Approval is not possible from the app |
| Config error | `lib/screens/config_missing_screen.dart` | Explains a build made without Supabase credentials, instead of failing later |
| Application result | `lib/screens/auth/signup_result_screen.dart` | Post-submission confirmation for both account types |

**Milestone 3 — customer storefronts (Shopping first, Food and Fresh reuse it).**

| Screen | File | Notes |
| --- | --- | --- |
| Storefront | `lib/screens/catalogue/storefront_screen.dart` | One widget per department: branded header, area, rounded search (320 ms debounce), category chips, responsive grid, pull to refresh, loading / empty / error states |
| Product detail | `lib/screens/catalogue/product_detail_screen.dart` | Photo, merchant, price with real previous price, unit, availability, description, and the real add-to-cart action |
| Merchant directory | `lib/screens/home/tabs/categories_tab.dart` | Rewritten: real approved merchants grouped by department, search, department chips, "coming later" departments kept visibly separate |
| Home "Near you" | `lib/screens/home/tabs/home_tab.dart` | Live merchants split by department; tiles open their storefront; area chip edits the saved area |

**Milestone 7 — photo-first redesign.**

| Surface | Notes |
| --- | --- |
| Product cards | Photo full-bleed to the card's own top corners, circular gold add, one badge from real data only (a stored previous price or zero stock), biggest text is the price, name muted beneath |
| Home | Deliver-to header with the real area and real cart count, brand hero panel, Shopping + Food side by side with Fresh full width, gold-bar section headers, live-order strip that appears only when a real order exists |
| Browse | Merchants grouped under the same header with the department accent and a real count |
| Product detail | Ivory price to match the card, gold call to action, pay-on-delivery copy |

No ratings, reviews, wishlist, "Best seller" or promotions are drawn: there is no
table behind any of them. Full detail:
[`docs/milestone-7-redesign-report.md`](docs/milestone-7-redesign-report.md).

Catalogue reads live in `lib/repositories/catalogue_repository.dart`; no screen
falls back to sample data any more — there is no `demo_data.dart` left.
Full detail: [`docs/milestone-3-report.md`](docs/milestone-3-report.md).

Data access lives in `lib/services/auth_service.dart` (auth + profile + own business),
with typed errors surface-mapped by `lib/utils/auth_errors.dart`.

Design references are taken from the Developer Brief (sections 3–5) and the
Phase 1 Roadmap (sections 2.1, 2.2 and 7 for the commission/department structure).

### Database (Supabase)

Project **supreme_mall**, ref `gfqpjdtbhsipquvdfkfn`, eu-central-1, Postgres 17.
The deployed schema is reproduced for review in `supabase/migrations/`
(`0001_foundation`, `0002_catalogue`, `0003_guard_service_context`).

- Tables: `departments` (7 seeded, ids mirroring `lib/models/department.dart`),
  `profiles`, `businesses`, `business_departments` (many-to-many), `business_documents`,
  `product_categories` (11 seeded across Shopping/Food/Fresh) and `products`.
- A new `auth.users` row creates its `profiles` row automatically; `account_type`
  metadata can only produce `customer` or `business_owner`.
- RLS is on for every table. Owners see only their own profile/business/documents;
  `guard_*` triggers stop a user changing their own `role` or a business's review
  fields — those are administrator-only (`is_admin()`).
- Customers can read approved businesses and their **active** products only; pending
  merchants and inactive listings never leave the database. A merchant has full control
  of their own products but cannot move one to another business.
- Passwords never touch our tables: Supabase Auth owns credentials.
- Local demo catalogue: [`supabase/seeds/demo_catalogue.sql`](supabase/seeds/demo_catalogue.sql)
  (three stores, 17 products, two out of stock and one inactive, so every state is visible).

### Design system
- Design language: **Supreme Liquid Glass** — translucent rectangular cards with a
  lit top rim, a diagonal reflection inside the card, soft inner light and shadow
  (`lib/widgets/supreme_glass.dart`). One recipe, no per-card blur.
- Type: **Nunito** (bundled, 400–800) for every reading surface; **Caveat** for the
  promo line and the greeting only. Both SIL OFL 1.1, licences in `assets/fonts/`.
- Palette in `lib/theme/app_colors.dart`: the owner's emerald system — Deep
  Emerald `#173F35`, Golden Yellow `#F9B928` (fills) and `#8A6508` (gold as text
  on cream), Off-white `#F7F6F0`, Charcoal `#252A29`, Accent Orange `#F47732`.
  Spec and mockup: [`docs/design/theme-emerald-gold/theme-spec.md`](docs/design/theme-emerald-gold/theme-spec.md).
  The older navy names remain as aliases that now resolve to these values.
- Type scale in `lib/theme/app_text.dart`.
- `ThemeData` is intentionally minimal (`lib/theme/app_theme.dart`) so component styling
  lives in the reusable widgets and does not depend on version-specific theme classes.

### Project structure

```
lib/
  main.dart                     app entry: Supabase init, then AuthGate
  config/
    env.dart                    SUPABASE_URL / SUPABASE_ANON_KEY from --dart-define
    app_config.dart             review window, support address
  models/
    department.dart             the seven service departments + Phase 1 flags
    account_role.dart           customer vs business
    app_profile.dart            profiles row (+ delivery_area)
    catalogue.dart              product, category and merchant summary
    business_application.dart   businesses row + status enum
  data/
    demo_data.dart              sample orders only (catalogue is live)
  repositories/
    catalogue_repository.dart   the only catalogue queries (department/merchant/search)
  services/
    supabase_bootstrap.dart     initialises Supabase once, exposes client + AuthService
    auth_service.dart           sign up / sign in / sign out / reset / load profile
  screens/
    welcome_screen.dart         entry screen (account paths)
    home/                       customer dashboard (Bento)
    catalogue/                  storefront + product detail (shared by all departments)
    business/                   business status while awaiting approval
    auth/                       sign-up, sign-in, result, auth gate
  theme/                        colours, text styles, theme
  utils/
    validators.dart             phone / email / password / terms validation
    auth_errors.dart            Supabase error → human message
    money.dart                  KSh formatting
  widgets/                      buttons, logo, nav, cards, form fields, banners
supabase/migrations/            deployed schema, for review
supabase/seeds/                 local demo catalogue
test/                           widget + unit tests
```

## Running it

The Supabase URL and **publishable** key are injected at build time so no
credentials are committed:

```bash
cp env.example.json env.json      # then paste your project values
flutter pub get
flutter run --dart-define-from-file=env.json
flutter test
flutter analyze
```

`env.json` is git-ignored. Never put the service-role key in it — the client only
needs the publishable key, and RLS enforces the rest.

Without `env.json` the app opens a configuration screen explaining what is missing
instead of throwing network errors at the first tap.

### Troubleshooting: "Supabase credentials" screen

These values are compiled into the app. If the screen appears, the build never
received them — restarting or hot-reloading will not help.

| What the screen says | Cause | Fix |
| --- | --- | --- |
| No credentials in this build | the flag was never passed | start from a terminal with `--dart-define-from-file=env.json`, or use the committed `.vscode/launch.json` (F5) |
| The anon key is missing | `SUPABASE_ANON_KEY` spelt differently or absent in `env.json` | names are case-sensitive: `SUPABASE_URL`, `SUPABASE_ANON_KEY` |
| The project URL is missing | `SUPABASE_URL` spelt differently or absent | same |
| All present, still failing | an old build is installed | `flutter clean && flutter run --dart-define-from-file=env.json` |

Android Studio and VS Code **Run buttons do not pass extra arguments**: add
`--dart-define-from-file=env.json` under *Additional arguments* in your run
configuration, or use the included launch file. `env.json` must sit in the
project root, next to `pubspec.yaml`.

## Design preview (no Flutter SDK needed)

`design_preview/index.html` is a static HTML mock of the built screens for quick
client review. Serve it with any static file server:

```bash
cd design_preview && python3 -m http.server 3000
```

## Current limitations

- **Email confirmation is off** (Supabase auto-confirm) because no custom SMTP or
  domain exists yet. Sign-up therefore produces an active session immediately.
  Pre-pilot this becomes a 6-digit OTP typed into the app — not a magic link.
- Password reset sends a Supabase email and needs the project's redirect allow list;
  with the built-in mailer it only reaches project members until custom SMTP exists.
- The password floor in Supabase Auth is 6 characters; the client requires 8 with a
  letter and a number. The stricter client rule is what real users meet.
- Business documents are collected as metadata columns; the upload + review workflow
  arrives with the admin milestone.
- Merchants cannot upload product photos yet (needs the merchant dashboard and a
  Storage bucket), so listings show a department-tinted placeholder. `image_url` is
  already read, with fade-in and a broken-image fallback.
- Orders are real: `orders` / `order_items` written by `place_order`, read back per customer.
- No ratings or reviews: there is no data model for them, so none are displayed.
- The storefront loads a single page of 40 listings; the repository is paginated
  (`limit`/`offset`) and "load more" arrives with real volume.
- **Cart and checkout are live.** The shell has five tabs (Home, Categories,
  Cart, Orders, Profile). `place_order()` creates one order per merchant, snapshots
  prices, decrements stock and empties the cart in a single transaction. Card
  payment is not connected: orders are pay-on-delivery for now.

## Suggested next steps

1. Merchant dashboard: product CRUD and photo uploads, plus advancing an order
   along the delivery ladder (the database already permits a merchant to move
   their own order forwards).
2. Delivery zones and an address book per town.
3. Favourites, once the MVP scope is agreed and a table exists.
4. Pre-pilot: custom SMTP + OTP email confirmation, card payment, then pilot launch.
