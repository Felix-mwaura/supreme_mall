import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/design.dart';

/// Section title on the dark canvas: a slim gold bar, an optional glyph, a bold
/// title in sentence case, and a gold action on the right.
///
/// The action is only drawn when it does something — the label comes from the
/// caller, so a section that cannot go anywhere keeps its space empty instead of
/// offering a dead "See all".
class SectionHeaderDark extends StatelessWidget {
  const SectionHeaderDark({
    super.key,
    required this.title,
    this.icon,
    this.iconColor = AppColors.gold,
    this.trailing,
    this.actionLabel,
    this.onAction,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final IconData? icon;

  /// Departments keep their own accent on the glyph; gold is the default so a
  /// plain section still matches the reference.
  final Color iconColor;

  /// A small counter or state chip on the right, before the action.
  final Widget? trailing;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final bool hasAction = actionLabel != null && onAction != null;

    return Padding(
      padding: padding,
      child: Row(
        children: <Widget>[
          Container(
            width: 3,
            height: 17,
            decoration: BoxDecoration(
              color: AppColors.gold,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          if (icon != null) ...<Widget>[
            Icon(icon, size: 15, color: iconColor),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.sectionHeading,
            ),
          ),
          if (trailing != null) trailing!,
          if (hasAction)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: Gaps.xs),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: AppColors.goldInk,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    actionLabel!,
                    style: AppText.caption.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.goldInk,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.goldInk),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
