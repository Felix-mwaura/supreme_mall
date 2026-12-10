import 'package:flutter/material.dart';

import '../models/catalogue.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/design.dart';
import '../utils/money.dart';
import 'catalogue_image.dart';

/// The four product-card variants the app uses.
///
/// One widget, one place to change the card: the grid, the carousel, the featured
/// slot and the horizontal list are all this class with a different [variant].
/// A second card widget would drift from this one within a release.
enum ProductCardVariant {
  /// Default grid card: image on top, name, price.
  standard,

  /// Home-screen highlight: wide image, large price, stronger presence.
  featured,

  /// Narrow card for horizontal carousels.
  compact,

  /// Image left, information right — search results and suggestions.
  horizontal,
}

/// Premium Dark Glass product card.
///
/// Deliberately sparse: photo, name, merchant, price, and only the states the
/// data supports — a real previous price, a unit, or out-of-stock. No ratings
/// (no reviews table), no wishlist (not implemented), no add-to-cart (no cart
/// yet). A control that cannot do its job is worse than an empty space.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.accent,
    required this.onTap,
    this.icon = Icons.shopping_bag_outlined,
    this.showMerchant = true,
    this.variant = ProductCardVariant.standard,
    this.onAdd,
    this.adding = false,
  });

  final CatalogueProduct product;
  final Color accent;
  final VoidCallback onTap;
  final IconData icon;
  final bool showMerchant;
  final ProductCardVariant variant;

  /// Adds this product to the real cart. Null hides the control entirely —
  /// a cart button that cannot reach `cart_items` must not be drawn.
  final VoidCallback? onAdd;

  /// True while the add is in flight, so the button can show progress instead
  /// of accepting a second tap.
  final bool adding;

  @override
  Widget build(BuildContext context) {
    return switch (variant) {
      ProductCardVariant.featured => _FeaturedCard(card: this),
      ProductCardVariant.compact => _CompactCard(card: this),
      ProductCardVariant.horizontal => _HorizontalCard(card: this),
      ProductCardVariant.standard => _StandardCard(card: this),
    };
  }

  bool get soldOut => !product.inStock;

  String get semanticLabel =>
      '${product.name}, ${ksh(product.price.round())}${soldOut ? ', out of stock' : ''}';
}

// ---------------------------------------------------------------------------
// Variants
// ---------------------------------------------------------------------------

class _StandardCard extends StatelessWidget {
  const _StandardCard({required this.card});

  final ProductCard card;

