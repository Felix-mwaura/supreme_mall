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
import 'package:supreme_mall/utils/money.dart';
import 'package:supreme_mall/widgets/merchant_card.dart';
import 'package:supreme_mall/widgets/product_card.dart';
import 'package:supreme_mall/widgets/section_header_light.dart';
import 'package:supreme_mall/widgets/supreme_glass.dart';
import 'package:supreme_mall/widgets/supreme_search_field.dart';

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
      backgroundColor: AppColors.brandCream,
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
                    color: AppColors.creamHairline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Notifications',
                style: AppText.screenTitle.copyWith(fontSize: 19, color: AppColors.brandCharcoal),
              ),
              const SizedBox(height: 8),
              Text(
                'There is no notifications feed yet. Order updates live on the '
                'Orders tab, and the newest one shows on Home — this screen will '
                'not be filled with invented messages.',
                style: AppText.body.copyWith(color: AppColors.brandInkMuted),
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
        .toList(growable: false);
    final List<SupremeDepartment> soon = supremeDepartments
        .where((SupremeDepartment d) => !d.openForApplications)
        .toList(growable: false);

    return ColoredBox(
      color: AppColors.brandCream,
      child: FutureBuilder<List<MerchantSummary>>(
        future: _merchants,
        builder: (BuildContext context, AsyncSnapshot<List<MerchantSummary>> snapshot) {
          final List<MerchantSummary> merchants =
              snapshot.data ?? const <MerchantSummary>[];
          final bool loading = snapshot.connectionState == ConnectionState.waiting;

          return RefreshIndicator(
            color: AppColors.brandGold,
            backgroundColor: AppColors.brandCream,
            onRefresh: () async {
              _reload();
              await Future.wait(<Future<void>>[_merchants, _products, _latestOrder]);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: Gaps.navClearance),
              children: <Widget>[
                _EmeraldHero(
                  area: widget.area,
                  firstName: widget.firstName,
                  onPickArea: widget.onPickArea,
                  onBell: _showNotifications,
                  search: _search,
                  onSubmit: _submit,
                ),
                const SizedBox(height: Gaps.xl),
                _CategoryRow(
                  departments: <SupremeDepartment>[...live, ...soon],
                  onOpen: _openDepartment,
                ),
                const SizedBox(height: Gaps.xl),
                SectionHeaderLight(
                  title: 'Popular near you',
                  actionLabel: 'See all',
                  onAction: widget.onOpenCategories,
                  padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
                ),
                const SizedBox(height: Gaps.sm),
                _NearbyMerchants(
                  merchants: merchants,
                  loading: loading,
                  onOpen: _openMerchant,
                  onEmptyAction: widget.onOpenCategories,
                ),
                _CartStrip(onOpenCart: widget.onOpenCart),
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
                SectionHeaderLight(
                  title: 'Latest listings',
                  actionLabel: 'Browse',
                  onAction: widget.onOpenCategories,
                  padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
                ),
                const SizedBox(height: Gaps.sm),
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

class _EmeraldHero extends StatelessWidget {
  const _EmeraldHero({
    required this.area,
    required this.firstName,
    required this.onPickArea,
    required this.onBell,
    required this.search,
    required this.onSubmit,
  });

  final String? area;
  final String? firstName;
  final VoidCallback? onPickArea;
  final VoidCallback onBell;
  final TextEditingController search;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.viewPaddingOf(context).top;
    final String name = (firstName ?? '').trim();

    return Container(
      decoration: const BoxDecoration(gradient: emeraldHero),
      child: Stack(
        children: <Widget>[
          // Atmospheric lighting: two static radial glows, one cool from the
          // top-right and one warm from the bottom-left. Gradients only — no
          // blur, no animation, so they cost nothing while the page scrolls.
          Positioned(
            top: -120,
            right: -90,
            child: _HeroGlow(size: 320, color: AppColors.whiteGlass),
          ),
          Positioned(
            bottom: -90,
            left: -70,
            child: _HeroGlow(size: 280, color: AppColors.glassStreakWarm),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              Gaps.lg,
              topInset + Gaps.sm,
              Gaps.lg,
              Gaps.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const _BrandBlock(),
                    const SizedBox(width: Gaps.md),
                    Expanded(child: _LocationPill(area: area, onTap: onPickArea)),
                    const SizedBox(width: Gaps.sm),
                    _BellButton(onTap: onBell),
                  ],
                ),
                const SizedBox(height: Gaps.lg),
                _HeroSearch(controller: search, onSubmit: onSubmit),
                const SizedBox(height: Gaps.xl),
                Text(
                  'Everything you need,',
                  style: AppText.display.copyWith(
                    fontSize: 29,
                    color: AppColors.onEmerald,
                  ),
                ),
                Text(
                  'in one place.',
                  style: AppText.display.copyWith(
                    fontSize: 29,
                    color: AppColors.brandGold,
                  ),
                ),
                Container(
                  width: 132,
                  height: 3,
                  margin: const EdgeInsets.only(top: 9),
                  decoration: BoxDecoration(
                    color: AppColors.brandGold,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                if (name.isNotEmpty) ...<Widget>[
                  const SizedBox(height: Gaps.md),
                  // The one piece of handwriting in the hero: a greeting reads
                  // as a signature, a paragraph of script does not.
                  Text(
                    'Karibu, $name',
                    style: AppText.handwrite.copyWith(
                      fontSize: 19,
                      color: AppColors.onEmeraldMuted,
                    ),
                  ),
                ],
                const SizedBox(height: Gaps.lg),
                const _PromoBanner(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A soft circular light behind the hero. Static by design.
class _HeroGlow extends StatelessWidget {
  const _HeroGlow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[color, AppColors.scrimTop],
          ),
        ),
      ),
    );
  }
}

/// Gold bag mark and stacked wordmark, as the design reference shows it.
class _BrandBlock extends StatelessWidget {
  const _BrandBlock();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: goldFill,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.shopping_bag_rounded,
            size: 18,
            color: AppColors.brandEmerald,
          ),
        ),
        const SizedBox(width: 8),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'SUPREME',
              style: AppText.brandWordmark.copyWith(
                fontSize: 12.5,
                letterSpacing: 1.1,
                color: AppColors.onEmerald,
              ),
            ),
            Text(
              'MALL',
              style: AppText.brandWordmark.copyWith(
                fontSize: 12.5,
                letterSpacing: 3.2,
                color: AppColors.brandGold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Where the customer is. Tapping opens the existing area picker; the words are
/// the real chosen area, or an invitation to choose one.
class _LocationPill extends StatelessWidget {
  const _LocationPill({required this.area, required this.onTap});

  final String? area;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final String label =
        (area == null || area!.trim().isEmpty) ? 'Choose area' : area!.trim();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.whiteGlass,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.emeraldHairline),
        ),
        child: Row(
          children: <Widget>[
            const Icon(Icons.place_rounded, size: 13, color: AppColors.brandGold),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.bodyTight.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                  color: AppColors.onEmerald,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 15,
              color: AppColors.onEmeraldMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Notifications',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Corners.tile),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.whiteGlass,
            borderRadius: BorderRadius.circular(Corners.tile),
            border: Border.all(color: AppColors.emeraldHairline),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: <Widget>[
              const Icon(
                Icons.notifications_none_rounded,
                size: 20,
                color: AppColors.onEmerald,
              ),
              Positioned(
                right: 10,
                top: 9,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.brandOrange,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.brandEmerald, width: 1.5),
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

/// The search field on the hero: the shared glass field, emerald-toned.
///
/// No filter icon — this field submits a search, and a control that opens
/// nothing is exactly the decoration this project removes. The gold arrow only
/// exists once there is something to submit.
class _HeroSearch extends StatelessWidget {
  const _HeroSearch({required this.controller, required this.onSubmit});

  final TextEditingController controller;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) {
    return SupremeSearchField(
      hint: 'What are you looking for today?',
      controller: controller,
      onSubmitted: onSubmit,
      tone: SearchTone.onEmerald,
      trailing: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (BuildContext context, TextEditingValue value, Widget? child) {
          if (value.text.trim().isEmpty) {
            return const SizedBox.shrink();
          }
          return GestureDetector(
            onTap: () => onSubmit(controller.text),
            behavior: HitTestBehavior.opaque,
            child: Semantics(
              button: true,
              label: 'Search',
              child: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: goldFill,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.glassEdgeTop),
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 17,
                  color: AppColors.brandCharcoal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The gold banner. Brand copy only: there is no promotions table, so this
/// states what the platform does instead of inventing an offer.
///
/// Supreme Liquid Glass in gold: reflections inside the rectangle, a warm
/// streak, and the promo line in the owner's handwriting — the one place the
/// script carries a message rather than a greeting.
class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    return SupremeGlassCard(
      radius: Corners.card,
      tone: GlassTone.gold,
      selected: true,
      padding: const EdgeInsets.fromLTRB(Gaps.lg, Gaps.md, Gaps.md, Gaps.md),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text('One order. Multiple shops.', style: AppText.handwritten),
                const SizedBox(height: 2),
                Text(
                  'Shop across your favourite local businesses',
                  style: AppText.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onGoldMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Gaps.sm),
          // Handwritten voice, emerald tile: the one dark object on the banner,
          // which is what makes the gold read as lit rather than flat.
          SupremeGlassCard(
            radius: Corners.tile,
            tone: GlassTone.emerald,
            padding: const EdgeInsets.all(11),
            child: const Icon(
              Icons.shopping_cart_rounded,
              size: 22,
              color: AppColors.brandGold,
            ),
          ),
        ],
      ),
    );
  }
}

/// The department shortcut row: every tile is a real department, and the four
/// that are not open yet say `Soon`.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.departments, required this.onOpen});

  final List<SupremeDepartment> departments;
  final ValueChanged<SupremeDepartment> onOpen;

  @override
  Widget build(BuildContext context) {
    if (departments.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
        itemCount: departments.length,
        separatorBuilder: (BuildContext _, int __) => const SizedBox(width: Gaps.sm),
        itemBuilder: (BuildContext context, int index) {
          final SupremeDepartment department = departments[index];
          return _CategoryTile(
            department: department,
            live: department.openForApplications,
            onTap: () => onOpen(department),
          );
        },
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.department,
    required this.live,
    required this.onTap,
  });

  final SupremeDepartment department;
  final bool live;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: live ? department.name : '${department.name}, coming soon',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 84,
          child: SupremeGlassCard(
            radius: Corners.tile,
            tone: GlassTone.cream,
            // Live departments carry the gold rim that means "this works" in
            // this app; the four on the way keep a plain hairline and a muted
            // glyph, so nothing unavailable looks operational.
            borderColor: live ? AppColors.goldEdge : AppColors.creamHairline,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: live ? goldFill : null,
                    color: live ? null : AppColors.brandCreamSunk,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: live
                          ? AppColors.glassEdgeTop
                          : AppColors.creamHairline,
                    ),
                  ),
                  child: Icon(
                    department.icon,
                    size: 18,
                    color: live
                        ? AppColors.brandCharcoal
                        : AppColors.brandInkMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  department.shortName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: live
                        ? AppColors.brandCharcoal
                        : AppColors.brandInkMuted,
                  ),
                ),
                if (!live)
                  Text(
                    'Soon',
                    style: AppText.caption.copyWith(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandInkMuted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Approved merchants near the customer.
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
        height: 176,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
          itemCount: 2,
          separatorBuilder: (BuildContext _, int __) => const SizedBox(width: Gaps.md),
          itemBuilder: (BuildContext _, int __) => Container(
            width: 186,
            decoration: creamSurface(radius: Corners.card),
          ),
        ),
      );
    }

    if (merchants.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
        child: Container(
          padding: const EdgeInsets.all(Gaps.lg),
          decoration: creamSurface(radius: Corners.card),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'No shops listed yet',
                style: AppText.cardTitle.copyWith(
                  fontSize: 14,
                  color: AppColors.brandCharcoal,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Approved merchants appear here as soon as they join.',
                style: AppText.caption.copyWith(
                  fontSize: 11.5,
                  color: AppColors.brandInkMuted,
                ),
              ),
              if (onEmptyAction != null) ...<Widget>[
                const SizedBox(height: Gaps.sm),
                TextButton(
                  onPressed: onEmptyAction,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    foregroundColor: AppColors.brandGoldDeep,
                  ),
                  child: Text(
                    'Browse departments',
                    style: AppText.caption.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandGoldDeep,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 176,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
        itemCount: merchants.length,
        separatorBuilder: (BuildContext _, int __) => const SizedBox(width: Gaps.md),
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

    return Semantics(
      button: true,
      label: '${merchant.name}${merchant.area.isEmpty ? '' : ', ${merchant.area}'}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 186,
          child: SupremeGlassCard(
            radius: Corners.card,
            tone: GlassTone.cream,
            borderColor: AppColors.goldEdge,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // There is no merchant photo or logo column, so the image slot is
                // a designed panel with the shop's initial and its department
                // glyph. It fills with a real photograph the day the schema gains
                // one — and it keeps the glass reflections, so it still reads as
                // a surface rather than as a grey box.
                Stack(
                  children: <Widget>[
                    Container(
                      height: 78,
                      width: double.infinity,
                      decoration: const BoxDecoration(gradient: emeraldHero),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (primary != null) ...<Widget>[
                            Icon(
                              primary.icon,
                              size: 17,
                              color: AppColors.brandGold,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            _initial,
                            style: AppText.cardTitle.copyWith(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.onEmerald,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Positioned.fill(
                      child: GlassReflection(tone: GlassTone.emerald),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        merchant.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodyTight.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          height: 1.3,
                          color: AppColors.brandCharcoal,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        merchant.area.isEmpty
                            ? merchant.departmentsLabel
                            : '${merchant.area} · ${merchant.departmentsLabel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(
                          fontSize: 9.5,
                          color: AppColors.brandInkMuted,
                        ),
                      ),
                      const SizedBox(height: 7),
                      const VerifiedBadge(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Cart summary above the navigation: real count, real subtotal, and only when
/// the cart actually holds something.
class _CartStrip extends StatelessWidget {
  const _CartStrip({required this.onOpenCart});

  final VoidCallback? onOpenCart;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? onOpen = onOpenCart;
    if (onOpen == null) {
      return const SizedBox.shrink();
    }

    return ListenableBuilder(
      listenable: CartService.instance,
      builder: (BuildContext context, Widget? child) {
        final int count = CartService.instance.itemCount;
        if (count == 0) {
          return const SizedBox.shrink();
        }
        final String total = ksh(CartService.instance.subtotal.round());

        return Padding(
          padding: const EdgeInsets.fromLTRB(Gaps.lg, Gaps.lg, Gaps.lg, 0),
          child: SupremeGlassCard(
            radius: Corners.card,
            tone: GlassTone.cream,
            selected: true,
            padding: const EdgeInsets.all(Gaps.md),
            child: Row(
              children: <Widget>[
                Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    const Icon(
                      Icons.shopping_cart_rounded,
                      size: 24,
                      color: AppColors.brandEmerald,
                    ),
                    Positioned(
                      right: -7,
                      top: -7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.brandOrange,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$count',
                          style: AppText.caption.copyWith(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'Your cart',
                        style: AppText.bodyTight.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandCharcoal,
                        ),
                      ),
                      Text(
                        '$count ${count == 1 ? 'item' : 'items'} · $total',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(
                          fontSize: 10.5,
                          color: AppColors.brandInkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: onOpen,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                    decoration: BoxDecoration(
                      gradient: goldFill,
                      borderRadius: BorderRadius.circular(Corners.chip),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          'View cart',
                          style: AppText.caption.copyWith(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandCharcoal,
                          ),
                        ),
                        const SizedBox(width: 3),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 14,
                          color: AppColors.brandCharcoal,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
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
          padding: const EdgeInsets.fromLTRB(Gaps.lg, Gaps.lg, Gaps.lg, 0),
          child: Container(
            padding: const EdgeInsets.all(Gaps.md),
            decoration: creamSurface(radius: Corners.card, raised: true, emerald: true),
            child: Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.emeraldTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    closed ? Icons.receipt_long_rounded : Icons.local_shipping_outlined,
                    size: 18,
                    color: AppColors.brandEmerald,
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
                          color: AppColors.brandInkMuted,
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
                          color: AppColors.brandCharcoal,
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
                      foregroundColor: AppColors.brandGoldDeep,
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
              separatorBuilder: (BuildContext _, int __) => const SizedBox(width: Gaps.md),
              itemBuilder: (BuildContext _, int __) => const SizedBox(
                width: 132,
                child: ProductCardSkeleton(
                  variant: ProductCardVariant.compact,
                  onLight: true,
                ),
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

        final List<CatalogueProduct> products =
            snapshot.data ?? const <CatalogueProduct>[];
        if (products.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
            child: Container(
              padding: const EdgeInsets.all(Gaps.lg),
              decoration: creamSurface(radius: Corners.card),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Nothing listed yet',
                    style: AppText.cardTitle.copyWith(
                      fontSize: 14,
                      color: AppColors.brandCharcoal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Listings from approved shops show up here the moment they '
                    'publish a product.',
                    style: AppText.caption.copyWith(
                      fontSize: 11.5,
                      color: AppColors.brandInkMuted,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return SizedBox(
          height: 196,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Gaps.lg),
            itemCount: products.length,
            separatorBuilder: (BuildContext _, int __) => const SizedBox(width: Gaps.md),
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
                  onLight: true,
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
      decoration: creamSurface(radius: Corners.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Could not load shops',
            style: AppText.cardTitle.copyWith(
              fontSize: 14,
              color: AppColors.brandCharcoal,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: AppText.caption.copyWith(
              fontSize: 11.5,
              height: 1.5,
              color: AppColors.brandInkMuted,
            ),
          ),
          const SizedBox(height: Gaps.sm),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: AppColors.brandGoldDeep,
            ),
            child: Text(
              'Try again',
              style: AppText.caption.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.brandGoldDeep,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
