# Theme direction — Navy & Gold (locked)

Chosen by the owner after four visual rounds. This file records the decision so
implementation does not drift back to the pale ivory direction.

**Status:** design approved in principle, implementation not started.

## 1. Palette — locked, no additions

Every colour below already exists in `lib/theme/app_colors.dart`. Nothing new may
be introduced, and no colour system may compete with it.

| Token | Hex | Used for |
| --- | --- | --- |
| `canvas` | `#071E3D` | Top of the app gradient |
| `canvasDeep` | `#041123` | Bottom of the app gradient |
| `surface` | `#0F2E52` | Cards, search field, nav bar |
| `surfaceRaised` | `#143A66` | Stat tiles, pressed states |
| `gold` | `#D4A017` | Hairlines, prices, the single CTA, active nav |
| `goldInk` | `#9A7208` | Gold text on light surfaces only |
| `inkOnDark` | `#F2F6FC` | Primary text on dark |
| `inkMutedOnDark` | `#AFC3DC` | Secondary text on dark |
| `emerald` | `#27AE60` | Verified marks, positive/completed only |
| `sky` | `#3498DB` | One informational glyph per screen, maximum |
| `ivory` | `#F8FAFC` | Light surfaces (auth, sheets) and serif display on dark |
| `charcoal` / `slate` / `line` | `#4B5563` / `#8A97A8` / `#E3E9F2` | Light-surface body text, hints, borders |

Rejected and must not appear: the teal-olive gradient used in early mockups, any
new red/orange, and any second gold.

## 2. Geometry — rounded rectangles and circles only

- Cards: **20 dp** radius. Hero cards and image wells: **16–24 dp**.
- Pills, chips, tags, steppers: **12 dp**.
- Avatars, icon medallions, small buttons: **circles**.
- **No octagons, no clipped or bevelled corners, no diamonds.** The octagon theme
  was explored and explicitly rejected by the owner.
- One exception carried over: an *ornamental* hairline divider may sit between
  sections, but no diamond motif.

## 3. Surfaces and depth

- One vertical gradient for the whole app: `canvas` → `canvasDeep`. Never a
  gradient per card.
- Cards are `surface` with a **1 dp gold hairline at low opacity** (≈ 35–50 %),
  never a grey border.
- **No drop shadows on dark.** Depth comes from the hairline and the surface
  step. Shadows are reserved for elements floating over content (the nav bar,
  bottom sheets) and use navy-tinted shadows on light surfaces only.

## 4. Type

- **Serif** (`fontFamily: 'serif'`, platform Noto Serif — no asset, no dependency)
  for greetings, shop names, section titles, product names on hero surfaces.
- **Sans, letterspaced small caps** (10 dp, tracking ≈ 1.8) for overlines and
  labels: `NYERI`, `FEATURED SHOPS` actions, `TODAY`.
- Body copy is sans at 12.5–13.5 dp on `inkMutedOnDark` — **gold is never body
  copy**, because it costs legibility on long lines.
- Prices are bold, tabular, gold, in `AppText.price`.

## 5. Gold discipline

Gold is structural, not decorative filler: frame hairlines, prices, the primary
CTA, the active navigation item, verified ticks' companion dot. If a screen has
more than roughly five gold elements, one of them is unnecessary.

## 6. Components to build (reusable, one each)

`GoldFrameCard` (surface + hairline) · `CircularChip` (category/icon medallion) ·
`GoldPillButton` · `StatusPill` (emerald/gold/slate) · `SerifSectionHeader` ·
`PriceRow` · `MerchantMedallion` · `DarkNavBar` (4–5 destinations) ·
`ProductRow` (horizontal list) · `ProductTile` (grid) · `EmptyPanel` (dark variant).

Duplicates of anything already in `lib/widgets/` are a defect — extend, do not fork.

## 7. Screen inventory

Customer: home · explore/search · storefront · product detail · cart · checkout ·
order tracking · profile. Merchant: dashboard · orders · products · earnings · shop.
Auth screens follow the same theme with a single gold-framed monogram hero.

## 8. Honesty rules that the mockups must not override

- No invented ratings, delivery times, promos, sales figures or order counts.
- Department item counts are computable from `products`; everything else that the
  mockups show but the schema lacks stays out until its table exists.
- Photos: gold monogram inside the image well until merchants upload their own.
  No stock photography unless the owner asks for it explicitly.

## 9. Performance notes

No blur anywhere — this theme does not need it, which makes it *cheaper* than the
frosted navigation it replaces. No shadows on dark surfaces. Clipping is limited to
`ClipRRect` on image wells, which is GPU-cheap.

## 10. Artefacts

`docs/design/theme-navy-gold/` — `01-home.png`, `02-product.png`, `03-merchant.png`.
Earlier explorations kept for reference only: `direction-*.png`, `flow/`,
`theme-octagon/` (rejected geometry).
