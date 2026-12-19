import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/design.dart';

/// SUPREME LIQUID GLASS.
///
/// One reusable recipe for every reflective rectangle in the app, so the effect
/// cannot drift card by card. What makes it read as glass, in this order:
///
///   1. a translucent fill (cream, emerald or gold) over whatever is behind it;
///   2. a bright rim along the top edge, fading out towards the sides — the
///      single strongest "this is a lit surface" cue;
///   3. a wide diagonal light streak crossing the card, the way a window
///      reflection crosses a shopfront's glass;
///   4. a soft horizontal band at the top of the surface (inner light) and a
///      faint emerald shade at the bottom (contact shadow inside the card);
///   5. an optional gold rim when the card is selected or carries an action.
///
/// Cost: five canvas draws and no blur. [BackdropFilter] is deliberately *not*
/// used here — on an affordable Android GPU a live blur per card is the single
/// most expensive thing you can put in a scrolling grid. The translucent fill
/// plus these reflections is what reads as glass; the blur is what costs the
/// frame budget. Only the floating navigation bar, which is one widget on
/// screen at a time, is allowed a real blur.
enum GlassTone {
  /// White-on-cream: product footers, account rows, order cards.
  cream,

  /// Emerald: header blocks, hero panels, the navigation bar.
  emerald,

  /// Gold: promo banner, primary call to action.
  gold,
}

/// The fill for a tone. Kept here so a widget never invents an alpha.
Color glassFillFor(GlassTone tone) {
  return switch (tone) {
    GlassTone.cream => AppColors.glassCream,
    GlassTone.emerald => AppColors.glassEmerald,
    GlassTone.gold => AppColors.glassGold,
  };
}

/// A rectangular translucent surface with glass reflections inside it.
///
/// Rectangular on purpose: the owner's spec forbids turning cards into pills or
/// circles. Corners stay at [Corners.card] unless a caller asks otherwise.
class SupremeGlassCard extends StatelessWidget {
  const SupremeGlassCard({
    super.key,
    required this.child,
    this.radius = Corners.card,
    this.tone = GlassTone.cream,
    this.selected = false,
    this.reflection = true,
    this.padding = EdgeInsets.zero,
    this.margin,
    this.clip = true,
    this.shadow,
    this.borderColor,
  });

  final Widget child;
  final double radius;
  final GlassTone tone;

  /// Adds the gold rim and a warm secondary streak.
  final bool selected;

  /// Reflection is on by default; skeleton placeholders turn it off because a
  /// shimmer of light over a grey block reads as a broken render.
  final bool reflection;

  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  /// Photos must be clipped by the card's corners; a few callers (the nav bar)
  /// already clip and pass false to avoid a second layer.
  final bool clip;

  final List<BoxShadow>? shadow;

  /// Overrides the hairline for cards that sit on a photo or on emerald.
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final Widget body = Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: glassFillFor(tone),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: borderColor ??
                    (tone == GlassTone.cream
                        ? AppColors.creamHairline
                        : AppColors.glassEdgeSide),
              ),
            ),
          ),
        ),
        if (reflection)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: GlassReflectionPainter(
                  radius: radius,
                  tone: tone,
                  selected: selected,
                ),
              ),
            ),
          ),
        Padding(padding: padding, child: child),
      ],
    );

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow ?? (tone == GlassTone.emerald ? Shadows.glass : Shadows.soft),
      ),
      child: clip
          ? ClipRRect(borderRadius: BorderRadius.circular(radius), child: body)
          : body,
    );
  }
}

/// The reflections on their own, for surfaces that already have their own fill
/// and clip — the search field, the navigation bar, the promo banner's icon
/// tile. Stack it over the surface with [Positioned.fill] and it will not eat
/// taps.
class GlassReflection extends StatelessWidget {
  const GlassReflection({
    super.key,
    this.radius = Corners.card,
    this.tone = GlassTone.cream,
    this.selected = false,
  });

  final double radius;
  final GlassTone tone;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: GlassReflectionPainter(
          radius: radius,
          tone: tone,
          selected: selected,
        ),
      ),
    );
  }
}

/// Draws the rim, streak, inner light and base shade. Cheap: no saveLayer, no
/// blur, no shadow filter — only gradients and two rounded-rect strokes.
class GlassReflectionPainter extends CustomPainter {
  const GlassReflectionPainter({
    required this.radius,
    required this.tone,
    required this.selected,
  });

  final double radius;
  final GlassTone tone;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) {
      return;
    }

    final RRect rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );

    canvas.save();
    canvas.clipRRect(rrect);

    // 1. The diagonal window reflection: one wide band, upper-left to
    //    lower-right, brightest in the middle so it has no hard edges.
    final Rect rect = Offset.zero & size;
    final Paint streak = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: const <Color>[
          Colors.transparent,
          AppColors.glassStreak,
          AppColors.glassStreak,
          Colors.transparent,
        ],
        stops: const <double>[0.18, 0.42, 0.58, 0.84],
      ).createShader(rect);
    canvas.drawRect(rect, streak);

    // 2. Inner light along the top: the surface catching the room. White on the
    //    emerald and gold tones, a shade warmer than paper on cream, where a
    //    white glow on white would be invisible work.
    final double glowHeight = size.height * 0.42;
    final Paint topLight = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          tone == GlassTone.cream ? AppColors.whiteGlass : AppColors.glassEdgeSide,
          Colors.transparent,
        ],
        stops: const <double>[0, 0.55],
      ).createShader(Rect.fromLTWH(0, 0, size.width, glowHeight));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, glowHeight), topLight);

    // 3. Base shade: the card's own contact shading, inside its bottom edge.
    //    Only on the light tones — a dark base on emerald would muddy it.
    if (tone != GlassTone.emerald) {
      final double baseHeight = size.height * 0.34;
      final Paint baseShade = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const <Color>[
            Colors.transparent,
            AppColors.glassInnerShade,
          ],
        ).createShader(
          Rect.fromLTWH(0, size.height - baseHeight, size.width, baseHeight),
        );
      canvas.drawRect(
        Rect.fromLTWH(0, size.height - baseHeight, size.width, baseHeight),
        baseShade,
      );
    }

    // 4. A warm gold streak, only where gold belongs: on selected cards and on
    //    the gold banner. Two thin bands, not a wash.
    if (selected || tone == GlassTone.gold) {
      final Paint warm = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const <Color>[
            Colors.transparent,
            AppColors.glassStreakWarm,
            Colors.transparent,
          ],
          stops: const <double>[0.55, 0.72, 0.9],
        ).createShader(rect);
      canvas.drawRect(rect, warm);
    }

    canvas.restore();

    // 5. The rims. Top edge bright and full width; sides faint; the bottom is
    //    left dark so the card has a base.
    final Paint topRim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: const <Color>[
          AppColors.glassEdgeSide,
          AppColors.glassEdgeTop,
          AppColors.glassEdgeTop,
          AppColors.glassEdgeSide,
        ],
        stops: const <double>[0, 0.25, 0.7, 1],
      ).createShader(Rect.fromLTWH(0, 0, size.width, 2));

    // Clip a hairline strip off the top of the rrect so only the top rim paints.
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, 1.6));
    canvas.drawRRect(rrect.deflate(0.7), topRim);
    canvas.restore();

    if (selected) {
      canvas.drawRRect(
        rrect.deflate(0.6),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = AppColors.goldEdge,
      );
    }
  }

  @override
  bool shouldRepaint(GlassReflectionPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.tone != tone ||
        oldDelegate.selected != selected;
  }
}
