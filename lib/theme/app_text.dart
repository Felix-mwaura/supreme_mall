import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Reusable text styles so the type scale stays consistent across screens.
/// Colours are passed in where a style is reused on both light and dark
/// surfaces.
class AppText {
  const AppText._();

  static const TextStyle display = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    height: 1.16,
    letterSpacing: -0.6,
  );

  static const TextStyle screenTitle = TextStyle(
    fontSize: 23,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.3,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: -0.1,
  );

  static const TextStyle sectionLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.4,
  );

  static const TextStyle body = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const TextStyle bodyTight = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );

  static const TextStyle button = TextStyle(
    fontSize: 14.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.1,
  );

  static const TextStyle brandWordmark = TextStyle(
    fontSize: 14.5,
    fontWeight: FontWeight.w800,
    letterSpacing: 2.2,
  );

  static const TextStyle brandSub = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.4,
  );

  // --- Editorial serif (A + C direction) ---------------------------------
  // `serif` resolves to the platform serif (Noto Serif on Android), so the
  // display face costs no asset, no download and no extra dependency. It is
  // used only for greetings, section titles and hero copy; body text stays
  // sans, which keeps long labels legible on a phone.

  /// Greeting on the home screen and the hero headline on promo cards.
  static const TextStyle serifDisplay = TextStyle(
    fontFamily: 'serif',
    fontSize: 27,
    fontWeight: FontWeight.w600,
    height: 1.18,
    letterSpacing: -0.2,
  );

  /// Section titles ("Departments", "Featured shops").
  static const TextStyle serifTitle = TextStyle(
    fontFamily: 'serif',
    fontSize: 21,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: -0.1,
  );

  /// Small letterspaced capitals used above a title ("NYERI", "SOON").
  static const TextStyle overline = TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.7,
    height: 1.1,
  );

  /// Prices. The one place weight beats subtlety: the number is the message.
  static const TextStyle price = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.2,
    height: 1.15,
  );

  /// Product-card price on a dark surface. The loudest line in the card: the
  /// number is the message, so it is heavier than the name beneath it.
  static const TextStyle cardPrice = TextStyle(
    fontSize: 16.5,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    height: 1.1,
    color: AppColors.inkOnDark,
  );

  /// Section heading on the dark canvas ("Near you", "Latest listings").
  /// Title case and bold, with the gold bar drawn by the header widget.
  static const TextStyle sectionHeading = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    height: 1.2,
    color: AppColors.inkOnDark,
  );

  /// Muted ink used for explanatory copy on light surfaces.
  static const TextStyle mutedInk = TextStyle(
    fontSize: 12.5,
    height: 1.45,
    color: AppColors.slate,
  );
}
