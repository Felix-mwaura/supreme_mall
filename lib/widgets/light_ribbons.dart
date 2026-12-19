import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Light ribbons: the canopy of every emerald header.
///
/// Three narrow bands of light sweeping across the emerald at a shared angle —
/// a low sun crossing a shopfront's glass. Painted once, static, gradients only,
/// so the canopy costs nothing while the page scrolls.
///
/// Deliberately *not* a radial glow. A circular bloom reads as a bubble behind
/// the surface, which is the one thing to avoid: the surface itself should look
/// like glass catching light, not like something seen through glass.
///
/// The same angle is used on every screen, so the whole app reads as one
/// material lit by one source.
class LightRibbons extends StatelessWidget {
  const LightRibbons({super.key, this.radius = 0});

  /// Set this when the ribbons sit inside a rounded surface; leave it at 0 to
  /// paint the full bleed canopy of a header.
  final double radius;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(painter: _RibbonPainter(radius: radius)),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  const _RibbonPainter({required this.radius});

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) {
      return;
    }

    final Rect rect = Offset.zero & size;

    canvas.save();
    if (radius > 0) {
      canvas.clipRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      );
    }

    // Three bands, each a narrow gradient rather than a stroke: a stroke would
    // give the ribbon a hard edge, and light does not have one.
    _band(canvas, rect, centre: 0.16, halfWidth: 0.085, color: AppColors.ribbonGold);
    _band(canvas, rect, centre: 0.34, halfWidth: 0.038, color: AppColors.ribbonLight);
    _band(canvas, rect, centre: 0.52, halfWidth: 0.062, color: AppColors.ribbonLight);
    _band(canvas, rect, centre: 0.72, halfWidth: 0.030, color: AppColors.ribbonCream);

    canvas.restore();
  }

  /// One ribbon: a soft band centred at [centre] of the diagonal, fading out
  /// towards [halfWidth] on both sides.
  void _band(
    Canvas canvas,
    Rect rect, {
    required double centre,
    required double halfWidth,
    required Color color,
  }) {
    final double start = (centre - halfWidth).clamp(0.0, 1.0);
    final double end = (centre + halfWidth).clamp(0.0, 1.0);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: const Alignment(-1, -1),
          end: const Alignment(1, 1),
          colors: <Color>[Colors.transparent, color, Colors.transparent],
          stops: <double>[start, centre, end],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RibbonPainter oldDelegate) => oldDelegate.radius != radius;
}
