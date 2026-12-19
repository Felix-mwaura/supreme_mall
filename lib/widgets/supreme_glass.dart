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

/// Draws the light band, the specular streak, the shadow side and the rims.
///
/// Levels are tuned for "present, not loud" (device review, 2026-12): the broad
/// band sits at 22 % white, the streak at 30 % and only in the empty upper-right
/// of a card, the lit top rim at 35 %, the shadow side at 6 %. The reflection is
/// always painted *behind* the child, so text and photography stay at full
/// strength — the light passes under the price, never over it.
///
/// Cost: four gradients and one stroke. No saveLayer, no blur, no image filter.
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

    final Rect rect = Offset.zero & size;
    final RRect rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(radius),
    );

    canvas.save();
    canvas.clipRRect(rrect);

    // 1. The broad band: light falling across the pane. Wide and soft on purpose
    //    — a band you can trace the edge of reads as a stripe, not as light.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Colors.transparent,
            AppColors.glassStreak,
            Colors.transparent,
          ],
          stops: <double>[0.08, 0.5, 0.94],
        ).createShader(rect),
    );

    // 2. The specular streak: narrower and brighter, but clipped to the empty
    //    upper-right of the card so it cannot cross a name, a price or a label.
    final Rect upperRight = Rect.fromLTRB(
      size.width * 0.34,
      0,
      size.width,
      size.height * 0.78,
    );
    canvas.save();
    canvas.clipRect(upperRight);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Colors.transparent,
            AppColors.glassSpecular,
            Colors.transparent,
          ],
          stops: <double>[0.44, 0.58, 0.72],
        ).createShader(rect),
    );
    canvas.restore();

    // 3. Shadow side: the opposite of the light, inside the bottom edge. This is
    //    what gives the pane thickness without a gradient wash over the content.
    if (tone != GlassTone.emerald) {
      final double baseHeight = size.height * 0.34;
      canvas.drawRect(
        Rect.fromLTWH(0, size.height - baseHeight, size.width, baseHeight),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Colors.transparent,
              AppColors.glassBaseShade,
            ],
          ).createShader(
            Rect.fromLTWH(0, 0, size.width, baseHeight),
          ),
      );
    }

    // 4. A warm streak, only where gold belongs: the banner and selected cards.
    if (selected || tone == GlassTone.gold || tone == GlassTone.emerald) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Colors.transparent,
              AppColors.glassStreakWarm,
              Colors.transparent,
            ],
            stops: <double>[0.52, 0.70, 0.88],
          ).createShader(rect),
      );
    }

    canvas.restore();

    // 5. The rims. A lit top edge is the strongest "this is a surface" cue there
    //    is, so it stays visible but quiet; the sides are almost nothing and the
    //    bottom is left dark, which is what lets the card sit on its shadow.
    final Paint topRim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: <Color>[
          Colors.transparent,
          AppColors.glassEdgeTop,
          AppColors.glassEdgeTop,
          Colors.transparent,
        ],
        stops: <double>[0, 0.25, 0.7, 1],
      ).createShader(Rect.fromLTWH(0, 0, size.width, 2));

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, 1.8));
    canvas.drawRRect(rrect.deflate(0.8), topRim);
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
