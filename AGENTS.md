# AGENTS.md — operating manual for AI coding agents

Read this before changing anything. It is written for an agent that has just been
dropped into this repository and needs to know what the project is, how to run it,
what it must not break, and where the bodies are buried.

Humans: the project overview lives in [`README.md`](README.md). This file is the
short, blunt version for automation.

---

## 1. What this project is

A Flutter app for **Supreme Solutions Ltd**: an integrated marketplace and
service-booking platform launching in **Nyeri, Kenya**. One customer app, one
merchant side, one admin side.

Seven departments exist (`lib/models/department.dart`). Only three sell listings in
Phase 1 — **Shopping, Food, Fresh**. Rides, Boda, Errands and Home services are
shown in the UI as "soon" and have no implementation. Do not make them look
operational.

| | |
| --- | --- |
| Language / UI | Dart 3, Flutter (`environment: sdk: ^3.13.7`) |
| Backend | Supabase — Postgres 17, Auth, RLS. Project ref `gfqpjdtbhsipquvdfkfn` |
| Dependencies | `supabase_flutter`, `cupertino_icons`. **That is all.** |
| State management | None (plain `StatefulWidget` + `FutureBuilder`). Not a gap to "fix". |
| Routing | `Navigator.push` with `MaterialPageRoute`. **No `go_router`.** |

---

## 2. Run it

```bash
cp env.example.json env.json     # paste SUPABASE_URL + SUPABASE_ANON_KEY
flutter pub get
flutter analyze                  # must be clean
flutter test                     # must be green
flutter run -d chrome --dart-define-from-file=env.json
```

**The number-one time-sink in this repo** is starting the app without
`--dart-define-from-file=env.json`. The keys are compiled in at build time, so the
app shows a "Supabase credentials" configuration screen and a restart or hot
reload will not help — Android Studio and VS Code *Run* buttons do not forward
those arguments. That screen is working as designed; fix the launch command.

`env.json` is git-ignored. Only the **publishable / anon** key goes in it. The
service-role key must never appear in this repository, in `env.json`, in a Dart
file, in a commit message, or in chat.

---

## 3. Hard rules — do not violate these

These come from the project owner and have cost real work when ignored.

1. **Do not redesign or rewrite.** Fix the specific problem you were asked about.
   No drive-by refactors, no "while I was in there" screen rebuilds.
2. **The brand is fixed.** Deep Emerald `#173F35`, Golden Yellow `#F9B928`
   (fills) and `#8A6508` (gold as ink on cream), Off-white `#F7F6F0`, Charcoal
   `#252A29`, Accent Orange `#F47732`
   (`lib/theme/app_colors.dart`). Department accents stay as they are. Department
   accent ≠ theme: never re-theme a screen per department.
3. **Do not change navigation** — the four-tab customer shell
   (`Home / Explore / Orders / Profile`) is settled. "Explore" is the merchant
   directory that the code still calls `categories`; rename the UI, not the enum,
   unless you are prepared to touch every tab reference. There is no cart tab yet,
   deliberately: it needs the orders table.
   The customer screens use the **editorial ivory** direction chosen by the owner
   (rule 14); the home "bento" service hub it replaced is gone.
4. **Never fabricate data — including sample rows left in place "for the build".**
   A fake order that says "On the way" is a lie about the customer's money. If the
   table does not exist, the screen says so and offers the next real action. No
   invented prices, discounts, ratings, delivery fees, stock levels, review counts,
   prep times or "success" toasts: if the column does not exist, the UI does not
   show it. This is the most frequently repeated instruction in the project's
   history.
5. **No decorative or no-op controls.** If a button, chip, toggle or search field
   cannot do its job, remove it or wire it — do not ship it looking live.
6. **Inspect before you create.** Search `lib/widgets/` and `lib/screens/` first.
   Reuse (`lightCard`/`darkSurface`, `SectionHeader`, `MerchantCard`,
   `PromoCarousel`, `ProductCard`, `CatalogueImage`, `AppButton`). Duplicate
   components are a defect.
7. **Keep `const`** wherever it is already valid. Do not strip it to make an edit
   easier.
8. **Package imports**: `package:supreme_mall/...`, not relative parent paths.
9. **No new dependencies without written justification.** No state-management
   package, no router package, no HTTP client (Supabase client covers it), no
   image-caching package until uploads exist.
10. **Do not upgrade the toolchain** (Gradle 9.3.1, AGP 9.1.1, Kotlin 2.4.0,
    Java 17). These are verified working. Check before you touch, and do not touch
    without a reason.
11. **Schema, RLS policy, auth and environment changes need their own
    justification** and their own review. RLS *is* the security boundary; the
    client is untrusted by design.
