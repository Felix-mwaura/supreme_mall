import 'package:flutter/material.dart';

import '../../../models/cart.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../theme/design.dart';
import '../../../utils/money.dart';
import '../../../widgets/catalogue_image.dart';
import '../../../widgets/dark_surface.dart';
import '../../../services/cart_service.dart';

/// The cart.
///
/// It shows what is genuinely in `public.cart_items` for this customer: lines,
/// quantities, a subtotal per merchant and in total. It does **not** show a
/// delivery fee, a discount or an order total, because none of those rules have
/// been agreed yet — and a "Checkout" button that cannot place an order would be
/// the dead control this project keeps refusing to ship.
class CartTab extends StatelessWidget {
  const CartTab({
    super.key,
    this.service,
    this.onBrowse,
    this.onCheckout,
  });

  /// Injectable so widget tests never touch the network.
  final CartService? service;

  /// Sends the customer back to browse from the empty state.
  final VoidCallback? onBrowse;

  /// Opens checkout. Null in tests and in any surface that has no checkout to
  /// offer, in which case the panel explains the boundary instead of pretending.
  final VoidCallback? onCheckout;

  CartService get _cart => service ?? CartService.instance;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: _cart,
        builder: (BuildContext context, Widget? _) {
          final Cart cart = _cart.cart;

          return RefreshIndicator(
            color: AppColors.emerald,
            backgroundColor: AppColors.brandEmerald,
            onRefresh: _cart.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(Gaps.page, Gaps.sm, Gaps.page, Gaps.navClearance),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Cart',
                        style: AppText.screenTitle.copyWith(
                          fontSize: 24,
                          color: AppColors.inkOnDark,
                        ),
                      ),
                    ),
                    if (!cart.isEmpty)
                      Text(
                        '${cart.itemCount} ${cart.itemCount == 1 ? 'item' : 'items'}',
                        style: AppText.caption.copyWith(
                          fontSize: 11.5,
                          color: AppColors.mutedText,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: Gaps.xs),
                Text(
                  'One basket, split by shop when you check out.',
                  style: AppText.caption.copyWith(fontSize: 12, color: AppColors.mutedText),
                ),
                const SizedBox(height: Gaps.xl),
                if (_cart.loading && cart.isEmpty)
                  const _CartSkeleton()
                else if (_cart.error != null && cart.isEmpty)
                  _CartError(message: _cart.error!, onRetry: _cart.load)
                else if (cart.isEmpty)
                  _EmptyCart(onBrowse: onBrowse)
                else ...<Widget>[
                  for (final MapEntry<String, List<CartLine>> group in cart.byMerchant.entries)
                    _MerchantGroup(
                      merchant: group.key,
                      lines: group.value,
                      service: _cart,
                    ),
                  const SizedBox(height: Gaps.sm),
                  _Totals(cart: cart, onCheckout: onCheckout),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MerchantGroup extends StatelessWidget {
  const _MerchantGroup({
    required this.merchant,
    required this.lines,
    required this.service,
  });

  final String merchant;
  final List<CartLine> lines;
  final CartService service;

  @override
  Widget build(BuildContext context) {
    final double groupTotal =
        lines.fold<double>(0, (double sum, CartLine line) => sum + line.lineTotal);

    return Padding(
      padding: const EdgeInsets.only(bottom: Gaps.lg),
      child: Container(
        padding: const EdgeInsets.fromLTRB(Gaps.md, Gaps.md, Gaps.md, Gaps.sm),
        decoration: glassSurface(radius: Glass.cardRadius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.storefront_outlined, size: 14, color: AppColors.mutedText),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    merchant,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.inkOnDark,
                    ),
                  ),
                ),
                Text(
                  ksh(groupTotal.round()),
                  style: AppText.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gaps.sm),
            Container(height: 1, color: AppColors.glassDivider),
            for (final CartLine line in lines)
              _CartRow(line: line, service: service),
          ],
        ),
      ),
    );
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow({required this.line, required this.service});

  final CartLine line;
  final CartService service;

  @override
  Widget build(BuildContext context) {
    final bool soldOut = !line.product.inStock;
    final int ceiling = line.product.stockQuantity <= 0 ? 99 : line.product.stockQuantity;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gaps.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 56,
            child: AspectRatio(
              aspectRatio: 1,
              child: CatalogueImage(
                product: line.product,
                accent: AppColors.brandEmerald,
                icon: Icons.shopping_bag_outlined,
                borderRadius: Corners.tile,
                onDark: true,
              ),
            ),
          ),
          const SizedBox(width: Gaps.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  line.product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyTight.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkOnDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${ksh(line.product.price.round())}'
                  '${line.product.unitLabel == null ? '' : ' · ${line.product.unitLabel}'}',
                  style: AppText.caption.copyWith(fontSize: 10.5, color: AppColors.mutedText),
                ),
                if (soldOut)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      'Out of stock — remove to check out later',
                      style: AppText.caption.copyWith(fontSize: 10, color: AppColors.goldInk),
                    ),
                  ),
                const SizedBox(height: Gaps.sm),
                Row(
                  children: <Widget>[
                    _Stepper(
                      quantity: line.quantity,
                      canIncrease: line.quantity < ceiling,
                      onDecrease: () => service.setQuantity(line, line.quantity - 1),
                      onIncrease: () => service.setQuantity(line, line.quantity + 1),
                    ),
                    const Spacer(),
                    Text(
                      ksh(line.lineTotal.round()),
                      style: AppText.caption.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.goldInk,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => service.remove(line),
            behavior: HitTestBehavior.opaque,
            child: Semantics(
              button: true,
              label: 'Remove ${line.product.name}',
              child: const SizedBox(
                width: 34,
                height: 34,
                child: Icon(Icons.close_rounded, size: 16, color: AppColors.mutedText),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.quantity,
    required this.canIncrease,
    required this.onDecrease,
    required this.onIncrease,
  });

  final int quantity;
  final bool canIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteFaint,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _StepButton(
            icon: quantity == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
            label: quantity == 1 ? 'Remove item' : 'One less',
            onTap: onDecrease,
          ),
          SizedBox(
            width: 26,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.inkOnDark,
              ),
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            label: 'One more',
            onTap: canIncrease ? onIncrease : null,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: label,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(
            icon,
            size: 15,
            color: enabled ? AppColors.inkOnDark : AppColors.mutedText,
          ),
        ),
      ),
    );
  }
}

