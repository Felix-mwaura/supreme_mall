import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/catalogue.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../theme/design.dart';
import '../../services/cart_service.dart';
import '../../utils/money.dart';
import '../../widgets/catalogue_image.dart';
import '../../widgets/light_ribbons.dart';

/// Product page: photo, name, merchant, price, availability, description.
///
/// It shows exactly what the database holds for this listing — no invented
/// ratings, calories, preparation times or variant options, because the product
/// model has none of those fields yet.
///
/// The action writes to a real cart (`public.cart_items`) and the database
/// refuses it when the listing is inactive, out of stock or sold by an
/// unapproved merchant. There is no rating row, no wishlist and no "Buy now":
/// the schema has no table behind any of them.
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.accent,
    this.icon = Icons.shopping_bag_outlined,
  });

  final CatalogueProduct product;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final bool soldOut = !product.inStock;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.midnight,
        bottomNavigationBar: _PriceBar(product: product, accent: accent),
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: midnightBackground),
          child: SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 24),
              children: <Widget>[
              Stack(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: CatalogueImage(
                      product: product,
                      accent: accent,
                      icon: icon,
                      borderRadius: 22,
                    ),
                  ),
                  Positioned(
                    left: 24,
                    top: 16,
                    child: _RoundButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.of(context).maybePop(),
                      label: 'Back',
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        if (product.categoryName.isNotEmpty) ...<Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: AppColors.hairlineDark),
                            ),
                            child: Text(
                              product.categoryName.toUpperCase(),
                              style: AppText.sectionLabel.copyWith(
                                fontSize: 8,
                                letterSpacing: 0.8,
                                color: accent,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(color: AppColors.hairlineDark),
                          ),
                          child: Text(
                            soldOut ? 'OUT OF STOCK' : 'IN STOCK',
                            style: AppText.sectionLabel.copyWith(
                              fontSize: 8,
                              letterSpacing: 0.8,
                              color: soldOut ? AppColors.inkMutedOnDark : AppColors.emerald,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      product.name,
                      style: AppText.screenTitle.copyWith(
                        fontSize: 22,
                        height: 1.22,
                        color: AppColors.inkOnDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        const Icon(Icons.storefront_outlined, size: 14, color: AppColors.inkMutedOnDark),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            product.businessArea.isEmpty
                                ? product.businessName
                                : '${product.businessName} · ${product.businessArea}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption.copyWith(
                              fontSize: 11,
                              color: AppColors.inkMutedOnDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          ksh(product.price.round()),
                          style: AppText.display.copyWith(fontSize: 26, color: AppColors.inkOnDark),
                        ),
                        if (product.unitLabel != null) ...<Widget>[
                          const SizedBox(width: 7),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text(
                              product.unitLabel!,
                              style: AppText.caption.copyWith(
                                fontSize: 11,
                                color: AppColors.inkMutedOnDark,
                              ),
                            ),
                          ),
                        ],
                        const Spacer(),
                        if (product.hasDiscount)
                          Text(
                            ksh(product.compareAtPrice!.round()),
                            style: AppText.caption.copyWith(
                              fontSize: 12,
                              color: AppColors.inkMutedOnDark,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                      ],
                    ),
                    if (product.hasDiscount)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Save ${ksh((product.compareAtPrice! - product.price).round())} · '
                              '${product.discountPercent}% off the previous price',
                          style: AppText.caption.copyWith(
                            fontSize: 10.5,
                            color: AppColors.emerald,
                          ),
                        ),
                      ),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: glassSurface(radius: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'About this item',
                            style: AppText.sectionLabel.copyWith(
                              fontSize: 9,
                              letterSpacing: 1,
                              color: AppColors.inkMutedOnDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            (product.description ?? '').trim().isEmpty
                                ? 'The merchant has not added a description for this item yet.'
                                : product.description!.trim(),
                            style: AppText.bodyTight.copyWith(
                              fontSize: 12.5,
                              height: 1.55,
                              color: AppColors.inkOnDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: glassSurface(radius: 18),
                      child: Column(
                        children: <Widget>[
                          _MetaRow(label: 'Sold by', value: product.businessName),
                          if (product.businessArea.isNotEmpty)
                            _MetaRow(label: 'Area', value: product.businessArea),
                          if (product.categoryName.isNotEmpty)
                            _MetaRow(label: 'Category', value: product.categoryName),
                          _MetaRow(
                            label: 'Availability',
                            value: soldOut
                                ? 'Out of stock — check back soon'
                                : 'Available to order',
                            valueColor: soldOut ? AppColors.inkMutedOnDark : AppColors.emerald,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Payment is on delivery. Placing the order sends it straight to '
                      'the shop, and its status stays visible on the Orders tab.',
                      textAlign: TextAlign.center,
                      style: AppText.caption.copyWith(
                        fontSize: 10,
                        height: 1.6,
                        color: AppColors.inkMutedOnDark,
                      ),
                    ),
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

/// The pinned price bar: price, quantity, and the one real action.
///
/// The action is now genuine — it writes to `public.cart_items`, and the
/// database refuses the insert when the listing is inactive, out of stock or
/// sold by an unapproved merchant. Checkout is still the next milestone, so
/// there is no "Buy now" beside it.
class _PriceBar extends StatefulWidget {
  const _PriceBar({required this.product, required this.accent});

  final CatalogueProduct product;
  final Color accent;

  @override
  State<_PriceBar> createState() => _PriceBarState();
}

class _PriceBarState extends State<_PriceBar> {
  int _quantity = 1;
  bool _adding = false;

  CatalogueProduct get _product => widget.product;
  bool get _soldOut => !_product.inStock;
  int get _ceiling => _product.stockQuantity <= 0 ? 1 : _product.stockQuantity;

  Future<void> _add() async {
    setState(() => _adding = true);
    final bool ok = await CartService.instance.add(_product, quantity: _quantity);
    if (!mounted) {
      return;
    }
    setState(() => _adding = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? '${_quantity == 1 ? _product.name : '$_quantity × ${_product.name}'} added to your cart'
                : (CartService.instance.error ?? 'Could not add this item.'),
          ),
          backgroundColor: ok ? AppColors.brandEmerald : const Color(0xFF8E1B12),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: emeraldHero,
        border: Border(top: BorderSide(color: AppColors.emeraldHairline)),
        boxShadow: <BoxShadow>[
          BoxShadow(color: Color(0x2E173F35), blurRadius: 24, offset: Offset(0, -6)),
        ],
      ),
      child: Stack(
        children: <Widget>[
          // The footer is a canopy like any other: light ribbons at the app's one
          // angle, painted behind the price and the button.
          const Positioned.fill(child: LightRibbons()),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          _soldOut
                              ? 'Out of stock'
                              : 'In stock · ${_product.stockQuantity} available',
                          style: AppText.caption.copyWith(
                            fontSize: 10.5,
                            color: AppColors.onEmeraldMuted,
                          ),
                        ),
                      ),
                      if (!_soldOut) _quantityStepper(),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              Text(
                                ksh(_product.price.round() * _quantity),
                                style: AppText.price.copyWith(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: _soldOut
                                      ? AppColors.onEmeraldMuted
                                      : AppColors.brandGold,
                                ),
                              ),
                              if (_product.unitLabel != null) ...<Widget>[
                                const SizedBox(width: 6),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 3),
                                  child: Text(
                                    _product.unitLabel!,
                                    style: AppText.caption.copyWith(
                                      fontSize: 10.5,
                                      color: AppColors.onEmeraldMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(width: 168, child: _addButton()),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Quantity stepper, dark-surface styling so it sits on the emerald footer.
  Widget _quantityStepper() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteGlass,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.glassEdgeSide),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _QtyButton(
            icon: Icons.remove_rounded,
            label: 'One less',
            onTap: _quantity > 1 ? () => setState(() => _quantity -= 1) : null,
            onDark: true,
          ),
          SizedBox(
            width: 24,
            child: Text(
              '$_quantity',
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: AppColors.onEmerald,
              ),
            ),
          ),
          _QtyButton(
            icon: Icons.add_rounded,
            label: 'One more',
            onTap: _quantity < _ceiling ? () => setState(() => _quantity += 1) : null,
            onDark: true,
          ),
        ],
      ),
    );
  }

  /// The one real action. Gold on emerald, sized so it never overflows when the
  /// system text scale is raised: the label scales down inside a fixed box.
  Widget _addButton() {
    return Semantics(
      button: true,
      enabled: !_soldOut && !_adding,
      label: _soldOut ? 'Out of stock' : 'Add to cart',
      child: GestureDetector(
        onTap: _soldOut || _adding ? null : _add,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 50,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: _soldOut
                ? AppColors.whiteFaint
                : (_adding ? AppColors.goldSoft : AppColors.brandGold),
            borderRadius: BorderRadius.circular(Corners.chip),
            boxShadow: _soldOut
                ? null
                : const <BoxShadow>[
                    BoxShadow(color: Color(0x33173F35), blurRadius: 12, offset: Offset(0, 4)),
                  ],
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  _soldOut
                      ? Icons.remove_shopping_cart_outlined
                      : Icons.add_shopping_cart_rounded,
                  size: 17,
                  color: _soldOut ? AppColors.onEmeraldMuted : AppColors.brandCharcoal,
                ),
                const SizedBox(width: 8),
                Text(
                  _soldOut
                      ? 'Out of stock'
                      : (_adding ? 'Adding…' : 'Add to cart'),
                  style: AppText.button.copyWith(
                    fontSize: 13.5,
                    color: _soldOut ? AppColors.onEmeraldMuted : AppColors.brandCharcoal,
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

class _QtyButton extends StatelessWidget {
  const _QtyButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.onDark = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        button: true,
        enabled: onTap != null,
        label: label,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(
            icon,
            size: 16,
            color: onTap == null
                ? (onDark ? AppColors.whiteMuted : AppColors.mutedText)
                : (onDark ? AppColors.onEmerald : AppColors.inkOnDark),
          ),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.label,
    required this.value,
    this.valueColor = AppColors.inkOnDark,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: AppText.caption.copyWith(fontSize: 10.5, color: AppColors.inkMutedOnDark),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppText.bodyTight.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap, required this.label});

  final IconData icon;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.glassFillDeep,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.glassEdge),
          ),
          child: Icon(icon, size: 20, color: AppColors.inkOnDark),
        ),
      ),
    );
  }
}
