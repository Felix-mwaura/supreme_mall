# Emerald & Gold — theme spec

Source: the owner's design prompt (`supreme_mall_design_prompt.txt`) and the
selected home mockup `docs/design/theme-emerald-gold/01-home-marketplace.png`.

This replaces the navy "Premium Dark Glass" direction. It is a **brand palette
change**, not a skin: emerald becomes the anchor, gold the action, off-white
where reading happens.

## Palette (exact values from the prompt)

| Token | Value | Role |
| --- | --- | --- |
| `brandEmerald` | `#173F35` | header, hero, navigation, strong anchors |
| `brandEmeraldDeep` | `#0F2C25` | gradient end, pressed states |
| `brandEmeraldLift` | `#1F5145` | gradient start, highlights on emerald |
| `brandGold` | `#F9B928` | CTAs, selected states, badges, promotional banner — **fills only** |
| `brandGoldDeep` | `#8A6508` | gold used as **text or icon on cream** (contrast) |
| `brandCream` | `#F7F6F0` | page background |
| `brandCreamSunk` | `#EFEEE6` | page gradient end, wells |
| `brandCharcoal` | `#252A29` | primary text |
| `brandInkMuted` | `#6C7370` | secondary text |
| `brandOrange` | `#F47732` | notification dot, one-off attention only |

