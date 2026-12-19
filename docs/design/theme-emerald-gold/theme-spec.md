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
