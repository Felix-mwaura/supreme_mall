# Theme direction — Navy & Gold (superseded 2026-11)

> **Superseded.** The owner replaced this direction with the emerald system in
> `docs/design/theme-emerald-gold/theme-spec.md`. This file is kept as history:
> it explains the glass recipe the app was built on.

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

## 3. Surfaces and depth — 3D smoked-glass cards

Owner direction: cards are *3D and slightly transparent*, and the gold outline is
present but barely there.

The card is built from four layers, in this order:

1. **Fill** — translucent smoked navy, not white glass: a vertical gradient from
   `surface #0F2E52` at ~92 % to `#0B2540`, with a 6–8 % white overlay at the top
   so light appears to land on it. It must stay dark; grey plastic is a failure.
2. **Gold hairline** — `Border.all(color: Color(0x33D4A017))`, i.e. **gold at 20 %**.
   This is the "slightly there" outline. Bright gold borders are banned.
3. **Top edge highlight** — a 1 dp `Color(0x1FFFFFFF)` line inside the top edge
   (white 12 %), clipped to the card radius. This is what sells the 3D lift.
4. **Lift shadow** — `BoxShadow(color: Color(0x8C041023), blurRadius: 24,
   offset: Offset(0, 10), spreadRadius: -6)`: navy-black, not grey, and only under
   cards that should float. Flat list rows get no shadow.

Image wells inside cards: `canvas #071E3D` fill, 14 dp radius, the same 1 dp top
highlight, photo or gold monogram centred.

Press feedback: scale to 0.98 and raise the highlight for 140 ms (`Motion.fast`).

**Transparency must not cost performance.** Real `BackdropFilter` blur behind six
or more cards is the single most expensive thing on a mid-range GPU, so the glass
is *simulated* — translucent fill, edge highlight, soft shadow — with no blur. The
one place a real blur may stay is the floating navigation bar, where a single
element passes over scrolling content. If in doubt, drop it there too.

- One vertical gradient for the whole app: `canvas` → `canvasDeep`. Never a
  gradient per card.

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

`docs/design/theme-navy-gold/` — `01-home.png`, `02-product.png`, `03-merchant.png` (flat cards), and the current
glass-card set `04-home-glass-cards.png`, `05-grid-glass-cards.png`,
`06-merchant-glass.png`.
Earlier explorations kept for reference only: `direction-*.png`, `flow/`,
`theme-octagon/` (rejected geometry).
