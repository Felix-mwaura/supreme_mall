import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/app_profile.dart';
import '../../models/cart.dart';
import '../../models/department.dart';
import '../../screens/catalogue/storefront_screen.dart';
import '../../screens/checkout/checkout_screen.dart';
import '../../services/auth_service.dart';
import '../../services/cart_service.dart';
import '../../services/supabase_bootstrap.dart';
import '../../theme/app_colors.dart';
import '../../theme/design.dart';
import '../../widgets/area_picker_sheet.dart';
import '../../widgets/glass_bottom_nav.dart';
import 'tabs/cart_tab.dart';
import 'tabs/categories_tab.dart';
import 'tabs/home_tab.dart';
import 'tabs/orders_tab.dart';
import 'tabs/profile_tab.dart';

/// The signed-in customer shell: five tabs behind a frosted bottom navigation.
///
/// Each tab is a real screen with its own scroll position, kept alive by an
/// [IndexedStack] so switching tabs never resets what the user was doing. The
/// cart tab carries a live count of `cart_items`, so the badge is the real
/// number of items waiting rather than a decorative dot.
class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key, this.profile, this.onSignOut});

  /// The signed-in customer, shown in the greeting and on the profile tab.
  final AppProfile? profile;

  /// Ends the session; supplied by [AuthGate].
  final Future<void> Function()? onSignOut;

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  NavTab _tab = NavTab.home;

  /// Query typed on Home, handed to the Categories tab, which owns the search.
  String _exploreQuery = '';

  /// Chosen delivery area; starts from the saved profile and is written back on
  /// every change so it survives a reinstall.
  String? _area;

  /// Bumped whenever an order is placed, so the Orders tab (kept alive by the
  /// [IndexedStack]) rebuilds and shows the new row instead of a stale list.
  int _ordersRevision = 0;

  @override
  void initState() {
    super.initState();
    _area = widget.profile?.deliveryArea;
    // Reads this customer's rows from `cart_items`; a no-op signed out.
    CartService.instance.load();
  }

  /// Signing out must not leave the next person's screen showing the previous
  /// customer's basket, so local cart state is dropped before the session ends.
  Future<void> _signOut() async {
    CartService.instance.reset();
    await widget.onSignOut?.call();
  }

  Future<void> _pickArea() async {
    final String? chosen = await showAreaPicker(context, current: _area);
    if (chosen == null || !mounted || chosen == _area) {
      return;
    }

    final String? previous = _area;
    setState(() => _area = chosen);

    if (!SupabaseBootstrap.isInitialized) {
      return;
    }

    try {
      await SupabaseBootstrap.auth.updateDeliveryArea(chosen);
    } on AuthFailure catch (failure) {
      if (!mounted) {
        return;
      }
      // Do not leave the UI claiming a saved area that the database rejected.
      setState(() => _area = previous);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Could not save your area: ${failure.message}'),
            backgroundColor: const Color(0xFF8E1B12),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          ),
        );
    }
  }

  void _openDepartment(SupremeDepartment department) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => StorefrontScreen(department: department),
      ),
    );
  }

  /// Home's search field is a doorway with memory: the typed text travels to
  /// Categories so the customer never has to type it twice.
  void _search(String query) {
    setState(() {
      _exploreQuery = query;
      _tab = NavTab.categories;
    });
  }

  /// Opens checkout for the current cart. Checkout pops itself when the order is
  /// placed, so the shell only has to move to the Orders tab and refresh it.
  Future<void> _openCheckout() async {
    final Cart cart = CartService.instance.cart;
    if (cart.isEmpty) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => CheckoutScreen(
          cart: cart,
          initialArea: _area,
          onPlaced: () {
            if (!mounted) {
              return;
            }
            setState(() {
              _ordersRevision += 1;
              _tab = NavTab.orders;
            });
          },
        ),
      ),
    );
  }

  void _select(NavTab tab) {
    if (tab == _tab) {
      return;
    }
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    // The floating bar must leave the screen while a keyboard is up. Before
    // this, `Positioned(bottom: 0)` inside the resized Stack rode the keyboard
    // upward and landed on top of the department row mid-screen (owner's
    // screenshot, 2026-12). Sliding it out keeps the search field unobstructed
    // and the tab bar out of the way until typing ends.
    final bool keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    // Home opens under the emerald hero, so its status icons are light. Every
    // other tab and pushed screen starts on the cream page, which needs dark
    // icons or they disappear.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _tab == NavTab.home ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.midnight,
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: midnightBackground),
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: IndexedStack(
                  index: _tab.index,
                  children: <Widget>[
                    HomeTab(
                      firstName: widget.profile?.firstName,
                      area: _area,
                      onPickArea: _pickArea,
                      onOpenDepartment: _openDepartment,
                      onOpenCategories: () => _select(NavTab.categories),
                      onOpenCart: () => _select(NavTab.cart),
                      onOpenOrders: () => _select(NavTab.orders),
                      onSearch: _search,
                    ),
                    // Keyed by the query so a search typed on Home is applied
                    // when the tab changes, without the tab owning shell state.
                    CategoriesTab(
                      key: ValueKey<String>('browse:$_exploreQuery'),
                      initialQuery: _exploreQuery,
                    ),
                    CartTab(
                      onBrowse: () => _select(NavTab.categories),
                      onCheckout: _openCheckout,
                    ),
                    OrdersTab(
                      key: ValueKey<String>('orders:$_ordersRevision'),
                      onBrowse: () => _select(NavTab.categories),
                    ),
                    ProfileTab(profile: widget.profile, onSignOut: _signOut),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                // Only the cart can carry a badge: it is the one number the app
                // actually knows. Orders has no badge because there are no
                // orders to count yet.
                child: AnimatedSlide(
                  offset: keyboardOpen ? const Offset(0, 1.6) : Offset.zero,
                  duration: Motion.base,
                  curve: Motion.curve,
                  child: IgnorePointer(
                    ignoring: keyboardOpen,
                    child: ListenableBuilder(
                      listenable: CartService.instance,
                      builder: (BuildContext context, Widget? _) => GlassBottomNav(
                        currentTab: _tab,
                        onTabSelected: _select,
                        badges: <NavTab, int>{
                          if (CartService.instance.itemCount > 0)
                            NavTab.cart: CartService.instance.itemCount,
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
