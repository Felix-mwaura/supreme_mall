import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../theme/design.dart';

/// Orders tab.
///
/// There is no orders table yet, so this screen shows the truth: nothing. The
/// previous version displayed three invented orders ("SM-1042 · On the way",
/// "Nyeri Fresh Mart", KSh 1,240) so the navigation build had something to look
/// at. They were indistinguishable from real records to anyone holding the
/// phone, which is the one thing a marketplace must never do — a customer who
/// sees a delivery "on the way" that does not exist has been lied to about
/// their own money.
///
/// The status ladder (Received → Preparing → On the way → Delivered) is still
/// the roadmap's workflow; it returns with the checkout milestone, when it can
/// be driven by real rows shared by customer, merchant and rider.
class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key, this.onBrowse});

  /// Switches the shell to Explore, so the empty state has somewhere to go.
  final VoidCallback? onBrowse;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Gaps.page, Gaps.md, Gaps.page, Gaps.navClearance),
        children: <Widget>[
          Text(
            'Orders',
            style: AppText.serifDisplay.copyWith(fontSize: 26, color: AppColors.navy),
          ),
          const SizedBox(height: Gaps.xs),
          Text(
            'Track deliveries and reorder in two taps.',
            style: AppText.caption.copyWith(fontSize: 12, color: AppColors.slate),
          ),
          const SizedBox(height: Gaps.xxl),
          Container(
            padding: const EdgeInsets.all(Gaps.xl),
            decoration: lightCard(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.navySoft,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    size: 21,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: Gaps.lg),
                Text(
                  'No orders yet',
                  style: AppText.serifTitle.copyWith(fontSize: 19, color: AppColors.navy),
                ),
                const SizedBox(height: Gaps.sm),
                Text(
                  'Ordering opens with the cart and checkout milestone. When it does, '
                  'live deliveries and past receipts will be listed here — pulled from '
                  'the orders table, not simulated.',
                  style: AppText.body.copyWith(fontSize: 12.5, color: AppColors.charcoal),
                ),
                if (onBrowse != null) ...<Widget>[
                  const SizedBox(height: Gaps.lg),
                  _BrowseButton(onTap: onBrowse!),
                ],
              ],
            ),
          ),
          const SizedBox(height: Gaps.xl),
          _StatusPreview(),
        ],
      ),
    );
  }
}

/// Shows the delivery ladder the roadmap defines, without pretending an order
/// is on it. It is labelled as a preview so it cannot be mistaken for progress.
class _StatusPreview extends StatelessWidget {
  static const List<String> _steps = <String>[
    'Received',
    'Preparing',
    'On the way',
    'Delivered',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Gaps.lg),
      decoration: lightCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'HOW TRACKING WILL WORK',
            style: AppText.overline.copyWith(fontSize: 9, color: AppColors.slate),
          ),
          const SizedBox(height: Gaps.md),
          Row(
            children: <Widget>[
              for (int i = 0; i < _steps.length; i++) ...<Widget>[
                Expanded(
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.line,
                          border: Border.all(color: AppColors.slate.withValues(alpha: 0.4)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _steps[i],
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: AppText.caption.copyWith(fontSize: 9.5, color: AppColors.slate),
                      ),
                    ],
                  ),
                ),
                if (i != _steps.length - 1)
                  Expanded(
                    child: Container(
                      height: 1,
                      margin: const EdgeInsets.only(bottom: 18),
                      color: AppColors.line,
                    ),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _BrowseButton extends StatelessWidget {
  const _BrowseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Gaps.lg, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.navy,
          borderRadius: BorderRadius.circular(Corners.chip),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'Browse shops',
              style: AppText.caption.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
            const SizedBox(width: 5),
            const Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.white),
          ],
        ),
      ),
    );
  }
}
