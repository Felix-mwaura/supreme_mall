import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'dark_surface.dart';

/// The one search field in the app: Home, Categories and Storefront share it.
///
/// It owns no state. When a [controller] is supplied and nothing else is
/// [trailing], a clear button appears as soon as there is text — a search field
/// with no way back to the full list is a dead end on a phone.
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

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: darkSurface(radius: 16),
      child: Row(
        children: <Widget>[
          const Icon(Icons.search_rounded, size: 19, color: AppColors.inkMutedOnDark),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              autofocus: autofocus,
              cursorColor: AppColors.goldInk,
              style: AppText.bodyTight.copyWith(
                color: AppColors.inkOnDark,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: AppText.bodyTight.copyWith(color: AppColors.inkMutedOnDark),
              ),
            ),
          ),
          _Trailing(
            controller: controller,
            trailing: trailing,
            onFilterTap: onFilterTap,
            onChanged: onChanged,
          ),
        ],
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
  });

  final TextEditingController? controller;
  final Widget? trailing;
  final VoidCallback? onFilterTap;
  final ValueChanged<String>? onChanged;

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
              child: const Icon(Icons.tune_rounded, size: 17, color: AppColors.inkMutedOnDark),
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
            child: const Padding(
              padding: EdgeInsets.only(left: 8),
              child: Icon(Icons.close_rounded, size: 17, color: AppColors.inkMutedOnDark),
            ),
          ),
        );
      },
    );
  }
}
