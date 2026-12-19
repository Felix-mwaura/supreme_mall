import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/design.dart';

/// Surface recipe for the dark dashboard: one card colour, one hairline, one
/// radius family. Tabs must not invent their own borders or the app starts to
/// look like four different products.
BoxDecoration darkSurface({double radius = 18, bool raised = false, Color? border}) {
  // Premium Dark Glass: translucent navy with a white hairline. The gradient is
  // what separates a glass card from a flat rectangle, and it costs nothing —
  // no BackdropFilter, so a grid of these stays smooth on a modest GPU.
  return glassSurface(radius: radius, raised: raised).copyWith(
    border: border == null
        ? null
        : Border.all(color: border),
  );
}

/// Uppercase section label with an optional trailing action ("See all").
class DarkSectionLabel extends StatelessWidget {
  const DarkSectionLabel({
    super.key,
    required this.label,
    this.action,
    this.onAction,
    this.actionColor = AppColors.sky,
  });

  final String label;
  final String? action;
  final VoidCallback? onAction;
  final Color actionColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: <Widget>[
          Text(
            label.toUpperCase(),
            style: AppText.sectionLabel.copyWith(fontSize: 10, color: AppColors.inkMutedOnDark),
          ),
          const Spacer(),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              behavior: HitTestBehavior.opaque,
              child: Text(
                action!,
                style: AppText.caption.copyWith(fontSize: 10.5, color: actionColor),
              ),
            ),
        ],
      ),
    );
  }
}

/// Selectable filter pill on a dark surface.
class DarkChip extends StatelessWidget {
  const DarkChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    // Selected chips are the one place a filter is allowed to shout: gold fill,
    // charcoal ink, a lit top edge. Unselected chips are cream glass, so they
    // recede behind the products they filter.
    final Color ink = selected ? AppColors.brandCharcoal : AppColors.brandInkMuted;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      // The pill stays compact; the padded box around it gives a 48 dp touch
      // target, which the pill alone would not reach.
      child: Container(
        alignment: Alignment.center,
        constraints: const BoxConstraints(minHeight: 48),
        child: AnimatedContainer(
          duration: Motion.fast,
          curve: Motion.curve,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            gradient: selected ? goldFill : null,
            color: selected ? null : AppColors.brandCreamSunk,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(
              color: selected ? AppColors.glassEdgeTop : AppColors.creamHairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 13, color: ink),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: AppText.caption.copyWith(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Neutral empty state used by search results, order history and so on.
class DarkEmptyState extends StatelessWidget {
  const DarkEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 34),
      child: Column(
        children: <Widget>[
          Container(
            width: 56,
            height: 56,
            decoration: darkSurface(radius: 100, raised: true),
            child: Icon(icon, size: 24, color: AppColors.inkMutedOnDark),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppText.cardTitle.copyWith(fontSize: 14, color: AppColors.inkOnDark),
          ),
          const SizedBox(height: 5),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(color: AppColors.inkMutedOnDark, height: 1.5),
          ),
        ],
      ),
    );
  }
}