12. **Never claim `analyze` / `test` / a build passed unless you actually ran it.**
    If the environment has no Flutter SDK, say so explicitly in your report. This
    has happened: Milestone 3's Dart code was written in a sandbox with no SDK and
    is still unverified by a compiler. Do not add to that pile.
13. **Do not start a new milestone without the owner's review of the current one.**
    Stop, summarise, present, wait.
14. **Customer surfaces follow the editorial ivory direction** (owner decision,
    Milestone 4): `AppColors.ivory` canvas, navy ink, serif only for greetings and
    section titles (`AppText.serifDisplay` / `serifTitle`), gold only for actions
    and the single accent that matters, everything spaced and rounded from
    `lib/theme/design.dart`. The merchant dashboard keeps the dark bento palette.
    Do not mix the two on one screen while converting.

---

## 4. Where things live

```
lib/
  main.dart                     Supabase init, then AuthGate
  config/env.dart               SUPABASE_URL / SUPABASE_ANON_KEY from --dart-define
  models/                       department (7, static), app_profile, business_application, catalogue
  repositories/catalogue_repository.dart   every catalogue read (the only place that queries products)
  services/auth_service.dart    sign up / in / out / reset, profile, own business
  services/supabase_bootstrap.dart         init once; exposes client + AuthService
  screens/welcome_screen.dart   signed-out entry, both account paths
  screens/auth/                 auth_gate, customer signup, business signup, sign in, result
  screens/home/                 customer shell + tabs (home, explore, orders, profile)
  screens/catalogue/            storefront_screen (one for all departments) + product_detail_screen
  screens/business/             business_status_screen (merchant side has no dashboard yet)
  theme/                        app_colors, app_text, app_theme, design (spacing/radius/shadow/motion tokens)
  utils/                        validators, auth_errors (AuthErrorMapper), money (ksh)
  widgets/                      reusable components — look here before building anything
supabase/migrations/            0001_foundation, 0002_catalogue, 0003_guard_service_context (applied)
supabase/seeds/demo_catalogue.sql   3 demo stores, 17 products, 2 out of stock, 1 inactive
docs/                           milestone reports, ui-direction, product-model-decisions (+ .docx/.pdf)
tools/export_doc.py             Markdown → Word/PDF for the docs
design_preview/index.html       static HTML mock; view without a Flutter SDK
```

**Architecture in one sentence:** `AuthGate` reads the session and the user's role,
then shows the welcome screen, the customer shell or the business status screen;
screens never talk to Supabase directly — they call `AuthService` or
`CatalogueRepository`, which return models from `lib/models/`.

---

## 5. Database

- Project **supreme_mall**, ref `gfqpjdtbhsipquvdfkfn`, eu-central-1, Postgres 17.12.
- **0001–0003 are already applied. Never re-run 0001's DDL.**
- Any new migration gets a file in `supabase/migrations/` (numbered, snake_case) so
  the schema in git matches what is deployed. `0002` and `0003` are mirrors of what
  ran, not the artefact that ran.
- Read policy, condensed: anonymous and signed-in customers see **active products of
  approved businesses only**; merchants own their rows (`*_own` policies) and a
  trigger stops a product being moved to another business; `guard_*` triggers block
  non-admins from changing `role`, review fields or `business_id`.
- Demo accounts: `demo.customer@suprememall.test` and
  `demo.business@suprememall.test` (password in `docs/milestone-3-report.md`).
  Throwaway test users on a development project — never real credentials.
- Department ids: `shopping`, `food`, `fresh`, `rides`, `boda`, `errands`, `home`.
  `departments` uses `is_active`, not `active`.

### PostgREST pitfalls that have already bitten this repo

- **A filter on an embedded relation is silently ignored unless the embed is
  `!inner`.** `.eq('product_categories.department_id', x)` does nothing on a
  `product_categories(...)` embed; it must be `product_categories!inner(...)`.
  Both `products` and `businesses` depend on this.
- `numeric` columns may arrive as a `String`. Parse with the tolerant `_toDouble`
  pattern already in `lib/models/catalogue.dart`.
- The connector's multi-statement `execute_query` returns only the last statement's
  rows — verify each statement separately.
- Seeding `auth.users` by hand: use `''` (empty string, not NULL) for
  `confirmation_token`, `recovery_token`, `email_change`, `email_change_token_new`,
  or GoTrue rejects the account.
- Guard triggers deliberately allow requests with **no user context** (migrations,
  service-role jobs). That is migration `0003`'s fix, not a hole to "tighten".

---

## 6. Flutter pitfalls that have already bitten this repo

