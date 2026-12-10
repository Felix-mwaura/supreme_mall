import 'package:flutter/material.dart';

import 'package:supreme_mall/models/catalogue.dart';
import 'package:supreme_mall/models/department.dart';
import 'package:supreme_mall/models/order.dart';
import 'package:supreme_mall/repositories/catalogue_repository.dart';
import 'package:supreme_mall/repositories/order_repository.dart';
import 'package:supreme_mall/services/cart_service.dart';
import 'package:supreme_mall/screens/catalogue/product_detail_screen.dart';
import 'package:supreme_mall/screens/catalogue/storefront_screen.dart';
import 'package:supreme_mall/theme/app_colors.dart';
import 'package:supreme_mall/theme/app_text.dart';
import 'package:supreme_mall/theme/design.dart';
import 'package:supreme_mall/widgets/dark_surface.dart';
import 'package:supreme_mall/widgets/supreme_search_field.dart';
import 'package:supreme_mall/widgets/product_card.dart';
import 'package:supreme_mall/widgets/section_header_dark.dart';
import 'package:supreme_mall/widgets/supreme_logo.dart';

/// Customer home — Premium Dark Glass.
///
/// Information architecture is unchanged from the build the owner already
/// approves: branding, search, the three live services, the four later ones, and
/// nearby merchants. Only the surface changed.
///
/// Everything on screen is real: service counts come from the approved merchants
/// in Supabase, nearby shops from the same query, and listings from `products`.
/// The active-order panel the design calls for is absent, because no order can
/// exist yet — there is no cart or checkout. It appears with them.
class HomeTab extends StatefulWidget {
  const HomeTab({
    super.key,
    this.onOpenCategories,
    this.firstName,
    this.area,
    this.onPickArea,
    this.onOpenDepartment,
    this.onSearch,
    this.onOpenCart,
    this.onOpenOrders,
  });

  final VoidCallback? onOpenCategories;
  final String? firstName;
  final String? area;
  final VoidCallback? onPickArea;
  final ValueChanged<SupremeDepartment>? onOpenDepartment;
  final ValueChanged<String>? onSearch;

  /// Jumps to the Cart tab. Null keeps the shortcut hidden — the header must not
  /// offer a button that cannot go anywhere.
  final VoidCallback? onOpenCart;

  /// Jumps to the Orders tab from the live-order strip.
  final VoidCallback? onOpenOrders;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  static const CatalogueRepository _repository = CatalogueRepository();
  static const OrderRepository _orders = OrderRepository();

  final TextEditingController _search = TextEditingController();
  late Future<List<MerchantSummary>> _merchants;
  late Future<List<CatalogueProduct>> _products;
  late Future<PlacedOrder?> _latestOrder;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _load() {
    _merchants = _repository.merchants(limit: 60);
    _products = _repository.products(limit: 8);
    _latestOrder = _loadLatestOrder();
  }

  /// The newest real order, or null. A strip that cannot read orders disappears
  /// rather than turning the whole feed into an error.
  Future<PlacedOrder?> _loadLatestOrder() async {
    try {
      final List<PlacedOrder> orders = await _orders.history(limit: 1);
      return orders.isEmpty ? null : orders.first;
    } on OrderFailure {
      return null;
    }
  }

  void _reload() => setState(_load);

