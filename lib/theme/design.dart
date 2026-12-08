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

  static const List<BoxShadow> floating = <BoxShadow>[
    BoxShadow(
      color: Color(0x1F0B2D5B),
      blurRadius: 32,
      spreadRadius: -6,
      offset: Offset(0, 14),
    ),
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