- **Never** `.withOpacity()` / `.withValues()` — the project uses literal
  `const Color(0xRRGGBBAA)` so results are identical across Flutter versions.
- A `BoxDecoration` may not have both `color` and `gradient`.
- Shrink-wrapped bottom sheets (`Column(mainAxisSize: min)`) need
  `ConstrainedBox(maxHeight: …)`, not `Flexible` — `Flexible` throws a layout
  assertion there.
- Grid tiles use a **fixed `mainAxisExtent`**, not `childAspectRatio`, so a 320 dp
  phone cannot overflow at large text sizes. Card text is clamped with
  `MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3)`, which is what that tile
  height is measured against. Keep the two in sync.
- Minimum touch target is **48 dp**; `DarkChip` and the area chip achieve it with an
  invisible padded hit area rather than a bigger pill.
- Deleting a class leaves orphans: after removing a class, grep its name *and* its
  helper top-levels (this repo has had leftover `demoMerchants`/`merchantsFor`).
- No brace-counting scripts or ad-hoc regex refactors. Read the file.

---

## 7. Tests

```bash
flutter test                       # 6 files, 37 tests
flutter analyze --no-fatal-infos   # errors and warnings must be zero
```

CI (`.github/workflows/flutter.yml`) runs these two commands plus a real build on
every pull request and on `main`: it produces a **debug APK** (uploaded as a run
artefact, installable on a phone) and the **web bundle**. Analysis proves the code
type-checks; only the build proves Gradle, the manifest, Kotlin and asset packaging
work. `--no-fatal-infos` is deliberate: Flutter 3.47 deprecates
`package:flutter/material.dart` in favour of `package:material_ui/material_ui.dart`,
which flags **every** file in the project. Errors and warnings still fail the build;
adopting `material_ui` is an open decision, not something a red build should force.

- `test/*_test.dart` — pure unit tests for models and `AuthErrorMapper`.
- Widget tests construct the screen under test with `home:` and pump-and-settle.
- `SupabaseBootstrap.isInitialized` is **false** in tests, so repositories return
  empty lists. Screens therefore render their honest empty states; assertions rely
  on that. Do not add a fake Supabase client to make a screen "look full".
- `IndexedStack` keeps hidden tabs mounted: scope finders to the visible tab.
- Any new widget should come with a test for its state logic, not its pixels.
- Widget tests run on a default 800x600 surface. The Home tab scrolls: call
  `tester.ensureVisible(...)` before tapping anything below the fold, or the tap
  lands outside the render tree (this has already failed CI once).

---

## 8. Current state (read this before planning work)

- **Milestones 1 and 2 are merged** (auth, profiles, business applications, RLS).
- **Milestone 3 is implemented but unverified**: Supabase-backed storefronts,
  product detail, merchant directory, delivery area — PR open, **never compiled**
  (no SDK in the authoring sandbox). Treat the build as unknown until
  `flutter analyze && flutter test` has actually run.
- **Merchants have no UI.** Products can only be created with SQL today.
- **No cart, no checkout, no orders tables, no commission, no payouts, no favourites,
  no ratings, no image uploads.**
- The proposed next steps, with reasoning and open questions, are in
  [`docs/product-model-decisions.md`](docs/product-model-decisions.md). **Read §2
  before touching anything catalogue- or merchant-related**, and do not start that
  work until its §9 sign-off checklist is answered.

---

## 9. Definition of done for a change

1. `flutter analyze` clean, `flutter test` green — or an explicit statement that you
   could not run them, and why.
2. No new dependency; no toolchain change; no secrets.
3. Reused existing widgets/theme; nothing duplicated.
4. Loading, empty, error and unavailable states handled — no fake content anywhere.
5. Responsive at 320 dp, no `RenderFlex` overflow, works at 130 % text scale,
   touch targets ≥ 48 dp.
6. Migrations (if any) mirrored in `supabase/migrations/` and justified separately.
7. Docs updated: `README.md` for features, `docs/` for reasoning.
8. The PR body states what was verified and what was **not**. Reviews here are
   technical, and "it should work" is not verification.

---

## 10. Notes for whoever is automating this repo

- `image-search/` holds reference screenshots used for design direction. It is **not**
  app assets and is not bundled.
- `design_preview/index.html` is a static mock — useful for visual reference when no
  Flutter SDK is available, but it is not the app and can drift from it.
- `docs/product-model-decisions.docx` / `.pdf` are generated from the `.md` with
  `tools/export_doc.py`. Edit the Markdown, then re-export; never hand-edit the
  binary copies.
- The git history was rewritten once (a parentless `data` commit on `main`). If a PR
  cannot merge because the histories are unrelated, that is why — re-base onto the
  current `main` rather than force-pushing over someone's work.