  void _openDepartment(SupremeDepartment department) {
    final ValueChanged<SupremeDepartment>? open = widget.onOpenDepartment;
    if (open != null) {
      open(department);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => StorefrontScreen(department: department),
      ),
    );
  }

  void _openProduct(CatalogueProduct product) {
    final SupremeDepartment department = _departmentFor(product);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => ProductDetailScreen(
          product: product,
          accent: department.accent,
          icon: department.icon,
        ),
      ),
    );
  }

  void _openMerchant(MerchantSummary merchant) {
    final SupremeDepartment department = supremeDepartments.firstWhere(
      (SupremeDepartment d) => merchant.sellsIn(d.id),
      orElse: () => supremeDepartments.first,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => StorefrontScreen(
          department: department,
          merchant: merchant,
        ),
      ),
    );
  }

  SupremeDepartment _departmentFor(CatalogueProduct product) {
    for (final SupremeDepartment department in supremeDepartments) {
      if (department.id == product.departmentId) {
        return department;
      }
    }
    return supremeDepartments.first;
  }

  void _submit(String value) {
    final ValueChanged<String>? search = widget.onSearch;
    if (search != null) {
      search(value.trim());
    }
  }

  void _showNotifications() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.deepNavy,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Glass.largeRadius)),
      ),
      builder: (BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.glassBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Notifications',
                style: AppText.screenTitle.copyWith(fontSize: 19, color: AppColors.inkOnDark),
              ),
              const SizedBox(height: 8),
              Text(
                'Order updates will appear here once ordering goes live. There is '
                'nothing to show yet — we will not fill this screen with invented '
                'messages.',
                style: AppText.body.copyWith(color: AppColors.mutedText),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<SupremeDepartment> live = supremeDepartments
        .where((SupremeDepartment d) => d.openForApplications)
        .toList();
    final List<SupremeDepartment> soon = supremeDepartments
        .where((SupremeDepartment d) => !d.openForApplications)
        .toList();

    return SafeArea(
      bottom: false,
      child: FutureBuilder<List<MerchantSummary>>(
          future: _merchants,
          builder: (BuildContext context, AsyncSnapshot<List<MerchantSummary>> snapshot) {
            final List<MerchantSummary> merchants =
                snapshot.data ?? const <MerchantSummary>[];
            final bool loading = snapshot.connectionState == ConnectionState.waiting;

            return RefreshIndicator(
              color: AppColors.gold,
              backgroundColor: AppColors.deepNavy,
              onRefresh: () async {
                _reload();
                await Future.wait(<Future<void>>[_merchants, _products, _latestOrder]);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: Gaps.navClearance),
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Gaps.lg, Gaps.md, Gaps.lg, 0),
                    child: _Header(
                      onBell: _showNotifications,
                      area: widget.area,
                      onPickArea: widget.onPickArea,
                      onOpenCart: widget.onOpenCart,
                    ),
                  ),
                  if (widget.firstName != null && widget.firstName!.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(Gaps.lg, Gaps.md, Gaps.lg, 0),
                      child: Text(
                        'Hi ${widget.firstName!.trim()}',
                        style: AppText.caption.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(Gaps.lg, Gaps.md, Gaps.lg, 0),
                    child: _HeroPanel(),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Gaps.lg, Gaps.lg, Gaps.lg, 0),
                    child: SupremeSearchField(
                      hint: 'Search shops, food, produce',
                      controller: _search,
                      onSubmitted: _submit,
                      trailing: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _search,
                        builder: (BuildContext context, TextEditingValue value, Widget? child) {
                          if (value.text.trim().isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return GestureDetector(
                            onTap: () => _submit(_search.text),
                            behavior: HitTestBehavior.opaque,
                            child: Semantics(
                              button: true,
                              label: 'Search',
                              child: Container(
                                width: 30,
                                height: 30,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppColors.gold,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 16,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: Gaps.xl),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
                    child: const SectionHeaderDark(
                      title: 'Services',
                      icon: Icons.grid_view_rounded,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
                    child: _ServiceGrid(
                      departments: live,
                      merchants: merchants,
                      loading: loading,
                      onOpen: _openDepartment,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
                    child: _LaterServices(
                      departments: soon,
                      onOpen: _openDepartment,
                    ),
                  ),
                  _LatestOrderStrip(
                    future: _latestOrder,
                    onOpenOrders: widget.onOpenOrders,
                  ),
                  if (snapshot.hasError) ...<Widget>[
                    const SizedBox(height: Gaps.lg),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
                      child: _ErrorPanel(
                        message: '${snapshot.error}',
                        onRetry: _reload,
                      ),
                    ),
                  ],
                  const SizedBox(height: Gaps.xl),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
                    child: SectionHeaderDark(
                      title: 'Near you',
                      icon: Icons.storefront_rounded,
                      actionLabel: 'See all',
                      onAction: widget.onOpenCategories,
                    ),
                  ),
                  _NearbyMerchants(
                    merchants: merchants,
                    loading: loading,
                    onOpen: _openMerchant,
                    onEmptyAction: widget.onOpenCategories,
                  ),
                  const SizedBox(height: Gaps.xl),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
                    child: SectionHeaderDark(
                      title: 'Latest listings',
                      icon: Icons.bolt_rounded,
                      actionLabel: 'Browse',
                      onAction: widget.onOpenCategories,
                    ),
                  ),
                  _LatestListings(
                    future: _products,
                    departmentFor: _departmentFor,
                    onOpen: _openProduct,
                    onRetry: _reload,
                  ),
                ],
              ),
            );
          },
        ),
    );
  }
}

// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({
    required this.onBell,
    required this.area,
    required this.onPickArea,
    required this.onOpenCart,
  });

  final VoidCallback onBell;
  final String? area;
  final VoidCallback? onPickArea;
  final VoidCallback? onOpenCart;

  @override
  Widget build(BuildContext context) {
    final bool hasArea = area != null && area!.trim().isNotEmpty;

    return Row(
      children: <Widget>[
        const SupremeLogo(markSize: 34, onDark: true, showCompany: false),
        const SizedBox(width: 10),
        Expanded(
          child: InkWell(
            onTap: onPickArea,
            borderRadius: BorderRadius.circular(Corners.chip),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.place_outlined, size: 14, color: AppColors.gold),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          'Deliver to',
                          style: AppText.caption.copyWith(
                            fontSize: 9.5,
                            letterSpacing: 0.3,
                            color: AppColors.mutedText,
                          ),
                        ),
                        Text(
                          hasArea ? area!.trim() : 'Choose area',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.bodyTight.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                            color: AppColors.inkOnDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: AppColors.mutedText,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (onOpenCart != null)
          ListenableBuilder(
            listenable: CartService.instance,
            builder: (BuildContext context, Widget? _) => _HeaderAction(
              icon: Icons.shopping_basket_outlined,
              label: 'Cart',
              onTap: onOpenCart!,
              badge: CartService.instance.itemCount,
            ),
          ),
        const SizedBox(width: 8),
        _HeaderAction(
          icon: Icons.notifications_none_rounded,
          label: 'Notifications',
          onTap: onBell,
        ),
      ],
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Corners.tile),
        child: Container(
          width: 42,
          height: 42,
          decoration: glassSurface(radius: Corners.tile),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: <Widget>[
              Icon(icon, size: 20, color: AppColors.inkOnDark),
              if (badge > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      '$badge',
                      style: AppText.caption.copyWith(
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        color: AppColors.navy,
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

/// The brand statement, held to two lines with a soft gold bloom behind it.
///
/// No photograph and no numbers: the night-time storefront in the mockups is
/// concept art, and a delivery count would be invented until orders exist.
class _HeroPanel extends StatelessWidget {
  const _HeroPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.navyLift, AppColors.deepNavy, AppColors.midnight],
        ),
        borderRadius: Corners.heroRadius,
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -50,
            top: -60,
            child: Container(
              width: 170,
              height: 170,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[AppColors.ambientGold, Color(0x00D4A017)],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Gaps.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text.rich(
                  TextSpan(
                    style: AppText.display.copyWith(fontSize: 21, color: AppColors.inkOnDark),
                    children: const <TextSpan>[
                      TextSpan(text: 'One app. Multiple services.\n'),
                      TextSpan(
                        text: 'Endless solutions.',
                        style: TextStyle(color: AppColors.gold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Shop, eat and get fresh produce delivered from approved shops '
                  'around you.',
                  style: AppText.bodyTight.copyWith(
                    fontSize: 12,
                    height: 1.45,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The three live services, in the bento the reference uses: Shopping and Food
/// side by side, Fresh full width underneath.
///
/// Each keeps its own service colour — sky for Shopping, gold for Food, emerald
/// for Fresh — because the brief defines those identities and customers learn
/// them. The count is real: approved merchants that sell in that department.
class _ServiceGrid extends StatelessWidget {
  const _ServiceGrid({
    required this.departments,
    required this.merchants,
    required this.loading,
    required this.onOpen,
  });

  final List<SupremeDepartment> departments;
  final List<MerchantSummary> merchants;
  final bool loading;
  final ValueChanged<SupremeDepartment> onOpen;

  int _countFor(SupremeDepartment department) =>
      merchants.where((MerchantSummary m) => m.sellsIn(department.id)).length;

  String? _subtitleFor(SupremeDepartment department) {
    if (loading) {
      return department.tagline;
    }
    final int shops = _countFor(department);
    return '${shops == 0 ? 'No' : shops} ${shops == 1 ? 'shop' : 'shops'} nearby';
  }

  @override
  Widget build(BuildContext context) {
    if (departments.isEmpty) {
      return const SizedBox.shrink();
    }

    final List<SupremeDepartment> pair = departments.take(2).toList(growable: false);
    final List<SupremeDepartment> wide = departments.skip(2).toList(growable: false);

    return Column(
      children: <Widget>[
        if (pair.isNotEmpty)
          // IntrinsicHeight so the two tiles share a height even when one
          // subtitle wraps and the other does not.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = 0; i < pair.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: Gaps.md),
                  Expanded(
                    child: _ServiceTile(
                      department: pair[i],
                      subtitle: _subtitleFor(pair[i]),
                      onTap: () => onOpen(pair[i]),
                    ),
                  ),
                ],
              ],
            ),
          ),
        for (final SupremeDepartment department in wide) ...<Widget>[
          const SizedBox(height: Gaps.md),
          _ServiceWideTile(
            department: department,
            subtitle: _subtitleFor(department),
            onTap: () => onOpen(department),
          ),
        ],
      ],
    );
  }
}

/// Department glyph in its own tinted tile — the app-wide fallback whenever a
/// merchant has no logo, because the schema has no logo column.
class _ServiceGlyph extends StatelessWidget {
  const _ServiceGlyph({required this.department, this.size = 38});

  final SupremeDepartment department;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: department.accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: department.accent.withValues(alpha: 0.35)),
      ),
      child: Icon(department.icon, size: size * 0.48, color: department.accent),
    );
  }
}

/// Half-width bento tile (Shopping, Food).
class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.department,
    required this.subtitle,
    required this.onTap,
  });

  final SupremeDepartment department;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${department.name}. ${department.tagline}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(Gaps.lg),
          decoration: glassSurface(radius: Corners.card),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  _ServiceGlyph(department: department),
                  const Spacer(),
                  const Icon(
                    Icons.arrow_outward_rounded,
                    size: 15,
                    color: AppColors.mutedText,
                  ),
                ],
              ),
              const SizedBox(height: Gaps.md),
              Text(
                department.shortName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.cardTitle.copyWith(
                  fontSize: 14.5,
                  color: AppColors.inkOnDark,
                ),
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 3),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption.copyWith(
                    fontSize: 10.5,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-width bento tile (Fresh), tinted by its own accent.
class _ServiceWideTile extends StatelessWidget {
  const _ServiceWideTile({
    required this.department,
    required this.subtitle,
    required this.onTap,
  });

  final SupremeDepartment department;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${department.name}. ${department.tagline}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(Gaps.lg),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                department.accent.withValues(alpha: 0.26),
                AppColors.deepNavy.withValues(alpha: 0.92),
              ],
            ),
            borderRadius: Corners.cardRadius,
            border: Border.all(color: department.accent.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: <Widget>[
              _ServiceGlyph(department: department, size: 44),
              const SizedBox(width: Gaps.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      department.shortName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.cardTitle.copyWith(
                        fontSize: 15.5,
                        color: AppColors.inkOnDark,
                      ),
                    ),
                    if (subtitle != null) ...<Widget>[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(
                          fontSize: 11,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.mutedText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Later-phase services, deliberately quiet: they are visible so the platform
/// reads as one product, and labelled SOON so nobody taps expecting a catalogue.
class _LaterServices extends StatelessWidget {
  const _LaterServices({required this.departments, required this.onOpen});

  final List<SupremeDepartment> departments;
  final ValueChanged<SupremeDepartment> onOpen;

  @override
  Widget build(BuildContext context) {
    if (departments.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: Gaps.md),
      child: Wrap(
        spacing: Gaps.sm,
        runSpacing: Gaps.sm,
        children: departments.map((SupremeDepartment department) {
          return GestureDetector(
            onTap: () => onOpen(department),
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: glassSurface(radius: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(department.icon, size: 14, color: AppColors.mutedText),
                  const SizedBox(width: 6),
                  Text(
                    department.shortName,
                    style: AppText.caption.copyWith(
                      fontSize: 11.5,
                      color: AppColors.inkOnDark,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'SOON',
                    style: AppText.sectionLabel.copyWith(
                      fontSize: 7.5,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// The newest real order, when there is one.
///
/// The reference shows "#SM-1042 · rider Brian · 12 min". There is no riders
/// table, so the strip carries only what the database has: the order reference,
/// the shop, and the merchant-set status. With no order it renders nothing.
class _LatestOrderStrip extends StatelessWidget {
  const _LatestOrderStrip({required this.future, required this.onOpenOrders});

  final Future<PlacedOrder?> future;
  final VoidCallback? onOpenOrders;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PlacedOrder?>(
      future: future,
      builder: (BuildContext context, AsyncSnapshot<PlacedOrder?> snapshot) {
        final PlacedOrder? order = snapshot.data;
        if (order == null) {
          return const SizedBox.shrink();
        }

        final bool closed = order.status.isCancelled || order.status.isComplete;

        return Padding(
          padding: const EdgeInsets.fromLTRB(Gaps.lg, Gaps.xl, Gaps.lg, 0),
          child: Container(
            padding: const EdgeInsets.all(Gaps.md),
            decoration: glassSurface(radius: Corners.card, selected: true),
            child: Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    closed ? Icons.receipt_long_rounded : Icons.local_shipping_outlined,
                    size: 18,
                    color: AppColors.gold,
                  ),
                ),
                const SizedBox(width: Gaps.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'Order #${order.reference}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                          color: AppColors.mutedText,
                        ),
                      ),
                      Text(
                        '${order.businessName} · ${order.status.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodyTight.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                          color: AppColors.inkOnDark,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onOpenOrders != null)
                  TextButton(
                    onPressed: onOpenOrders,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: Gaps.sm),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      foregroundColor: AppColors.gold,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: Text(closed ? 'View' : 'Track'),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NearbyMerchants extends StatelessWidget {
  const _NearbyMerchants({
    required this.merchants,
    required this.loading,
    required this.onOpen,
    required this.onEmptyAction,
  });

  final List<MerchantSummary> merchants;
  final bool loading;
  final ValueChanged<MerchantSummary> onOpen;
  final VoidCallback? onEmptyAction;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return SizedBox(
        height: 76,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
          itemCount: 2,
          separatorBuilder: (_, __) => const SizedBox(width: Gaps.md),
          itemBuilder: (_, __) => Container(
            width: 250,
            decoration: darkSurface(radius: Corners.card),
          ),
        ),
      );
    }

    if (merchants.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
        child: DarkEmptyState(
          icon: Icons.storefront_outlined,
          title: 'No shops listed yet',
          message: 'Approved merchants appear here as soon as they join.',
        ),
      );
    }

    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
        itemCount: merchants.length,
        separatorBuilder: (_, __) => const SizedBox(width: Gaps.md),
        itemBuilder: (BuildContext context, int index) {
          final MerchantSummary merchant = merchants[index];
          return _MerchantRow(merchant: merchant, onTap: () => onOpen(merchant));
        },
      ),
    );
  }
}

class _MerchantRow extends StatelessWidget {
  const _MerchantRow({required this.merchant, required this.onTap});

  final MerchantSummary merchant;
  final VoidCallback onTap;

  String get _initial {
    final String name = merchant.name.trim();
    return name.isEmpty ? 'S' : name.substring(0, 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final SupremeDepartment? primary = supremeDepartments
        .where((SupremeDepartment d) => merchant.sellsIn(d.id))
        .firstOrNull;
    final Color accent = primary?.accent ?? AppColors.gold;

    return Semantics(
      button: true,
      label: '${merchant.name}${merchant.area.isEmpty ? '' : ', ${merchant.area}'}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 250,
          padding: const EdgeInsets.all(Gaps.md),
          decoration: glassSurface(radius: Corners.card),
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: accent.withValues(alpha: 0.30)),
                ),
                child: Text(
                  _initial,
                  style: AppText.cardTitle.copyWith(fontSize: 18, color: accent),
                ),
              ),
              const SizedBox(width: Gaps.md),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            merchant.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodyTight.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.inkOnDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.verified_rounded, size: 12, color: AppColors.emerald),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      merchant.area.isEmpty
                          ? merchant.departmentsLabel
                          : '${merchant.area} · ${merchant.departmentsLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(
                        fontSize: 10,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LatestListings extends StatelessWidget {
  const _LatestListings({
    required this.future,
    required this.departmentFor,
    required this.onOpen,
    required this.onRetry,
  });

  final Future<List<CatalogueProduct>> future;
  final SupremeDepartment Function(CatalogueProduct) departmentFor;
  final ValueChanged<CatalogueProduct> onOpen;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<CatalogueProduct>>(
      future: future,
      builder: (BuildContext context, AsyncSnapshot<List<CatalogueProduct>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(
            height: 196,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
              itemCount: 2,
              separatorBuilder: (_, __) => const SizedBox(width: Gaps.md),
              itemBuilder: (_, __) => const SizedBox(
                width: 132,
                child: ProductCardSkeleton(variant: ProductCardVariant.compact),
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
            child: _ErrorPanel(message: '${snapshot.error}', onRetry: onRetry),
          );
        }

        final List<CatalogueProduct> products = snapshot.data ?? const <CatalogueProduct>[];
        if (products.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
            child: const DarkEmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Nothing listed yet',
              message: 'Listings from approved shops show up here the moment they '
                  'publish a product.',
            ),
          );
        }

        return SizedBox(
          height: 196,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: Gaps.md),
            itemBuilder: (BuildContext context, int index) {
              final CatalogueProduct product = products[index];
              final SupremeDepartment department = departmentFor(product);
              return SizedBox(
                width: 132,
                child: ProductCard(
                  product: product,
                  accent: department.accent,
                  icon: department.icon,
                  variant: ProductCardVariant.compact,
                  showMerchant: false,
                  onTap: () => onOpen(product),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Gaps.lg),
      decoration: glassSurface(radius: Corners.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.error_outline_rounded, size: 16, color: Color(0xFFF2B8B5)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  message,
                  style: AppText.caption.copyWith(fontSize: 11.5, color: AppColors.inkOnDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gaps.sm),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
              foregroundColor: AppColors.gold,
            ),
            child: Text(
              'Try again',
              style: AppText.caption.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.gold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
