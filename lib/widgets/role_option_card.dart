import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/design.dart';

/// One of the two account paths on the registration screen.
///
/// Premium Dark Glass: a translucent navy panel, a tinted icon tile in the
/// role's own accent, and a single full-width action. The primary path takes the
/// gold button; the secondary path is outlined so the screen has one obvious
/// next step rather than two equal ones.
class RoleOptionCard extends StatelessWidget {
  const RoleOptionCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.accent,
    required this.buttonLabel,
    required this.onPressed,
    this.primary = false,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color accent;
  final String buttonLabel;
  final VoidCallback onPressed;

  /// Gold filled button when true, gold-outlined when false.
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Gaps.lg),
      decoration: glassSurface(radius: Glass.cardRadius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: accent.withValues(alpha: 0.32)),
                ),
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(width: Gaps.md),
              Expanded(
                child: Text(
                  title,
                  style: AppText.cardTitle.copyWith(fontSize: 15, color: AppColors.inkOnDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gaps.md),
          Text(
            description,
            style: AppText.body.copyWith(fontSize: 12.5, color: AppColors.mutedText),
          ),
          const SizedBox(height: Gaps.lg),
          _Action(
            label: buttonLabel,
            primary: primary,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.label, required this.primary, required this.onPressed});

  final String label;
  final bool primary;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 13),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: primary ? AppColors.gold : Colors.transparent,
            borderRadius: BorderRadius.circular(Corners.chip),
            border: primary
                ? null
                : Border.all(color: AppColors.gold.withValues(alpha: 0.55)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                label,
                style: AppText.button.copyWith(
                  fontSize: 13,
                  color: primary ? AppColors.navy : AppColors.gold,
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.arrow_forward_rounded,
                size: 15,
                color: primary ? AppColors.navy : AppColors.gold,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
