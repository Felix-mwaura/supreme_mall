import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A loading placeholder with the footprint of the content it replaces.
///
/// Static, not looping: the app animates on interaction only, so a skeleton is
/// a quiet block rather than a shimmer that fights for attention.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width = double.infinity,
    this.height = 10,
    this.radius = 4,
    this.color = AppColors.glassBlue,
    this.expand = false,
  });

  final double width;
  final double height;
  final double radius;

  /// Fill colour. Dark surfaces use the glass blue; light surfaces pass the
  /// hairline grey so the block still reads as a placeholder.
  final Color color;

  /// Ignore [width]/[height] and take the space the parent gives, for image
  /// areas that must keep their aspect ratio.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final Widget box = DecoratedBox(
      decoration: BoxDecoration(
        // The colour arrives already at the right tone (brandCreamSunk on
        // cream); blending an alpha here was the last withValues call left in
        // the widget layer.
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );

    if (expand) {
      return box;
    }
    return SizedBox(width: width, height: height, child: box);
  }
}
