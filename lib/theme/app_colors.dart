import 'package:flutter/material.dart';

/// Supreme Mall brand palette.
///
/// Sourced from the Developer Brief, section 3 (brand direction):
/// Supreme Navy #0B2D5B and Ivory White #F8FAFC as the foundation,
/// Royal Gold #D4A017 for highlights, Emerald Green #27AE60 and
/// Sky Blue #3498DB as selective service accents, Charcoal Grey #4B5563
/// for supporting text.
class AppColors {
  const AppColors._();

  // NOTE (2026-11 emerald redesign): the legacy names below — navy, midnight,
  // deepNavy, inkOnDark, mutedText, glassBlue, canvas… — now resolve to the
  // owner's emerald palette. Screens keep working while they are migrated one at
  // a time, and the `brand*` tokens further down are the names new work uses.

  // Foundation
  static const Color navy = Color(0xFF173F35); // now brand emerald
  static const Color navyDeep = Color(0xFF0F2C25); // brand emerald deep
  static const Color navyLift = Color(0xFF1F5145); // brand emerald lift
  static const Color ivory = Color(0xFFF7F6F0); // brand cream

  // Highlights + service accents
  static const Color gold = Color(0xFFF9B928); // brand gold (fills)
  static const Color goldInk = Color(0xFF8A6508); // brandGoldDeep: gold that reads on cream
  static const Color emerald = Color(0xFF173F35); // success ink on cream
  // Was the navy-era service blue. Department identity now comes from icon
  // shape and one emerald ink, not from a fourth hue: a literal #3498DB left
  // blue icons and a pale blue order chip on cream screens (2026-12 critique).
  static const Color sky = Color(0xFF1F5145); // brand emerald lift

  // Supporting text + neutrals
  static const Color charcoal = Color(0xFF252A29); // brand charcoal
  static const Color slate = Color(0xFF5E6562); // brand muted ink (4.7:1 on warm page)
  static const Color line = Color(0x1A252A29); // charcoal @ 10 %
  static const Color white = Color(0xFFFFFFFF);

  // Translucent helpers (kept as const literals so no deprecated
  // withOpacity / withValues calls are needed anywhere in the codebase).
  static const Color navySoft = Color(0x14173F35); // emerald @ 8%
  static const Color goldSoft = Color(0x3DF9B928); // brand gold @ 24%
  static const Color emeraldSoft = Color(0x26173F35);
  static const Color skySoft = Color(0x1F3498DB);
  static const Color whiteGlass = Color(0x1FFFFFFF); // white @ 12%
  static const Color whiteFaint = Color(0x1A252A29); // charcoal @ 10 % (was white on dark)
  static const Color whiteMuted = Color(0x8AFFFFFF); // white @ 54%
  static const Color hairline = Color(0x1A252A29);

  // --- Dark "Bento" surfaces (customer dashboard) -------------------------
  // Navy is the canvas here, so department accents must come from the bright
  // end of the palette; navy itself would disappear against the background.
  static const Color canvas = Color(0xFFE9E5D8); // warm page (2026-12 pass)
  static const Color canvasDeep = Color(0xFFE4DFD0); // warm page, sunk
  static const Color surface = Color(0xFFF0EDE3); // warm card
  static const Color surfaceRaised = Color(0xFFF5F2EA); // warm card, raised
  static const Color hairlineDark = Color(0x1A252A29); // charcoal @ 10 %
  static const Color inkOnDark = Color(0xFF252A29); // brand charcoal
  static const Color inkMutedOnDark = Color(0xFF5E6562); // brand muted ink

  // --- Premium Dark Glass (owner spec, 2026-12) -----------------------------
  // Supporting UI tones only. They are the navy family continued downward, not a
  // second palette: every brand colour above stays exactly as it is, and gold
  // remains reserved for CTAs, active states and important prices.
  static const Color midnight = Color(0xFFE9E5D8); // app background: warm page
  static const Color deepNavy = Color(0xFFF0EDE3); // card surface: warm paper
  static const Color glassBlue = Color(0xFFEFEEE6); // skeleton block on cream
  static const Color mutedText = Color(0xFF5E6562); // secondary text on warm paper
  static const Color glassBorder = Color(0x1A252A29); // charcoal @ 10 %
  static const Color glassDivider = Color(0x1A252A29);
  static const Color ambientGold = Color(0x33F9B928); // gold bloom

  // --- Emerald & Gold (owner redesign, 2026-11) ----------------------------
  // The palette from the owner's design prompt, in its own names. Navy stays
  // above until the last screen is migrated, so no screen can half-change.
  //
  // Emerald anchors the brand (header, hero, navigation), gold carries the
  // action, off-white holds the content. `brandGoldDeep` exists because a
  // #F9B928 label on #F7F6F0 fails contrast: fills use `brandGold`, text uses
  // `brandGoldDeep`.
  static const Color brandEmerald = Color(0xFF173F35);
  static const Color brandEmeraldDeep = Color(0xFF0F2C25);
  static const Color brandEmeraldLift = Color(0xFF1F5145);
  static const Color brandGold = Color(0xFFF9B928);
  static const Color brandGoldDeep = Color(0xFF8A6508);
  static const Color brandCream = Color(0xFFF7F6F0);
  static const Color brandCreamSunk = Color(0xFFEFEEE6);
  static const Color brandCharcoal = Color(0xFF252A29);
  static const Color brandInkMuted = Color(0xFF5E6562);
  static const Color brandOrange = Color(0xFFF47732);

