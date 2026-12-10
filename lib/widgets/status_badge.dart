import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// A small status chip drawn over photography: a real discount, a real stock
/// state.
///
/// It only ever shows facts the database holds — no promotional copy, no
/// invented urgency. Callers decide the copy and the tone; this widget owns
/// nothing but the shape, so every badge in the app reads the same.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.background = AppColors.gold,
    this.color = AppColors.navy,
    this.fontSize = 8.5,
  });

  final String label;
  final Color background;
  final Color color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.caption.copyWith(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
          height: 1.2,
          color: color,
        ),
      ),
    );
  }
}