  @override
  Widget build(BuildContext context) {
    final CatalogueProduct product = card.product;

    return Semantics(
      button: true,
      label: card.semanticLabel,
      child: GestureDetector(
        onTap: card.onTap,
        behavior: HitTestBehavior.opaque,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Container(
            padding: const EdgeInsets.all(9),
            decoration: glassSurface(radius: Corners.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Stack(
                  children: <Widget>[
                    CatalogueImage(
                      product: product,
                      accent: card.accent,
                      icon: card.icon,
                      borderRadius: Corners.tile,
                      onDark: true,
                    ),
                    ..._badges(card),
                  ],
                ),
                const SizedBox(height: 10),
                _Name(product: product),
                if (card.showMerchant) ...<Widget>[
                  const SizedBox(height: 3),
                  _Merchant(product: product),
                ],
                const Spacer(),
                const SizedBox(height: 7),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Expanded(child: _PriceRow(product: product, size: 14)),
                    _AddButton(card: card),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.card});

  final ProductCard card;

  @override
  Widget build(BuildContext context) {
    final CatalogueProduct product = card.product;

    return Semantics(
      button: true,
      label: card.semanticLabel,
      child: GestureDetector(
        onTap: card.onTap,
        behavior: HitTestBehavior.opaque,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: glassSurface(radius: Glass.largeRadius, selected: true),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  width: 118,
                  child: Stack(
                    children: <Widget>[
                      CatalogueImage(
                        product: product,
                        accent: card.accent,
                        icon: card.icon,
                        borderRadius: Corners.tile,
                        onDark: true,
                      ),
                      ..._badges(card),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        product.categoryName.isEmpty
                            ? 'Featured'
                            : product.categoryName.toUpperCase(),
                        style: AppText.overline.copyWith(
                          fontSize: 9,
                          color: AppColors.gold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _Name(product: product, maxLines: 3, size: 14.5),
                      const SizedBox(height: 8),
                      _PriceRow(product: product, size: 17),
                      const SizedBox(height: 8),
                      Row(
                        children: <Widget>[
                          const _OpenChip(),
                          const SizedBox(width: 8),
                          _AddButton(card: card, size: 34),
                        ],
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

class _CompactCard extends StatelessWidget {
  const _CompactCard({required this.card});

  final ProductCard card;

  @override
  Widget build(BuildContext context) {
    final CatalogueProduct product = card.product;

    return Semantics(
      button: true,
      label: card.semanticLabel,
      child: GestureDetector(
        onTap: card.onTap,
        behavior: HitTestBehavior.opaque,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: glassSurface(radius: Corners.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Stack(
                  children: <Widget>[
                    CatalogueImage(
                      product: product,
                      accent: card.accent,
                      icon: card.icon,
                      borderRadius: Corners.chip,
                      onDark: true,
                    ),
                    ..._badges(card),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyTight.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: card.soldOut ? AppColors.mutedText : AppColors.inkOnDark,
                  ),
                ),
                const SizedBox(height: 3),
                _PriceRow(product: product, size: 12, showPrevious: false),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HorizontalCard extends StatelessWidget {
  const _HorizontalCard({required this.card});

  final ProductCard card;

  @override
  Widget build(BuildContext context) {
    final CatalogueProduct product = card.product;

    return Semantics(
      button: true,
      label: card.semanticLabel,
      child: GestureDetector(
        onTap: card.onTap,
        behavior: HitTestBehavior.opaque,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: glassSurface(radius: Corners.card),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 76,
                  height: 76,
                  child: Stack(
                    children: <Widget>[
                      CatalogueImage(
                        product: product,
                        accent: card.accent,
                        icon: card.icon,
                        borderRadius: Corners.chip,
                        onDark: true,
                      ),
                      ..._badges(card),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      _Name(product: product, maxLines: 2),
                      if (card.showMerchant) ...<Widget>[
                        const SizedBox(height: 3),
                        _Merchant(product: product),
                      ],
                      const SizedBox(height: 6),
                      _PriceRow(product: product, size: 14),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                if (card.onAdd != null && !card.soldOut)
                  _AddButton(card: card)
                else
                  const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.mutedText),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pieces
// ---------------------------------------------------------------------------

/// The add-to-cart control.
///
/// Gold, because it is the one action on the card; 30–34 dp because the card is
/// small, wrapped in a padded tap target so the touch area still clears 44 dp.
/// Out of stock hides it: the database refuses that insert and the button would
/// be a lie.
class _AddButton extends StatelessWidget {
  const _AddButton({required this.card, this.size = 30});

  final ProductCard card;
  final double size;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? onAdd = card.onAdd;
    if (onAdd == null || card.soldOut) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: card.adding ? null : onAdd,
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        button: true,
        label: 'Add ${card.product.name} to cart',
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: card.adding ? AppColors.gold.withValues(alpha: 0.55) : AppColors.gold,
                borderRadius: BorderRadius.circular(size <= 30 ? 9 : 11),
              ),
              child: Icon(
                card.adding ? Icons.hourglass_top_rounded : Icons.add_rounded,
                size: size <= 30 ? 17 : 19,
                color: AppColors.navy,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Status badges built only from real values: a discount needs a stored previous
/// price, "out of stock" needs a stock count of zero. Nothing else is allowed.
List<Widget> _badges(ProductCard card) {
  final CatalogueProduct product = card.product;

  return <Widget>[
    if (card.soldOut)
      Positioned(
        left: 6,
        top: 6,
        child: _Badge(
          label: 'OUT OF STOCK',
          background: AppColors.deepNavy.withValues(alpha: 0.92),
          color: AppColors.mutedText,
        ),
      )
    else if (product.hasDiscount)
      Positioned(
        left: 6,
        top: 6,
        child: _Badge(
          label: '-${product.discountPercent}%',
          background: AppColors.gold,
          color: AppColors.navy,
        ),
      ),
  ];
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.background, required this.color});

  final String label;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: AppText.caption.copyWith(
          fontSize: 8.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
          height: 1.2,
          color: color,
        ),
      ),
    );
  }
}

class _Name extends StatelessWidget {
  const _Name({required this.product, this.maxLines = 2, this.size = 13});

  final CatalogueProduct product;
  final int maxLines;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      product.name,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: AppText.bodyTight.copyWith(
        fontSize: size,
        fontWeight: FontWeight.w600,
        height: 1.28,
        color: product.inStock ? AppColors.inkOnDark : AppColors.mutedText,
      ),
    );
  }
}

class _Merchant extends StatelessWidget {
  const _Merchant({required this.product});

  final CatalogueProduct product;

  @override
  Widget build(BuildContext context) {
    return Text(
      product.businessName,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppText.caption.copyWith(fontSize: 9.5, color: AppColors.mutedText),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.product,
    required this.size,
    this.showPrevious = true,
  });

  final CatalogueProduct product;
  final double size;
  final bool showPrevious;

  @override
  Widget build(BuildContext context) {
    final Color priceColor = product.inStock ? AppColors.gold : AppColors.mutedText;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Flexible(
          child: Text(
            ksh(product.price.round()),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.price.copyWith(fontSize: size, color: priceColor),
          ),
        ),
        if (_hasPrevious(product) && showPrevious) ...<Widget>[
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              ksh(product.compareAtPrice!.round()),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(
                fontSize: size * 0.68,
                color: AppColors.mutedText,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Kept as a tiny helper so the price row and the badge agree on what counts as
/// a discount: a stored previous price that is genuinely higher.
bool _hasPrevious(CatalogueProduct product) => product.hasDiscount;

/// The one call-to-action a card is allowed while no cart exists: open the item.
class _OpenChip extends StatelessWidget {
  const _OpenChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.gold,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'View',
            style: AppText.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_forward_rounded, size: 13, color: AppColors.navy),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Loading
// ---------------------------------------------------------------------------

/// Static skeleton with the same footprint as the real card, so grids do not
/// reflow when data lands. No shimmer: a continuous animation is exactly what a
/// mid-range phone cannot afford while scrolling.
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key, this.variant = ProductCardVariant.standard});

  final ProductCardVariant variant;

  @override
  Widget build(BuildContext context) {
    if (variant == ProductCardVariant.horizontal) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: glassSurface(radius: Corners.card),
        child: Row(
          children: <Widget>[
            _Block(width: 76, height: 76, radius: Corners.chip),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _Block(width: double.infinity, height: 10),
                  const SizedBox(height: 6),
                  _Block(width: 70, height: 9),
                  const SizedBox(height: 8),
                  _Block(width: 54, height: 11),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(9),
      decoration: glassSurface(radius: Corners.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AspectRatio(
            aspectRatio: 1,
            child: _Block(width: double.infinity, height: 0, radius: Corners.tile, expand: true),
          ),
          const SizedBox(height: 10),
          _Block(width: double.infinity, height: 10),
          const SizedBox(height: 6),
          _Block(width: 64, height: 9),
          const Spacer(),
          _Block(width: 54, height: 11),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({
    required this.width,
    required this.height,
    this.radius = 4,
    this.expand = false,
  });

  final double width;
  final double height;
  final double radius;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final Widget box = DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.glassBlue.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(radius),
      ),
    );

    if (expand) {
      return box;
    }
    return SizedBox(width: width, height: height, child: box);
  }
}
