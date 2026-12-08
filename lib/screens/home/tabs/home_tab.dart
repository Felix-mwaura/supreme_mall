import 'package:flutter/material.dart';

import 'package:supreme_mall/models/catalogue.dart';
import 'package:supreme_mall/models/department.dart';
import 'package:supreme_mall/repositories/catalogue_repository.dart';
import 'package:supreme_mall/screens/catalogue/product_detail_screen.dart';
import 'package:supreme_mall/screens/catalogue/storefront_screen.dart';
import 'package:supreme_mall/theme/app_colors.dart';
import 'package:supreme_mall/theme/app_text.dart';
import 'package:supreme_mall/theme/design.dart';
import 'package:supreme_mall/widgets/error_banner.dart';
import 'package:supreme_mall/widgets/merchant_card.dart';
import 'package:supreme_mall/widgets/product_card.dart';
import 'package:supreme_mall/widgets/promo_carousel.dart';
import 'package:supreme_mall/widgets/section_header.dart';
import 'package:supreme_mall/widgets/supreme_logo.dart';

/// Customer home — the ivory/editorial direction.
///
/// Everything on this screen is real: departments come from
/// [supremeDepartments], shops from the approved businesses in Supabase,
/// listings from `products`. Nothing is invented to fill a gap — where the data
/// is empty, the empty state says so.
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

  /// Switches the shell to the Explore tab.
  final VoidCallback? onOpenCategories;

  /// Signed-in customer's first name, for the greeting.
  final String? firstName;

  /// Delivery area the customer picked, and how to change it.
  final String? area;
  final VoidCallback? onPickArea;

  /// Opens a live department's storefront.
  final ValueChanged<SupremeDepartment>? onOpenDepartment;

  /// Hands a typed query to the Explore tab, which owns the real search.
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
    _merchants = _repository.merchants(limit: 8);
    _products = _repository.products(limit: 12);
  }

  void _reload() {
    setState(_load);
  }

  // --- Navigation -----------------------------------------------------------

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
    final SupremeDepartment department = _departmentFor(product).$1;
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

  void _submitSearch(String value) {
    final ValueChanged<String>? search = widget.onSearch;
    if (search != null) {
      search(value.trim());
      return;
    }
    widget.onOpenCategories?.call();
  }

  /// The department a listing belongs to, with its presentation (accent, icon).
  (SupremeDepartment, bool) _departmentFor(CatalogueProduct product) {
    for (final SupremeDepartment department in supremeDepartments) {
      if (department.id == product.departmentId) {
        return (department, true);
      }
    }
    return (supremeDepartments.first, false);
  }

  // --- Build ----------------------------------------------------------------

  String get _greeting {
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
    final List<SupremeDepartment> live =
        supremeDepartments.where((SupremeDepartment d) => d.openForApplications).toList();
    final List<SupremeDepartment> soon =
        supremeDepartments.where((SupremeDepartment d) => !d.openForApplications).toList();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.navy,
        onRefresh: () async {
          _reload();
          await Future.wait(<Future<void>>[_merchants, _products]);
        },
        child: ListView(
          // Always scrollable so pull-to-refresh works even on a full screen.
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: Gaps.navClearance),
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.fromLTRB(Gaps.page, Gaps.md, Gaps.page, 0),
              child: _Header(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Gaps.page, Gaps.xxl, Gaps.page, 0),
              child: _Greeting(
                greeting: _greeting,
                firstName: widget.firstName,
                area: widget.area,
                onPickArea: widget.onPickArea,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Gaps.page, Gaps.lg, Gaps.page, 0),
              child: _SearchField(
                controller: _search,
                onSubmit: _submitSearch,
                onClear: () => setState(_search.clear),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Gaps.page, Gaps.xl, Gaps.page, 0),
              child: PromoCarousel(departments: live, onOpen: _openDepartment),
            ),
            const SizedBox(height: Gaps.xxl),
            SectionHeader(
              title: 'Departments',
              actionLabel: 'See all',
              onAction: widget.onOpenCategories,
              padding: const EdgeInsets.symmetric(horizontal: Gaps.page),
            ),
            const SizedBox(height: Gaps.md),
            SizedBox(
              height: 104,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: Gaps.page),
                itemCount: live.length,
                separatorBuilder: (_, __) => const SizedBox(width: Gaps.md),
                itemBuilder: (BuildContext context, int index) {
                  final SupremeDepartment department = live[index];
                  return _DepartmentTile(
                    department: department,
                    onTap: () => _openDepartment(department),
                  );
                },
              ),
            ),
            if (soon.isNotEmpty) ...<Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(Gaps.page, Gaps.md, Gaps.page, 0),
                child: Wrap(
                  spacing: Gaps.sm,
                  runSpacing: Gaps.sm,
                  children: soon
                      .map(
                        (SupremeDepartment department) => _SoonChip(name: department.shortName),
                      )
                      .toList(),
                ),
              ),
            ],
            const SizedBox(height: Gaps.xxl),
            SectionHeader(
              title: 'Featured shops',
              subtitle: 'Approved merchants in Nyeri',
              actionLabel: 'Explore',
              onAction: widget.onOpenCategories,
              padding: const EdgeInsets.symmetric(horizontal: Gaps.page),
            ),
            const SizedBox(height: Gaps.md),
            _MerchantStrip(
              future: _merchants,
              onRetry: _reload,
              onOpen: widget.onOpenCategories,
              onOpenMerchant: (MerchantSummary merchant) {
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
              },
            ),
            const SizedBox(height: Gaps.xxl),
            SectionHeader(
              title: 'Available now',
              subtitle: 'Live listings across the market',
              actionLabel: 'Browse',
              onAction: widget.onOpenCategories,
              padding: const EdgeInsets.symmetric(horizontal: Gaps.page),
            ),
            const SizedBox(height: Gaps.md),
            _ProductStrip(
              future: _products,
              onRetry: _reload,
              onOpenProduct: _openProduct,
              onOpenCategories: widget.onOpenCategories,
              departmentFor: _departmentFor,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const SupremeLogo(markSize: 32, onDark: false, showCompany: false),
        const Spacer(),
        _BellButton(onTap: () => _showNotifications(context)),
      ],
    );
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Corners.hero)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Gaps.xl, Gaps.lg, Gaps.xl, Gaps.xxl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: Gaps.xl),
                Text('Notifications', style: AppText.serifTitle.copyWith(color: AppColors.navy)),
                const SizedBox(height: Gaps.sm),
                Text(
                  'Order updates will appear here once ordering goes live. There is '
                  'nothing to show yet — we will not fill this screen with invented '
                  'messages.',
                  style: AppText.body.copyWith(color: AppColors.charcoal),
                ),
                const SizedBox(height: Gaps.xl),
              ],
            ),
          ),
        );
      },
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
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.line),
          ),
          child: const Icon(Icons.notifications_none_rounded, size: 20, color: AppColors.navy),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Greeting + search
