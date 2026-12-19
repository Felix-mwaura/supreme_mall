import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Reusable text styles so the type scale stays consistent across screens.
///
/// Two bundled families, no platform fallbacks:
///   [sans] — Nunito, rounded geometric, used for every reading surface.
///   [handwritten] — Caveat, used *only* on the promo banner and the welcome
///   greeting, where the owner's handwriting reads as a signature.
///
/// Before this, no family was declared at all: the app inherited the handset's
/// default face, so a phone with a themed system font rendered the whole mall in
/// handwriting. Bundling is what makes the identity survive on every device.
class AppText {
  const AppText._();

  /// The family every style below is built on. Declared in pubspec.yaml.
  static const String sans = 'Nunito';

  /// The handwriting family. Used sparingly — see [handwritten] and [handwrite].
  static const String script = 'Caveat';

  // --- Display -------------------------------------------------------------

  /// Hero headline ("Everything you need, in one place.").
  static const TextStyle display = TextStyle(
    fontFamily: sans,
    fontSize: 31,
    fontWeight: FontWeight.w800,
    height: 1.14,
    letterSpacing: -0.7,
  );

  /// Pushed-screen titles and the tab headings (Orders, Profile, Browse).
  static const TextStyle screenTitle = TextStyle(
    fontFamily: sans,
    fontSize: 23,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.3,
  );

  /// Section headings ("Popular near you").
  static const TextStyle sectionHeading = TextStyle(
    fontFamily: sans,
    fontSize: 17,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.2,
    height: 1.2,
    color: AppColors.inkOnDark,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: sans,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: -0.1,
  );

  // --- Reading -------------------------------------------------------------

  static const TextStyle body = TextStyle(
    fontFamily: sans,
    fontSize: 13.5,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const TextStyle bodyTight = TextStyle(
    fontFamily: sans,
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: sans,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );

  static const TextStyle mutedInk = TextStyle(
    fontFamily: sans,
    fontSize: 12.5,
    height: 1.45,
    color: AppColors.slate,
  );

  // --- Labels and numbers --------------------------------------------------

  /// Small letterspaced capitals used above a title ("ACCOUNT", "SOON").
  static const TextStyle overline = TextStyle(
    fontFamily: sans,
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.7,
    height: 1.1,
  );

  static const TextStyle sectionLabel = TextStyle(
    fontFamily: sans,
    fontSize: 11,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.4,
  );

  static const TextStyle button = TextStyle(
    fontFamily: sans,
    fontSize: 14.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.1,
  );

  static const TextStyle brandWordmark = TextStyle(
    fontFamily: sans,
    fontSize: 15,
    fontWeight: FontWeight.w800,
    letterSpacing: 2.4,
  );

  static const TextStyle brandSub = TextStyle(
    fontFamily: sans,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
  );

  /// Prices. The one place weight beats subtlety: the number is the message.
  static const TextStyle price = TextStyle(
    fontFamily: sans,
    fontSize: 14,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.2,
    height: 1.15,
  );

  /// Product-card price. Bold charcoal on the ivory footer, per the owner spec.
  static const TextStyle cardPrice = TextStyle(
    fontFamily: sans,
    fontSize: 17,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    height: 1.1,
    color: AppColors.brandCharcoal,
  );

  // --- Handwriting ---------------------------------------------------------

  /// The promo line: "One order. Multiple shops." in the owner's script.
  static const TextStyle handwritten = TextStyle(
    fontFamily: script,
    fontSize: 23,
    fontWeight: FontWeight.w600,
    height: 1.12,
    letterSpacing: 0.1,
    color: AppColors.onGold,
  );

  /// A smaller handwritten line, for the greeting under the hero.
  static const TextStyle handwrite = TextStyle(
    fontFamily: script,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );

  // --- Legacy editorial aliases -------------------------------------------
  // Two screens still ask for a serif display face. `serif` is kept so they do
  // not crash, but it now resolves inside the brand family rather than to the
  // platform's Noto Serif, which fought everything around it.

  static const TextStyle serifDisplay = TextStyle(
    fontFamily: sans,
    fontSize: 27,
    fontWeight: FontWeight.w800,
    height: 1.16,
    letterSpacing: -0.4,
  );

  static const TextStyle serifTitle = TextStyle(
    fontFamily: sans,
    fontSize: 21,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.2,
  );
}