  // Materials, kept as const so no widget needs withValues for the palette.
  static const Color creamCard = Color(0xF7FFFFFF); // white glass on cream
  static const Color creamCardRaised = Color(0xFFFFFFFF);
  static const Color creamHairline = Color(0x1A252A29); // charcoal @ 10 %
  static const Color emeraldTint = Color(0x26173F35); // emerald @ 15 %
  static const Color emeraldTintSoft = Color(0x14173F35); // emerald @ 8 %
  static const Color onEmerald = Color(0xFFF7F6F0);
  static const Color onEmeraldMuted = Color(0xCCF7F6F0); // cream @ 80 %
  static const Color emeraldHairline = Color(0x33FFFFFF); // white @ 20 %
  static const Color goldSheen = Color(0x66FFFFFF); // highlight inside gold

  // Glass navigation
  static const Color glassFill = Color(0xF2173F35); // emerald @ 95 %
  static const Color glassFillDeep = Color(0xFF0F2C25);
  static const Color glassEdge = Color(0x33FFFFFF);

  // --- Supreme Liquid Glass (owner spec, 2026-12) --------------------------
  //
  // One recipe, three tones. The tones are fills; the reflections are what make
  // a rectangle read as glass: a bright top edge, a faint diagonal streak, a
  // soft inner shade at the bottom, and an optional gold rim when a card is
  // selected. Every value is a const literal so no widget computes an alpha —
  // the "no withValues" rule applies to the design system too, not just screens.
  static const Color glassCream = Color(0xF6F0EDE3); // warm paper @ 96 %
  static const Color glassCreamDeep = Color(0xE8E9E5D8); // page @ 91 %
  static const Color glassEmerald = Color(0xE6173F35); // emerald @ 90 %
  static const Color glassGold = Color(0xF7F9B928); // gold @ 97 %
  static const Color glassEdgeTop = Color(0x59FFFFFF); // white @ 35 %: lit top rim
  static const Color glassEdgeSide = Color(0x2EFFFFFF); // white @ 18 %: side rim
  static const Color glassInnerShade = Color(0x0F173F35); // emerald @ 6 %: base
  static const Color glassStreak = Color(0x38FFFFFF); // white @ 22 %: broad light band
  static const Color glassStreakWarm = Color(0x1AF9B928); // gold @ 10 %: warm streak
  static const Color goldEdge = Color(0x4DF9B928); // gold @ 30 %: selected rim
  static const Color emeraldEdge = Color(0x33173F35); // emerald @ 20 %
  static const Color photoScrim = Color(0x52252A29); // charcoal @ 32 % over photos
  static const Color scrimTop = Color(0x00252A29); // transparent end of a scrim
  static const Color brandOrangeDeep = Color(0xFFB44717); // orange that reads as ink
  static const Color goldInkDeep = Color(0xFF6B4E06); // gold ink on gold fills

  // --- Surface pass, 2026-12 -----------------------------------------------
  // The page and the cards were too bright: white cards on cream glared and
  // small grey lines disappeared into the glare. Both surfaces are now warm
  // paper, separated by tone rather than by brightness.
  static const Color pageWarm = Color(0xFFE9E5D8);
  static const Color pageWarmDeep = Color(0xFFE4DFD0);
  static const Color cardWarm = Color(0xFFF0EDE3);
  static const Color cardWarmRaised = Color(0xFFF5F2EA);

  // Reflection levels. Present, never loud: the light band is 22 %, the narrow
  // specular streak 30 %, the lit top edge 35 %, the shadow side 6 %. Anything
  // above this starts to sit on top of the price instead of under it.
  static const Color glassSpecular = Color(0x4DFFFFFF); // white @ 30 %: narrow streak
  static const Color glassBaseShade = Color(0x0F173F35); // emerald @ 6 %
  static const Color ribbonLight = Color(0x40FFFFFF); // white @ 25 %: canopy ribbon
  static const Color ribbonGold = Color(0x40F9B928); // gold @ 25 %: canopy ribbon
  static const Color ribbonCream = Color(0x2EF7F6F0); // cream @ 18 %: faint third band

  // Gold label paper: the promo banner sits on gold, so its text is charcoal
  // and its secondary line is a warm brown rather than grey.
  static const Color onGold = Color(0xFF252A29);
  static const Color onGoldMuted = Color(0xB3252A29); // charcoal @ 70 %
  // Destructive states. Error red stays its own semantic colour — this is not a
  // brand accent — but it is a token so no widget blends it inline.
  static const Color errorInk = Color(0xFF8E1B12);
  static const Color errorFill = Color(0x2E8E1B12); // error @ 18 %
  static const Color errorEdge = Color(0x808E1B12); // error @ 50 %
}