// ---------------------------------------------------------------------------

class _Greeting extends StatelessWidget {
  const _Greeting({
    required this.greeting,
    required this.firstName,
    required this.area,
    required this.onPickArea,
  });

  final String greeting;
  final String? firstName;
  final String? area;
  final VoidCallback? onPickArea;

  @override
  Widget build(BuildContext context) {
    final String name = (firstName ?? '').trim();
    final String headline = name.isEmpty ? greeting : '$greeting, $name';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          headline,
          style: AppText.serifDisplay.copyWith(fontSize: 26, color: AppColors.navy),
        ),
        const SizedBox(height: Gaps.sm),
        InkWell(
          onTap: onPickArea,
          borderRadius: BorderRadius.circular(Corners.chip),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.place_outlined, size: 15, color: AppColors.goldInk),
                const SizedBox(width: 5),
                Text(
                  (area == null || area!.isEmpty) ? 'Choose area' : 'Deliver to $area',
                  style: AppText.caption.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.charcoal,
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.slate),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField({
    required this.controller,
    required this.onSubmit,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmit;
  final VoidCallback onClear;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool empty = widget.controller.text.isEmpty;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(Corners.card),
        border: Border.all(color: AppColors.line),
        boxShadow: Shadows.resting,
      ),
      child: TextField(
        controller: widget.controller,
        textInputAction: TextInputAction.search,
        onSubmitted: widget.onSubmit,
        style: AppText.body.copyWith(fontSize: 13.5, color: AppColors.navy),
        decoration: InputDecoration(
          hintText: 'Search products and shops',
          hintStyle: AppText.body.copyWith(fontSize: 13.5, color: AppColors.slate),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.navy),
          prefixIconConstraints: const BoxConstraints(minWidth: 46, minHeight: 46),
          suffixIcon: empty
              ? null
              : IconButton(
                  onPressed: widget.onClear,
                  icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.slate),
                  tooltip: 'Clear search',
                ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Departments
// ---------------------------------------------------------------------------

class _DepartmentTile extends StatelessWidget {
  const _DepartmentTile({required this.department, required this.onTap});

  final SupremeDepartment department;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${department.shortName}, ${department.tagline}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Corners.card),
        child: Container(
          width: 132,
          padding: const EdgeInsets.all(Gaps.md),
          decoration: lightCard(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Color.alphaBlend(
                    department.accent.withValues(alpha: 0.14),
                    AppColors.white,
                  ),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(department.icon, size: 19, color: department.accent),
              ),
              const Spacer(),
              Text(
                department.shortName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.bodyTight.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                department.tagline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption.copyWith(fontSize: 10, color: AppColors.slate),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SoonChip extends StatelessWidget {
  const _SoonChip({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Gaps.md, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(Corners.chip),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            name,
            style: AppText.caption.copyWith(fontSize: 11, color: AppColors.charcoal),
          ),
          const SizedBox(width: 5),
          Text(
            'SOON',
            style: AppText.overline.copyWith(fontSize: 8, color: AppColors.slate),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Data strips
// ---------------------------------------------------------------------------

class _MerchantStrip extends StatelessWidget {
  const _MerchantStrip({
    required this.future,
    required this.onRetry,
    required this.onOpen,
    required this.onOpenMerchant,
  });

  final Future<List<MerchantSummary>> future;
  final VoidCallback onRetry;
  final VoidCallback? onOpen;
  final ValueChanged<MerchantSummary> onOpenMerchant;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<MerchantSummary>>(
      future: future,
      builder: (BuildContext context, AsyncSnapshot<List<MerchantSummary>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: Gaps.page),
              itemCount: 2,
              separatorBuilder: (_, __) => const SizedBox(width: Gaps.md),
              itemBuilder: (_, __) => const MerchantCardSkeleton(),
            ),
          );
        }
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gaps.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ErrorBanner(message: '${snapshot.error}'),
                _RetryButton(onTap: onRetry),
              ],
            ),
          );
        }

        final List<MerchantSummary> merchants = snapshot.data ?? const <MerchantSummary>[];
        if (merchants.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gaps.page),
            child: _EmptyPanel(
              icon: Icons.storefront_outlined,
              title: 'No shops listed yet',
              message: 'Approved merchants appear here as soon as they join.',
              actionLabel: 'Explore the directory',
              onAction: onOpen,
            ),
          );
        }

