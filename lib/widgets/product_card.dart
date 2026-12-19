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
import 'supreme_glass.dart';

/// The four product-card variants the app uses.
///
/// One widget, one place to change the card: the grid, the carousel, the featured
/// slot and the horizontal list are all this class with a different [variant].
/// A second card widget would drift from this one within a release.
enum ProductCardVariant {
  /// Default grid card: full-bleed photo over an ivory glass footer.
  standard,

  /// Home-screen highlight: wide image, large price, stronger presence.
  featured,

  /// Narrow card for horizontal carousels: photo, price, one-line name.
  compact,

  /// Image left, information right — search results and suggestions.
  horizontal,
}

/// Supreme product card (owner spec §4).
///
/// Photo first and as the visual focus; below it an ivory glass footer that
/// carries the facts — price in bold charcoal, then the name, then the merchant.
/// Only states the data supports are drawn: a real previous price, out of stock,
/// and the add control when a cart is actually reachable. No ratings (no reviews
/// table), no wishlist (not implemented). A control that cannot do its job is
/// worse than an empty space.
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

  /// Draws the card for the cream page. Kept for call sites that still pass it;
  /// every surface is now cream glass, so this only changes the placeholder tone.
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

  /// The loud line: price, in bold charcoal on the ivory footer (owner spec).
  Color get priceColor => onLight ? AppColors.brandCharcoal : AppColors.onEmerald;

  /// The quiet line: merchant.
  Color get secondaryColor =>
      onLight ? AppColors.brandInkMuted : AppColors.onEmeraldMuted;

  /// Names read as content, not as captions.
  Color get nameColor => onLight ? AppColors.brandCharcoal : AppColors.onEmerald;

  Color get addInk => AppColors.brandCharcoal;

  String get semanticLabel =>
      '${product.name}, ${ksh(product.price.round())}${soldOut ? ', out of stock' : ''}';
}

// ---------------------------------------------------------------------------
// Variants
// ---------------------------------------------------------------------------

/// The grid card.
///
/// Sizing is deliberately adaptive: inside a grid the tile height is fixed, so
/// the photo and the footer share it (6:5) and the card never leaves the dead
/// white band the previous layout showed under every product. Inside an
/// unbounded parent — a test, a scroll view without a height — it falls back to
/// a square photo and a shrink-wrapped footer instead of throwing.
class _StandardCard extends StatelessWidget {
  const _StandardCard({required this.card});

  final ProductCard card;

