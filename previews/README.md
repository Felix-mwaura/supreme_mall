# Supreme Mall — target visuals

Design reference renders for the "liquid glass" pass. These are targets, not
screenshots of the app; the implementation is written to the numbers below.

| File | Screen |
| --- | --- |
| `01-home.png` | Home — emerald canopy, light ribbons, gold promo capsule, department tiles, merchant cards |
| `02-categories.png` | Category feed — chips, 2×2 product grid, gold Add |
| `03-orders.png` | Order history — gold-rimmed glass cards, progress ladder |
| `04-profile.png` | Profile — avatar ring, glass rows, sign out |
| `05-browse.png` | Merchant browse — grouped rows with thumbnails |
| `06-welcome.png` | Welcome — script tagline, trust tiles, gold CTA |
| `07-quiet-reflections-sheet.png` | Side by side proof of the reflection + shadow levels |

## Reflection and elevation spec

Quiet by design: light should be noticed, never compete with content.

| Layer | Value |
| --- | --- |
| Broad light band across a card | 22% white |
| Specular streak | 30% white, confined to empty area |
| Lit top edge | 35% white, 1.5 dp |
| Shadow side (opposite the light) | 6% |
| Canopy light ribbons | 25% white |
| Card elevation | contact `y+2 / blur 6 / 8%` + ambient `y+8 / blur 24 / 10%` |
| Nav elevation | contact `y+3 / blur 10 / 10%` + ambient `y+12 / blur 30 / 14%` |

Rules:

- Reflections are painted **behind** content, never over it.
- Shadows are emerald `#173F35` tinted, never black.
- The 3D edge comes from the rim plus a bottom inner shade, not from the shadow.
- One level of nesting only: cards float above the page, nothing inside a card casts a shadow.
- Text contrast where the streak passes underneath must stay at or above 4.5:1.

## Deliberate omissions

- No star ratings or review counts — no rating data exists.
- No "premium" badges — no such tier in the schema.
- No "24/7 support" claim.