        return SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Gaps.page),
            itemCount: merchants.length,
            separatorBuilder: (_, __) => const SizedBox(width: Gaps.md),
            itemBuilder: (BuildContext context, int index) {
              final MerchantSummary merchant = merchants[index];
              return MerchantCard(
                merchant: merchant,
                onTap: () => onOpenMerchant(merchant),
              );
            },
          ),
        );
      },
    );
  }
}

class _ProductStrip extends StatelessWidget {
  const _ProductStrip({
    required this.future,
    required this.onRetry,
    required this.onOpenProduct,
    required this.onOpenCategories,
    required this.departmentFor,
  });

  final Future<List<CatalogueProduct>> future;
  final VoidCallback onRetry;
  final ValueChanged<CatalogueProduct> onOpenProduct;
  final VoidCallback? onOpenCategories;
  final (SupremeDepartment, bool) Function(CatalogueProduct) departmentFor;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<CatalogueProduct>>(
      future: future,
      builder: (BuildContext context, AsyncSnapshot<List<CatalogueProduct>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(
            height: 264,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: Gaps.page),
              itemCount: 2,
              separatorBuilder: (_, __) => const SizedBox(width: Gaps.md),
              itemBuilder: (_, __) => const SizedBox(
                width: 150,
                child: ProductCardSkeleton(tone: ProductTone.light),
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gaps.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ErrorBanner(message: '${snapshot.error}'),
                _RetryButton(onTap: onRetry),
              ],
            ),
          );
        }

        final List<CatalogueProduct> products = snapshot.data ?? const <CatalogueProduct>[];
        if (products.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gaps.page),
            child: _EmptyPanel(
              icon: Icons.shopping_bag_outlined,
              title: 'Nothing listed yet',
              message: 'Listings from approved shops show up here the moment they '
                  'publish a product.',
              actionLabel: 'Browse shops',
              onAction: onOpenCategories,
            ),
          );
        }

        return SizedBox(
          height: 264,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Gaps.page),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: Gaps.md),
            itemBuilder: (BuildContext context, int index) {
              final CatalogueProduct product = products[index];
              final SupremeDepartment department = departmentFor(product).$1;
              return SizedBox(
                width: 150,
                child: ProductCard(
                  product: product,
                  accent: department.accent,
                  icon: department.icon,
                  tone: ProductTone.light,
                  onTap: () => onOpenProduct(product),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _RetryButton extends StatelessWidget {
  const _RetryButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.refresh_rounded, size: 16, color: AppColors.navy),
      label: Text(
        'Try again',
        style: AppText.caption.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.navy,
        ),
      ),
      style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Gaps.lg),
      decoration: lightCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 22, color: AppColors.slate),
          const SizedBox(height: Gaps.md),
          Text(
            title,
            style: AppText.bodyTight.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(message, style: AppText.mutedInk),
          if (onAction != null) ...<Widget>[
            const SizedBox(height: Gaps.sm),
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 40),
                alignment: Alignment.centerLeft,
                foregroundColor: AppColors.goldInk,
              ),
              child: Text(
                actionLabel,
                style: AppText.caption.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.goldInk,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
