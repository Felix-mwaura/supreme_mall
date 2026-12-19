import 'package:flutter/material.dart';

import '../models/catalogue.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/design.dart';
import '../utils/money.dart';
import 'catalogue_image.dart';
import 'price_block.dart';
import 'skeleton_box.dart';
import 'status_badge.dart';

/// The four product-card variants the app uses.
///
/// One widget, one place to change the card: the grid, the carousel, the featured
/// slot and the horizontal list are all this class with a different [variant].
/// A second card widget would drift from this one within a release.
enum ProductCardVariant {
  /// Default grid card: full-bleed photo, price, then name.
  standard,

  /// Home-screen highlight: wide image, large price, stronger presence.
  featured,

  /// Narrow card for horizontal carousels: photo, price, one-line name.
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
    this.onLight = false,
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

  /// Draws the card for the cream page instead of the dark glass canvas. Same
  /// structure, same facts — only the surface and the ink flip.
  final bool onLight;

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

  BoxDecoration get surface => onLight
      ? creamSurface(radius: Corners.card)
      : glassSurface(radius: Corners.card);

  /// The loud line: price. Gold on dark, deep gold on cream (contrast).
  Color get priceColor =>
      onLight ? AppColors.brandGoldDeep : AppColors.inkOnDark;

  /// The quiet lines: name, merchant.
  Color get secondaryColor =>
      onLight ? AppColors.brandInkMuted : AppColors.mutedText;

  Color get addInk => onLight ? AppColors.brandCharcoal : AppColors.navy;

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
          // The photo runs edge to edge and is clipped by the card itself, so
          // the top corners are the card's corners rather than a second, smaller
          // radius painted inside a padded box.
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: card.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Stack(
                  children: <Widget>[
                    CatalogueImage(
                      product: product,
                      accent: card.accent,
                      icon: card.icon,
                      borderRadius: 0,
                      onDark: !card.onLight,
                    ),
                    ..._badges(card),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: _AddButton(card: card, size: 34),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      // Price is the loudest line in the card; the name is a
                      // caption beneath it.
                      PriceBlock(
                        product: product,
                        size: 17,
                        color: card.priceColor,
                      ),
                      const SizedBox(height: 3),
                      _Name(
                        product: product,
                        maxLines: 2,
                        size: 12.5,
                        color: AppColors.mutedText,
                      ),
                      if (card.showMerchant) ...<Widget>[
                        const SizedBox(height: 2),
                        _Merchant(product: product, color: card.secondaryColor),
                      ],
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
                        onDark: !card.onLight,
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
                          color: AppColors.goldInk,
                        ),
                      ),
                      const SizedBox(height: 6),
                      PriceBlock(product: product, size: 19, color: card.priceColor),
                      const SizedBox(height: 4),
                      _Name(
                        product: product,
                        maxLines: 3,
                        size: 14,
                        color: AppColors.mutedText,
                      ),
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
            clipBehavior: Clip.antiAlias,
            decoration: card.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Stack(
                  children: <Widget>[
                    CatalogueImage(
                      product: product,
                      accent: card.accent,
                      icon: card.icon,
                      borderRadius: 0,
                      onDark: !card.onLight,
                    ),
                    ..._badges(card),
                    Positioned(
                      right: 4,
                      top: 4,
                      child: _AddButton(card: card, size: 30),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(9, 7, 9, 9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      PriceBlock(
                        product: product,
                        size: 14.5,
                        color: card.priceColor,
                        showPrevious: false,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodyTight.copyWith(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: card.secondaryColor,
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
            decoration: card.surface,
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
                        onDark: !card.onLight,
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
                      PriceBlock(product: product, size: 15, color: card.priceColor),
                      const SizedBox(height: 2),
                      _Name(product: product, maxLines: 2, color: card.secondaryColor),
                      if (card.showMerchant) ...<Widget>[
                        const SizedBox(height: 3),
                        _Merchant(product: product, color: card.secondaryColor),
                      ],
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
                shape: BoxShape.circle,
              ),
              child: Icon(
                card.adding ? Icons.hourglass_top_rounded : Icons.add_rounded,
                size: size <= 30 ? 17 : 19,
                color: card.addInk,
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
        left: 8,
        top: 8,
        child: StatusBadge(
          label: 'OUT OF STOCK',
          background: card.onLight
              ? AppColors.brandCharcoal
              : AppColors.deepNavy.withValues(alpha: 0.92),
          color: card.onLight ? AppColors.brandCream : AppColors.mutedText,
        ),
      )
    else if (product.hasDiscount)
      Positioned(
        left: 8,
        top: 8,
        child: StatusBadge(
          label: '-${product.discountPercent}%',
          background: card.onLight ? AppColors.brandGold : AppColors.gold,
          color: card.onLight ? AppColors.brandCharcoal : AppColors.navy,
        ),
      ),
  ];
}

class _Name extends StatelessWidget {
  const _Name({
    required this.product,
    this.maxLines = 2,
    this.size = 13,
    this.color,
  });

  final CatalogueProduct product;
  final int maxLines;
  final double size;

  /// Overrides the readable default. Photo-first cards pass the muted ink so the
  /// price above stays the loudest line.
  final Color? color;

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
        color: color ?? (product.inStock ? AppColors.inkOnDark : AppColors.mutedText),
      ),
    );
  }
}

class _Merchant extends StatelessWidget {
  const _Merchant({required this.product, required this.color});

  final CatalogueProduct product;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      product.businessName,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppText.caption.copyWith(fontSize: 9.5, color: color),
    );
  }
}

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
  const ProductCardSkeleton({
    super.key,
    this.variant = ProductCardVariant.standard,
    this.onLight = false,
  });

  final ProductCardVariant variant;

  /// Matches the card it stands in for, so a cream grid does not flash a dark
  /// skeleton in.
  final bool onLight;

  BoxDecoration get _surface => onLight
      ? creamSurface(radius: Corners.card)
      : glassSurface(radius: Corners.card);

  @override
  Widget build(BuildContext context) {
    if (variant == ProductCardVariant.horizontal) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: _surface,
        child: Row(
          children: <Widget>[
            SkeletonBox(
              width: 76,
              height: 76,
              radius: Corners.chip,
              color: onLight ? AppColors.brandCreamSunk : AppColors.glassBlue,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SkeletonBox(width: double.infinity, height: 10),
                  const SizedBox(height: 6),
                  SkeletonBox(width: 70, height: 9),
                  const SizedBox(height: 8),
                  SkeletonBox(width: 54, height: 11),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Same footprint as the photo-first card: a full-bleed square image block
    // and a short info panel, so nothing jumps when the real card arrives.
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: _surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AspectRatio(
            aspectRatio: 1,
            child: SkeletonBox(width: double.infinity, height: 0, radius: 0, expand: true),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SkeletonBox(width: 66, height: 14),
                const SizedBox(height: 7),
                SkeletonBox(width: double.infinity, height: 9),
                const SizedBox(height: 5),
                SkeletonBox(width: 48, height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
