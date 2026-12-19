import 'package:flutter/material.dart';

import '../models/catalogue.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../utils/money.dart';

/// The price line used everywhere a product shows its cost.
///
/// The current price is the loudest thing on the card; a struck-through
/// previous price appears only when a merchant actually stored one
/// (`compare_at_price` above `price_kes`). An out-of-stock price drops to muted
/// grey rather than pretending to be buyable.
class PriceBlock extends StatelessWidget {
  const PriceBlock({
    super.key,
    required this.product,
    this.size = 14,
    this.color = AppColors.goldInk,
    this.previousColor = AppColors.mutedText,
    this.showPrevious = true,
    this.belowPrevious = false,
  });

  final CatalogueProduct product;
  final double size;

  /// Colour of the current price. Gold by default; cards on photography pass
  /// ivory so the gold stays on the action.
  final Color color;
  final Color previousColor;
  final bool showPrevious;

  /// Stack the previous price under the current one instead of beside it, for
  /// narrow columns where a row would ellipsise the number.
  final bool belowPrevious;

  @override
  Widget build(BuildContext context) {
    final bool hasPrevious = product.hasDiscount && showPrevious;
    final Color priceColor = product.inStock ? color : AppColors.mutedText;

    final Widget current = Text(
      ksh(product.price.round()),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppText.price.copyWith(fontSize: size, color: priceColor),
    );

    if (!hasPrevious) {
      return current;
    }

    final Widget previous = Text(
      ksh(product.compareAtPrice!.round()),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppText.caption.copyWith(
        fontSize: size * 0.68,
        color: previousColor,
        decoration: TextDecoration.lineThrough,
      ),
    );

    if (belowPrevious) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[current, const SizedBox(height: 1), previous],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Flexible(child: current),
        const SizedBox(width: 5),
        Flexible(child: previous),
      ],
    );
  }
}