Materials: `creamCard` (#FFFFFF at 97 %), `creamHairline` (charcoal 10 %),
`emeraldTint` (15 %), `emeraldHairline` (white 20 % on emerald).

Never put `brandGold` text on cream — use `brandGoldDeep`. Never put `brandGold`
text on emerald either; on emerald the label goes charcoal on a gold fill, or
cream.

## Shape and motion

- Rectangular cards, radii 18–22 (`Corners.card`, `Corners.hero`). No capsules,
  no circles for content — only icon buttons and the add-to-cart `+` are round.
- One spacing scale (`Gaps`), one shadow (`Shadows.soft`, emerald-tinted).
- Glass is a material, not a decoration: translucent fill + hairline + soft
  shadow. No `BackdropFilter` except the floating nav.
- Animate on interaction only (tap scale, tab change, page transitions).

## Home screen structure (from the mockup)

1. Emerald header: brand mark + wordmark, location pill, bell with orange dot.
2. Glass search field in the emerald block, filter icon on the right.
3. Hero headline, two lines, second line gold, thin gold underline.
4. Gold promo banner, glossy, charcoal copy, bag artwork on the right.
5. Category row: real departments, one rectangular tile each, `Soon` on the
   departments that are not live.
6. "Popular near you" + "See all", then merchant cards.
7. Cart strip: real item count and subtotal, gold "View cart".
8. Floating emerald nav, gold active item.

## Honest substitutions (the mockup shows data we do not have)

| Mockup element | What ships | Why |
| --- | --- | --- |
| Shopfront photographs on merchant cards | Department-tinted glyph tile, or the merchant's first listing photo when one exists | There is no merchant `logo`/`photo` column |
| `4.7 (1.2k reviews)` rating row | **Nothing** | No ratings or reviews table |
| `20–30 min` delivery estimate | **Nothing** | No delivery zones or ETAs yet |
| `Top Rated` / `Popular` badges | `Verified` only, for `businesses.status = 'approved'` | Ratings and sales aggregates do not exist |
| Six categories (Groceries, Fashion, Pharmacy…) | The seven real departments: Shopping, Food, Fresh, Rides, Boda, Errands, Home | Departments come from `supremeDepartments`; the last four are marked `Soon` |
| Four-tab nav | Five: Home, Categories, Cart, Orders, Profile | The cart is live and has its own tab; the cart strip remains a shortcut |

## Migration status — complete

1. Tokens and materials — done.
2. Home + floating nav — done (hero, category shortcuts, merchant cards, cart
   strip, emerald nav with gold for the active tab).
3. Every other screen — done by flipping the legacy tokens in `AppColors` to
   these values and the two shared materials (`glassSurface` now paints the
   cream card, `midnightBackground` the cream page). Storefront, product detail,
   cart, orders, checkout, welcome, sign-in, sign-up, profile and the business
   status screen therefore all render on cream with emerald and gold.

The legacy names (`navy`, `midnight`, `deepNavy`, `inkOnDark`, `mutedText`,
`canvas`, `glassSurface`) are kept as aliases so no screen was left half-styled;
new work should use the `brand*` tokens, and the aliases can be renamed away
file by file.

### Follow-ups worth doing

- Rename the aliases (`DarkSectionLabel`, `DarkChip`, `DarkEmptyState`,
  `darkSurface`, `SectionHeaderDark`, `glassSurface`) once nothing else changes.
- Real merchant photos and rating data would light up the card slots that are
  currently department tint / absent.

## Supreme Liquid Glass — 2026-12 enhancement pass

The owner's second brief asked for the emerald system to stop reading flat: deep
emerald, golden yellow, premium liquid glass, reflective surfaces, layered depth
and subtle lighting, with the *rectangular* card language preserved.

### The recipe

`lib/widgets/supreme_glass.dart` is the only place glass is defined. A card is:

1. a translucent fill — cream (white @ 95 %), emerald (@ 90 %) or gold (@ 97 %);
2. a bright rim along the top edge, fading towards the sides (white @ 70 %);
3. one wide diagonal light streak across the surface (white @ 6 %);
4. an inner light at the top and a soft emerald shade along the bottom;
5. an optional gold rim (@ 30 %) when the card is selected or carries an action.

Cost: five canvas draws. **No `BackdropFilter` on cards** — a live blur per card
is the most expensive thing you can put in a scrolling grid on an affordable
Android GPU. The floating navigation bar remains the only blurred surface in the
app, because it is one widget at a time and content genuinely scrolls under it.

`SupremeGlassCard(radius, tone, selected, reflection, padding, borderColor)` is
the widget; `GlassReflection` exposes the reflections alone for surfaces that own
their fill (search field, nav bar, banner tile, merchant photo slot).

### Corners, shadows, motion

- Radius stays `Corners.card` (18); cards remain rectangles. No pill-shaped or
  circular card was introduced.
- Two shadows only: `Shadows.soft` (cream) and `Shadows.glass` (emerald/gold).
- No new animation except the existing 140–220 ms interaction tweens and the
  navigation bar sliding out of the keyboard's way.

### Type

Two bundled families, both SIL OFL 1.1 (`assets/fonts/OFL-*.txt`):

| Family | Where | Why |
| --- | --- | --- |
| **Nunito** 400/600/700/800 | Every reading surface: headings, names, prices, labels, navigation | Rounded geometric sans, legible at 1.3× text; bundled because the previous build declared *no* family and inherited the handset's themed font (the handwriting in the device review came from the phone, not the app) |
| **Caveat** 600 | The promo line and the `Karibu` greeting only | The owner's handwritten personality, kept where it reads as a signature instead of as body copy |

### What the device review changed

- Department accent was used as *ink* (gold subtitle on cream for Food, blue for
  Shopping, pale-blue `RECEIVED` chip). Accents are fills; captions and chips use
  `brandInkMuted`, emerald or gold ink.
- Sign out and the product-detail price were gold on cream: both are `goldInk`.
- Profile printed a hard-coded `v0.4` on a 1.0.0 APK; it reads `AppInfo.version`.
- The bottom bar rode up with the keyboard; it now slides out and ignores taps.
- **Every `withValues` call is gone from `lib/`** — the standing rule is now
  literally true, including the skeleton and role cards.

### Honest substitutions that remain

No merchant photos (no column), no ratings (no table), no ETAs (no zones), no
promo offers (no promotions table). The merchant photo slot is an emerald glass
panel with the shop's initial and its department glyph, and it is the slot a real
image fills the day the schema gains one. `Verified` still comes only from
`status = 'approved'`.
