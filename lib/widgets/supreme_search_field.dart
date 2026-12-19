import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/design.dart';
import 'supreme_glass.dart';

/// Which surface the field is sitting on. Home's field sits on the emerald
/// hero; Browse and Storefront sit on the cream page. Same widget, same
/// behaviour, two ink sets — the alternative was a second search widget that
/// would drift within a release.
enum SearchTone { onCream, onEmerald }

/// The one search field in the app: Home, Categories and Storefront share it.
///
/// Supreme Liquid Glass: an emerald-tinted translucent surface on the hero, a
/// white one on cream, both with the reflective top edge and the diagonal
/// streak that the rest of the system uses. The field owns no state. When a
/// [controller] is supplied and nothing else is [trailing], a clear button
/// appears as soon as there is text — a search field with no way back to the
/// full list is a dead end on a phone.
class SupremeSearchField extends StatelessWidget {
  const SupremeSearchField({
    super.key,
    this.hint = 'Search shops, food, produce',
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.onFilterTap,
    this.trailing,
    this.autofocus = false,
    this.tone = SearchTone.onCream,
  });

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  /// Fired from the keyboard's search key. A search field that cannot be
  /// submitted is a dead end on a phone.
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onFilterTap;

  /// Replaces the trailing control entirely. Used when the field's action is
  /// "search" rather than "clear" or "open filters".
  final Widget? trailing;
  final bool autofocus;
  final SearchTone tone;

  @override
  Widget build(BuildContext context) {
    final bool onEmerald = tone == SearchTone.onEmerald;
    final Color ink = onEmerald ? AppColors.onEmerald : AppColors.brandCharcoal;
    // The placeholder was the faintest thing on the hero; it is now the muted
    // end of the same ink, not a separate grey.
    final Color hintInk =
        onEmerald ? AppColors.onEmeraldMuted : AppColors.brandInkMuted;

    return SizedBox(
      height: 52,
      child: SupremeGlassCard(
        radius: Corners.card,
        tone: onEmerald ? GlassTone.emerald : GlassTone.cream,
        borderColor: onEmerald ? AppColors.glassEdgeSide : AppColors.goldEdge,
        shadow: onEmerald ? Shadows.glass : Shadows.resting,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: <Widget>[
            Icon(Icons.search_rounded, size: 20, color: hintInk),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                textInputAction: TextInputAction.search,
                autofocus: autofocus,
                cursorColor: onEmerald ? AppColors.onEmerald : AppColors.brandEmerald,
                style: AppText.bodyTight.copyWith(
                  color: ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  hintText: hint,
                  hintStyle: AppText.bodyTight.copyWith(
                    color: hintInk,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            _Trailing(
              controller: controller,
              trailing: trailing,
              onFilterTap: onFilterTap,
              onChanged: onChanged,
              ink: hintInk,
            ),
          ],
        ),
      ),
    );
  }
}

class _Trailing extends StatelessWidget {
  const _Trailing({
    required this.controller,
    required this.trailing,
    required this.onFilterTap,
    required this.onChanged,
    required this.ink,
  });

  final TextEditingController? controller;
  final Widget? trailing;
  final VoidCallback? onFilterTap;
  final ValueChanged<String>? onChanged;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    if (trailing != null) {
      return trailing!;
    }

    final TextEditingController? controller = this.controller;
    if (controller == null) {
      // No icon at all when there is no action: a decorative control in a
      // search field reads as a working filter and is not one.
      return onFilterTap == null
          ? const SizedBox.shrink()
          : GestureDetector(
              onTap: onFilterTap,
              behavior: HitTestBehavior.opaque,
              child: Icon(Icons.tune_rounded, size: 18, color: ink),
            );
    }

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (BuildContext context, TextEditingValue value, Widget? child) {
        if (value.text.isEmpty) {
          return const SizedBox.shrink();
        }
        return Semantics(
          button: true,
          label: 'Clear search',
          child: GestureDetector(
            onTap: () {
              controller.clear();
              // Clearing is a search for nothing: callers that filter as they
              // type must be told, or the stale results stay on screen.
              onChanged?.call('');
              onFilterTap?.call();
            },
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Icon(Icons.close_rounded, size: 18, color: ink),
            ),
          ),
        );
      },
    );
  }
}
