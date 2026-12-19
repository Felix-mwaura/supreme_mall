import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/design.dart';
import 'supreme_glass.dart';

/// Tab order must match the shell's [IndexedStack] children.
///
/// `cart` sits in the centre because it is reached from every other tab, and it
/// carries a live badge counting real `cart_items` rows. `categories` is
/// surfaced to customers as "Categories": it is the merchant directory, and the
/// label says exactly that.
enum NavTab { home, categories, cart, orders, profile }

/// Floating ivory-glass bottom navigation.
///
/// The bar sits above the content (it is added with a [Stack], not as
/// `Scaffold.bottomNavigationBar`) so pages genuinely scroll *behind* it — that
/// is what makes the blur read as glass rather than as a painted panel.
///
/// Performance: [BackdropFilter] is the most expensive thing on screen for
/// low-end Android GPUs. [enableBlur: false] keeps the same look with a flat
/// translucent fill instead of a live blur — the shell can turn it off on weak
/// devices, and the colour is chosen so that both paths look intentional.
class GlassBottomNav extends StatelessWidget {
  const GlassBottomNav({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
    this.badges = const <NavTab, int>{},
    this.enableBlur = true,
  });

  final NavTab currentTab;
  final ValueChanged<NavTab> onTabSelected;

  /// Per-tab counters (e.g. items in the cart). Empty means no badges.
  final Map<NavTab, int> badges;
  final bool enableBlur;

  static const List<_TabSpec> _tabs = <_TabSpec>[
    _TabSpec(NavTab.home, 'Home', Icons.home_outlined, Icons.home_rounded),
    _TabSpec(NavTab.categories, 'Categories', Icons.grid_view_outlined, Icons.grid_view_rounded),
    _TabSpec(NavTab.cart, 'Cart', Icons.shopping_basket_outlined, Icons.shopping_basket_rounded),
    _TabSpec(NavTab.orders, 'Orders', Icons.receipt_long_outlined, Icons.receipt_long_rounded),
    _TabSpec(NavTab.profile, 'Profile', Icons.person_outline_rounded, Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final Widget bar = Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      // Emerald, the brand anchor from the design prompt.
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.brandEmeraldLift, AppColors.brandEmerald],
        ),
        borderRadius: BorderRadius.circular(Corners.bar),
        border: Border.all(color: AppColors.glassEdgeSide),
      ),
      child: Row(
        children: _tabs.map((_TabSpec spec) {
          final bool active = spec.tab == currentTab;
          final int badge = badges[spec.tab] ?? 0;

          return Expanded(
            child: Semantics(
              selected: active,
              button: true,
              label: spec.label,
              child: InkWell(
                onTap: () => onTabSelected(spec.tab),
                borderRadius: BorderRadius.circular(Corners.card),
                child: AnimatedContainer(
                  duration: Motion.base,
                  curve: Motion.curve,
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  // The selected tab carries gold ink and a short gold rule, as
                  // the reference shows: gold marks state, it does not flood the
                  // bar.
                  decoration: const BoxDecoration(color: Colors.transparent),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          Icon(
                            active ? spec.activeIcon : spec.icon,
                            size: 21,
                            color: active ? AppColors.brandGold : AppColors.onEmeraldMuted,
                          ),
                          if (badge > 0)
                            Positioned(
                              right: -8,
                              top: -5,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                  color: AppColors.brandGold,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '$badge',
                                  style: AppText.caption.copyWith(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w800,
                                    height: 1.2,
                                    color: AppColors.brandEmerald,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        spec.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(
                          fontSize: 9.5,
                          height: 1.1,
                          letterSpacing: 0.1,
                          fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                          color: active ? AppColors.brandGold : AppColors.onEmeraldMuted,
                        ),
                      ),
                      if (active) ...<Widget>[
                        const SizedBox(height: 2),
                        Container(
                          width: 16,
                          height: 3,
                          decoration: BoxDecoration(
                            color: AppColors.brandGold,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );

    final EdgeInsets inset = EdgeInsets.fromLTRB(
      Gaps.page,
      0,
      Gaps.page,
      // Clears the home indicator on gesture-navigation devices.
      MediaQuery.viewPaddingOf(context).bottom > 0 ? 14 : 18,
    );

    // Liquid glass on emerald: the bar keeps its emerald fill and gains the same
    // reflections every card in the app carries, so the navigator belongs to the
    // system instead of sitting on top of it.
    final Widget glassBar = Stack(
      children: <Widget>[
        bar,
        Positioned.fill(
          child: GlassReflection(radius: Corners.bar, tone: GlassTone.emerald),
        ),
      ],
    );

    if (!enableBlur) {
      return Padding(
        padding: inset,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Corners.bar),
          child: glassBar,
        ),
      );
    }

    return Padding(
      padding: inset,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Corners.bar),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: glassBar,
        ),
      ),
    );
  }
}

class _TabSpec {
  const _TabSpec(this.tab, this.label, this.icon, this.activeIcon);

  final NavTab tab;
  final String label;
  final IconData icon;
  final IconData activeIcon;
}
