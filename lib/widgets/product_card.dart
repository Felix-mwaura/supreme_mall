import 'package:flutter/material.dart';

import '../models/catalogue.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/design.dart';
import '../utils/money.dart';
import 'catalogue_image.dart';
import 'dark_surface.dart';

/// Which surface a card is sitting on.
///
/// The customer screens are moving to the ivory/editorial direction, so `light`
/// is the future default. `dark` exists so the storefront screens keep their
/// current navy cards until their own milestone converts them; once they do,
/// this enum loses a value rather than gaining a rival card widget.
enum ProductTone { light, dark }

/// The single product card used by every storefront and the home feed.
///
/// Deliberately sparse: photo, name (max two lines), merchant, price and — only
/// when the data supports it — a real previous price, a unit, or an
/// out-of-stock state. No ratings, no fake "bestseller" badges, no add-to-cart
/// button while no cart exists.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.accent,
    required this.onTap,
    this.icon = Icons.shopping_bag_outlined,
    this.showMerchant = true,
    this.tone = ProductTone.dark,
  });

  final CatalogueProduct product;
  final Color accent;
  final VoidCallback onTap;
  final IconData icon;
  final bool showMerchant;
  final ProductTone tone;

  @override
  Widget build(BuildContext context) {
    final bool light = tone == ProductTone.light;
    final bool soldOut = !product.inStock;

    final Color nameColor = soldOut
        ? (light ? AppColors.slate : AppColors.inkMutedOnDark)
        : (light ? AppColors.navy : AppColors.inkOnDark);
    final Color priceColor = soldOut
        ? (light ? AppColors.slate : AppColors.inkMutedOnDark)
        : (light ? AppColors.navy : AppColors.gold);
    final Color mutedColor = light ? AppColors.slate : AppColors.inkMutedOnDark;

    return Semantics(
      button: true,
      label: '${product.name}, ${ksh(product.price.round())}'
          '${soldOut ? ', out of stock' : ''}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        // A grid tile has a fixed height, so unbounded text growth would clip
        // or overflow. 130 % still honours large-text settings while keeping
        // price and unit readable; the tile is sized for exactly this.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: light ? lightCard() : darkSurface(radius: Corners.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Stack(
                  children: <Widget>[
                    CatalogueImage(
                      product: product,
                      accent: accent,
                      icon: icon,
                      borderRadius: Corners.tile,
                      onDark: !light,
                    ),
                    if (soldOut)
                      Positioned(
                        left: 6,
                        top: 6,
                        child: _Pill(
                          background: AppColors.navy,
                          label: 'SOLD OUT',
                          color: AppColors.white,
                          letterSpacing: 0.6,
                        ),
                      ),
                    if (product.hasDiscount && !soldOut)
                      Positioned(
                        left: 6,
                        top: 6,
                        child: _Pill(
                          background: AppColors.gold,
                          label: '-${product.discountPercent}%',
                          color: AppColors.navy,
                          letterSpacing: 0.4,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyTight.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                    color: nameColor,
                  ),
                ),
                if (showMerchant) ...<Widget>[
                  const SizedBox(height: 3),
                  Text(
                    product.businessName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(fontSize: 9.5, color: mutedColor),
                  ),
                ],
                const Spacer(),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        ksh(product.price.round()),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.price.copyWith(fontSize: 13.5, color: priceColor),
                      ),
                    ),
                    if (product.hasDiscount) ...<Widget>[
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          ksh(product.compareAtPrice!.round()),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.caption.copyWith(
                            fontSize: 9.5,
                            color: mutedColor,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (product.unitLabel != null)
                  Text(
                    product.unitLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(fontSize: 9, color: mutedColor),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small status pill over the photo. Only ever built from real data.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.background,
    required this.label,
    required this.color,
    required this.letterSpacing,
  });

  final Color background;
  final String label;
  final Color color;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: AppText.sectionLabel.copyWith(
          fontSize: 8,
          letterSpacing: letterSpacing,
          color: color,
        ),
      ),
    );
  }
}

/// Grey card shown while the first page loads. Same footprint as a real card,
/// so the grid does not reflow when data arrives.
///
/// Static on purpose: a pulsing shimmer is a continuous animation, and the
/// brief (and the mid-range Android target) both prefer restraint.
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key, this.tone = ProductTone.dark});

  final ProductTone tone;

  @override
  Widget build(BuildContext context) {
    final bool light = tone == ProductTone.light;
    final Color block = light ? AppColors.line : AppColors.surfaceRaised;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: light ? lightCard() : darkSurface(radius: Corners.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AspectRatio(
            aspectRatio: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: block,
                borderRadius: BorderRadius.circular(Corners.tile),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _Bar(width: double.infinity, color: block),
          const SizedBox(height: 6),
          _Bar(width: 62, color: block),
          const Spacer(),
          _Bar(width: 54, color: block, height: 11),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width, required this.color, this.height = 9});

  final double width;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