  @override
  Widget build(BuildContext context) {
    final CatalogueProduct product = card.product;

    final Widget photo = Stack(
      fit: StackFit.expand,
      children: <Widget>[
        CatalogueImage(
          product: product,
          accent: card.accent,
          icon: card.icon,
          borderRadius: 0,
          onDark: false,
          fill: true,
        ),
        ...badgesFor(card),
        Positioned(
          right: 8,
          bottom: 8,
          child: _AddButton(card: card, size: 32),
        ),
      ],
    );

    return Semantics(
      button: true,
      label: card.semanticLabel,
      child: GestureDetector(
        onTap: card.onTap,
        behavior: HitTestBehavior.opaque,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool bounded = constraints.hasBoundedHeight;

              return SupremeGlassCard(
                radius: Corners.card,
                tone: GlassTone.cream,
                borderColor: AppColors.goldEdge,
                child: bounded
                    ? Column(
                        children: <Widget>[
                          Expanded(flex: 6, child: photo),
                          Expanded(flex: 5, child: _Footer(card: card)),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          AspectRatio(aspectRatio: 1, child: photo),
                          _Footer(card: card),
                        ],
                      ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The ivory footer: price, name, merchant. Vertically centred inside whatever
/// height the tile gives it, so a tall tile looks composed rather than padded
/// out with emptiness.
class _Footer extends StatelessWidget {
  const _Footer({required this.card});

  final ProductCard card;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(11, 8, 11, 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            PriceBlock(product: card.product, size: 17, color: card.priceColor),
            const SizedBox(height: 3),
            _Name(
              product: card.product,
              maxLines: 2,
              size: 13,
              color: card.nameColor,
            ),
            if (card.showMerchant) ...<Widget>[
              const SizedBox(height: 4),
              _Merchant(product: card.product, color: card.secondaryColor),
            ],
          ],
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
          child: SupremeGlassCard(
            radius: Corners.hero,
            tone: GlassTone.cream,
            selected: true,
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  width: 118,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      CatalogueImage(
                        product: product,
                        accent: card.accent,
                        icon: card.icon,
                        borderRadius: Corners.tile,
                        onDark: false,
                      ),
                      ...badgesFor(card),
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
                        color: card.nameColor,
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
          child: SupremeGlassCard(
            radius: Corners.card,
            tone: GlassTone.cream,
            borderColor: AppColors.goldEdge,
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
                      onDark: false,
                    ),
                    ...badgesFor(card),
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
                          fontWeight: FontWeight.w600,
                          color: card.nameColor,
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
          child: SupremeGlassCard(
            radius: Corners.card,
            tone: GlassTone.cream,
            padding: const EdgeInsets.all(10),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 76,
                  height: 76,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      CatalogueImage(
                        product: product,
                        accent: card.accent,
                        icon: card.icon,
                        borderRadius: Corners.chip,
                        onDark: false,
                      ),
                      ...badgesFor(card),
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
                      _Name(product: product, maxLines: 2, color: card.nameColor),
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
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppColors.brandInkMuted,
                  ),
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
/// Gold, because it is the one action on the card, and deliberately small — 30
/// to 34 dp of surface inside a 44 dp tap target, so the photograph keeps the
/// attention (owner spec: "do not make the add-to-cart button unnecessarily
/// large"). Out of stock hides it: the database refuses that insert and the
/// button would be a lie.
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
                gradient: card.adding ? null : goldFill,
                color: card.adding ? AppColors.goldSoft : null,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.glassEdgeTop),
                boxShadow: Shadows.resting,
              ),
              child: Icon(
                card.adding ? Icons.hourglass_top_rounded : Icons.add_rounded,
                size: size <= 30 ? 18 : 20,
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
List<Widget> badgesFor(ProductCard card) {
  final CatalogueProduct product = card.product;

  return <Widget>[
    if (card.soldOut)
      const Positioned(
        left: 8,
        top: 8,
        child: StatusBadge(
          label: 'OUT OF STOCK',
          background: AppColors.brandCharcoal,
          color: AppColors.brandCream,
        ),
      )
    else if (product.hasDiscount)
      Positioned(
        left: 8,
        top: 8,
        child: StatusBadge(
          label: '-${product.discountPercent}%',
          background: AppColors.brandGold,
          color: AppColors.brandCharcoal,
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
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      product.name,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: AppText.bodyTight.copyWith(
        fontSize: size,
        fontWeight: FontWeight.w700,
        height: 1.28,
        color: color ?? AppColors.brandCharcoal,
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
      style: AppText.caption.copyWith(fontSize: 10, color: color),
    );
  }
}

/// The one call-to-action the featured card carries besides the add control.
class _OpenChip extends StatelessWidget {
  const _OpenChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        gradient: goldFill,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.glassEdgeTop),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'View',
            style: AppText.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.brandCharcoal,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.arrow_forward_rounded,
            size: 13,
            color: AppColors.brandCharcoal,
          ),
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
    this.onLight = true,
  });

  final ProductCardVariant variant;

  /// Kept so a call site that passes it still compiles; every skeleton is now
  /// drawn on the cream surface the real card uses.
  final bool onLight;

  @override
  Widget build(BuildContext context) {
    if (variant == ProductCardVariant.horizontal) {
      return SupremeGlassCard(
        radius: Corners.card,
        reflection: false,
        padding: const EdgeInsets.all(10),
        child: Row(
          children: <Widget>[
            const SkeletonBox(
              width: 76,
              height: 76,
              radius: Corners.chip,
              color: AppColors.brandCreamSunk,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SkeletonBox(width: double.infinity, height: 10),
                  const SizedBox(height: 6),
                  const SkeletonBox(width: 70, height: 9),
                  const SizedBox(height: 8),
                  const SkeletonBox(width: 54, height: 11),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Same footprint as the photo-first card: a full-bleed square image block
    // and a short info panel, so nothing jumps when the real card arrives.
    return SupremeGlassCard(
      radius: Corners.card,
      reflection: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const AspectRatio(
            aspectRatio: 1,
            child: SkeletonBox(
              width: double.infinity,
              height: 0,
              radius: 0,
              expand: true,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const SkeletonBox(width: 66, height: 14),
                const SizedBox(height: 7),
                SkeletonBox(width: double.infinity, height: 9),
                const SizedBox(height: 5),
                const SkeletonBox(width: 48, height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
