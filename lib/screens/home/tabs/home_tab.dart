import 'package:flutter/material.dart';

import 'package:supreme_mall/models/catalogue.dart';
import 'package:supreme_mall/models/department.dart';
import 'package:supreme_mall/repositories/catalogue_repository.dart';
import 'package:supreme_mall/screens/catalogue/product_detail_screen.dart';
import 'package:supreme_mall/screens/catalogue/storefront_screen.dart';
import 'package:supreme_mall/theme/app_colors.dart';
import 'package:supreme_mall/theme/app_text.dart';
import 'package:supreme_mall/theme/design.dart';
import 'package:supreme_mall/widgets/dark_surface.dart';
import 'package:supreme_mall/widgets/supreme_search_field.dart';
import 'package:supreme_mall/widgets/product_card.dart';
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
  });

  final VoidCallback? onOpenCategories;
  final String? firstName;
  final String? area;
  final VoidCallback? onPickArea;
  final ValueChanged<SupremeDepartment>? onOpenDepartment;
  final ValueChanged<String>? onSearch;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  static const CatalogueRepository _repository = CatalogueRepository();

  final TextEditingController _search = TextEditingController();
  late Future<List<MerchantSummary>> _merchants;
  late Future<List<CatalogueProduct>> _products;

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
                await Future.wait(<Future<void>>[_merchants, _products]);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: Gaps.navClearance),
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Gaps.lg, Gaps.md, Gaps.lg, 0),
                    child: _Header(onBell: _showNotifications),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Gaps.lg, Gaps.xl, Gaps.lg, 0),
                    child: _Greeting(
                      firstName: widget.firstName,
                      area: widget.area,
                      onPickArea: widget.onPickArea,
                    ),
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
                    child: const DarkSectionLabel(label: 'Services'),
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
                    child: DarkSectionLabel(
                      label: 'Near you',
                      action: 'See all',
                      actionColor: AppColors.gold,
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
                    child: DarkSectionLabel(
                      label: 'Latest listings',
                      action: 'Browse',
                      actionColor: AppColors.gold,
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
  const _Header({required this.onBell});

  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const SupremeLogo(markSize: 34, onDark: true, showCompany: false),
        const Spacer(),
        InkWell(
          onTap: onBell,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: 44,
            height: 44,
            decoration: glassSurface(radius: 14),
            child: const Icon(
              Icons.notifications_none_rounded,
              size: 20,
              color: AppColors.inkOnDark,
            ),
          ),
        ),
      ],
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.firstName, required this.area, required this.onPickArea});

  final String? firstName;
  final String? area;
  final VoidCallback? onPickArea;

  String get _timeOfDay {
    final int hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    }
    if (hour < 17) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final String name = (firstName ?? '').trim();
    final String head = name.isEmpty ? _timeOfDay : '$_timeOfDay, $name';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(head, style: AppText.display.copyWith(fontSize: 24, color: AppColors.inkOnDark)),
        const SizedBox(height: 6),
        InkWell(
          onTap: onPickArea,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.place_outlined, size: 14, color: AppColors.gold),
                const SizedBox(width: 5),
                Text(
                  (area == null || area!.isEmpty) ? 'Choose area' : 'Deliver to $area',
                  style: AppText.caption.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.mutedText,
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 15,
                  color: AppColors.mutedText,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The three live services. Each carries its own service colour — sky for
/// Shopping, gold for Food, emerald for Fresh — because the brief defines those
/// identities and customers learn them.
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

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (int i = 0; i < departments.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: Gaps.md),
          _ServiceCard(
            department: departments[i],
            shops: loading ? null : _countFor(departments[i]),
            onTap: () => onOpen(departments[i]),
          ),
        ],
      ],
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.department, required this.shops, required this.onTap});

  final SupremeDepartment department;
  final int? shops;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool hasCount = shops != null;

    return Semantics(
      button: true,
      label: '${department.name}. ${department.tagline}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(Gaps.lg),
          decoration: glassSurface(radius: Glass.cardRadius),
          child: Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: department.accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: department.accent.withValues(alpha: 0.35)),
                ),
                child: Icon(department.icon, size: 22, color: department.accent),
              ),
              const SizedBox(width: Gaps.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      department.shortName,
                      style: AppText.cardTitle.copyWith(
                        fontSize: 15,
                        color: AppColors.inkOnDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      hasCount
                          ? '${shops == 0 ? 'No' : shops} '
                              '${shops == 1 ? 'shop' : 'shops'} nearby'
                          : department.tagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(
                        fontSize: 11,
                        color: AppColors.mutedText,
                      ),
                    ),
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
