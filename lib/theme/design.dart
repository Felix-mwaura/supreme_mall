import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Layout tokens. One spacing scale, one radius scale, two shadows.
///
/// Every screen builds from these constants so padding and corner radii cannot
/// drift apart screen by screen — that drift is what makes a Flutter app read as
/// unfinished. Colours live in [AppColors]; nothing here introduces new ones.
class Gaps {
  const Gaps._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 28;
  static const double xxxl = 40;

  /// Horizontal page inset. Wide enough to breathe on a 360 dp phone, still
  /// comfortable on a 430 dp one.
  static const double page = 20;

  /// Bottom padding that clears the floating navigation bar.
  static const double navClearance = 118;

  static const EdgeInsets pageInsets = EdgeInsets.symmetric(horizontal: page);
}

/// Corner radii. Cards are 18, hero surfaces 20, small chips 12.
class Corners {
  const Corners._();

  static const double chip = 12;
  static const double tile = 14;
  static const double card = 18;
  static const double hero = 20;
  static const double bar = 26;

  static BorderRadius get cardRadius => BorderRadius.circular(card);
  static BorderRadius get heroRadius => BorderRadius.circular(hero);

  /// The photo block of a card. Top corners follow the card; the bottom edge
  /// stays square because the info panel sits directly under it.
  static BorderRadius photoTop([double radius = card]) =>
      BorderRadius.vertical(top: Radius.circular(radius));
}

/// Elevation. Two levels only: resting cards and lifted surfaces.
///
/// Shadows are navy-tinted rather than black — a grey shadow on an ivory page
/// reads as dirt, a navy one reads as depth.
class Shadows {
  const Shadows._();

  static const List<BoxShadow> resting = <BoxShadow>[
    BoxShadow(
      color: Color(0x0D0B2D5B),
      blurRadius: 18,
      spreadRadius: -8,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> lifted = <BoxShadow>[
    BoxShadow(
      color: Color(0x140B2D5B),
      blurRadius: 28,
      spreadRadius: -10,
      offset: Offset(0, 12),
    ),
  ];

  /// Elevation for cards on the warm page.
  ///
  /// Two shadows, not one: a tight contact shadow so the card feels *placed*,
  /// and a wide ambient one so it feels *above* the page. A single heavy shadow
  /// is what turns a card grey and muddy; two light ones read as depth without
  /// being noticed. Emerald-tinted, never black — black on warm paper reads as
  /// dirt, and it is the black shadow that produces the grey halos.
  static const List<BoxShadow> soft = <BoxShadow>[
    BoxShadow(color: Color(0x14173F35), blurRadius: 6, offset: Offset(0, 2)),
    BoxShadow(color: Color(0x1A173F35), blurRadius: 24, offset: Offset(0, 8)),
  ];

  /// The same pair, for a card that should read a little more lifted.
  static const List<BoxShadow> raised = <BoxShadow>[
    BoxShadow(color: Color(0x17173F35), blurRadius: 8, offset: Offset(0, 3)),
    BoxShadow(color: Color(0x1F173F35), blurRadius: 28, offset: Offset(0, 10)),
  ];

  static const List<BoxShadow> floating = <BoxShadow>[
    BoxShadow(
      color: Color(0x1F0B2D5B),
      blurRadius: 32,
      spreadRadius: -6,
      offset: Offset(0, 14),
    ),
  ];

  /// Deeper emerald shadow, for surfaces that sit *on* colour: the navigation
  /// bar, the promo banner, an emerald panel over the hero. Two shadows read as
  /// one soft contact shadow rather than as a dark outline.
  static const List<BoxShadow> glass = <BoxShadow>[
    BoxShadow(color: Color(0x1A173F35), blurRadius: 10, offset: Offset(0, 3)),
    BoxShadow(color: Color(0x24173F35), blurRadius: 30, offset: Offset(0, 12)),
  ];
}

/// The standard card: white, hairline border, one soft shadow.
BoxDecoration lightCard({double radius = Corners.card, List<BoxShadow>? shadow}) {
  return BoxDecoration(
    color: AppColors.white,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AppColors.line),
    boxShadow: shadow ?? Shadows.resting,
  );
}

/// Motion. Short, easing-out, no springs — springs feel toy-like at this
/// density, and anything over 320 ms feels broken on a mid-range phone.
class Motion {
  const Motion._();

  static const Duration fast = Duration(milliseconds: 140);
  static const Duration base = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 320);

  static const Curve curve = Curves.easeOutCubic;
}

/// Glass surfaces — the Premium Dark Glass recipe.
///
/// A translucent navy card (70–85 % opacity so product photography and the
/// background gradient still read through), a white hairline at ~14 %, and a
/// top-edge highlight that makes the card feel lifted. No shadow: on a dark
/// canvas a shadow is invisible work, and the highlight does the lifting.
BoxDecoration glassSurface({
  double radius = Corners.card,
  bool selected = false,
  bool raised = false,
}) {
  // Legacy name, emerald result: the card is white on cream, with a charcoal
  // hairline and one soft emerald shadow. `selected` keeps the gold edge.
  return creamSurface(radius: radius, raised: raised, emerald: selected);
}

/// The page background: one restrained vertical gradient for the whole app.
/// Never a gradient per card, and never a colour wash bright enough to fight the
/// product photography.
const LinearGradient midnightBackground = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: <Color>[AppColors.pageWarm, AppColors.pageWarmDeep],
);

/// The emerald system the owner's design prompt defines.
///
/// Emerald is the anchor: the header, the hero and the navigation. Gold is the
/// action. Off-white is where reading happens. These live beside the navy
/// materials so screens migrate one at a time instead of half-changing.
const LinearGradient emeraldPage = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: <Color>[AppColors.pageWarm, AppColors.pageWarmDeep],
);

/// The hero and header block: emerald deepening towards the bottom, with room
/// for the gold headline to sit on top of it.
const LinearGradient emeraldHero = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: <Color>[
    AppColors.brandEmeraldLift,
    AppColors.brandEmerald,
    AppColors.brandEmeraldDeep,
  ],
  stops: <double>[0, 0.55, 1],
);

/// A gold banner or call to action: bright at the top-left, deeper at the
/// bottom-right, so a flat fill still reads as a physical surface.
const LinearGradient goldFill = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: <Color>[AppColors.brandGold, Color(0xFFE9A516)],
);

/// A content card on the cream page: white glass, a hairline, and one soft
/// emerald shadow. No blur — the cream page has nothing to blur.
BoxDecoration creamSurface({
  double radius = Corners.card,
  bool raised = false,
  bool emerald = false,
}) {
  // A gradient, not a flat fill: white at the top-left fading to the page cream
  // at the bottom-right. It costs one shader — the same as the flat colour — and
  // is what stops a screen full of cards from looking like paper cut-outs. The
  // screens that need full glass reflections use SupremeGlassCard; this is the
  // floor every other surface inherits.
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: raised
          ? const <Color>[AppColors.cardWarmRaised, AppColors.cardWarm]
          : const <Color>[AppColors.cardWarm, AppColors.pageWarm],
    ),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: emerald ? AppColors.goldEdge : AppColors.creamHairline,
    ),
    boxShadow: Shadows.soft,
  );
}

/// Blur budget, in one place. Only prominent surfaces (nav bar, hero panels)
/// are allowed a real [BackdropFilter]; everything else uses the translucent
/// fill above, which costs nothing.
class Glass {
  const Glass._();

  static const double blurSigma = 14;
  static const double cardRadius = 20;
  static const double largeRadius = 24;
}