/// Subtotal, and the honest boundary: checkout is the next milestone.
class _Totals extends StatelessWidget {
  const _Totals({required this.cart, this.onCheckout});

  final Cart cart;
  final VoidCallback? onCheckout;

  @override
  Widget build(BuildContext context) {
    final int merchants = cart.byMerchant.length;

    return Container(
      padding: const EdgeInsets.all(Gaps.lg),
      decoration: glassSurface(radius: Glass.largeRadius, raised: true),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Subtotal',
                  style: AppText.caption.copyWith(fontSize: 12, color: AppColors.mutedText),
                ),
              ),
              Text(
                ksh(cart.subtotal.round()),
                style: AppText.price.copyWith(fontSize: 20, color: AppColors.gold),
              ),
            ],
          ),
          const SizedBox(height: Gaps.xs),
          Text(
            merchants == 1
                ? 'Items from 1 shop. Delivery is calculated at checkout.'
                : 'Items from $merchants shops. You will check out one order per shop.',
            style: AppText.caption.copyWith(
              fontSize: 10.5,
              height: 1.5,
              color: AppColors.mutedText,
            ),
          ),
          const SizedBox(height: Gaps.md),
          if (onCheckout == null)
            // No checkout on this surface: say so instead of drawing a button
            // that cannot place an order.
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.whiteFaint,
                borderRadius: BorderRadius.circular(Corners.chip),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: Text(
                'Checkout is unavailable here',
                style: AppText.caption.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedText,
                ),
              ),
            )
          else
            Semantics(
              button: true,
              label: 'Checkout',
              child: GestureDetector(
                onTap: onCheckout,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(Corners.chip),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'Checkout · ${ksh(cart.subtotal.round())}',
                        style: AppText.button.copyWith(fontSize: 13.5, color: AppColors.navy),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded, size: 17, color: AppColors.navy),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart({this.onBrowse});

  final VoidCallback? onBrowse;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const DarkEmptyState(
          icon: Icons.shopping_basket_outlined,
          title: 'Your cart is empty',
          message: 'Add something from a shop and it will wait here for you.',
        ),
        if (onBrowse != null)
          Center(
            child: GestureDetector(
              onTap: onBrowse,
              behavior: HitTestBehavior.opaque,
              child: Semantics(
                button: true,
                label: 'Browse shops',
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(horizontal: Gaps.xl, vertical: 11),
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(Corners.chip),
                  ),
                  child: Text(
                    'Browse shops',
                    style: AppText.caption.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CartError extends StatelessWidget {
  const _CartError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        DarkEmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'Could not load your cart',
          message: message,
        ),
        Center(
          child: TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: AppColors.gold),
            child: const Text('Try again'),
          ),
        ),
      ],
    );
  }
}

class _CartSkeleton extends StatelessWidget {
  const _CartSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (int i = 0; i < 3; i++)
          Container(
            height: 84,
            margin: const EdgeInsets.only(bottom: Gaps.sm),
            decoration: glassSurface(radius: Glass.cardRadius),
          ),
      ],
    );
  }
}
