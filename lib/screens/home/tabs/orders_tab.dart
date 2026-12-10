import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../theme/design.dart';

/// Orders tab.
///
/// There is no orders table yet, so this screen shows the truth: nothing. An
/// earlier version displayed three invented orders ("SM-1042 · On the way",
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

  /// Switches the shell to Categories, so the empty state has somewhere to go.
  final VoidCallback? onBrowse;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Gaps.page, Gaps.sm, Gaps.page, Gaps.navClearance),
        children: <Widget>[
          Text(
            'Orders',
            style: AppText.screenTitle.copyWith(fontSize: 24, color: AppColors.inkOnDark),
          ),
          const SizedBox(height: Gaps.xs),
          Text(
            'Track deliveries and reorder in two taps.',
            style: AppText.caption.copyWith(fontSize: 12, color: AppColors.mutedText),
          ),
          const SizedBox(height: Gaps.xxl),
          Container(
            padding: const EdgeInsets.all(Gaps.xl),
            decoration: glassSurface(radius: Glass.largeRadius),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.ambientGold,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.gold.withValues(alpha: 0.28)),
                  ),
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    size: 21,
                    color: AppColors.gold,
                  ),
                ),
                const SizedBox(height: Gaps.lg),
                Text(
                  'No orders yet',
                  style: AppText.cardTitle.copyWith(fontSize: 18, color: AppColors.inkOnDark),
                ),
                const SizedBox(height: Gaps.sm),
                Text(
                  'Ordering opens with the cart and checkout milestone. When it does, '
                  'live deliveries and past receipts will be listed here — read from '
                  'your own records, not simulated.',
                  style: AppText.body.copyWith(
                    fontSize: 12.5,
                    height: 1.55,
                    color: AppColors.mutedText,
                  ),
                ),
                if (onBrowse != null) ...<Widget>[
                  const SizedBox(height: Gaps.xl),
                  _BrowseButton(onTap: onBrowse!),
                ],
              ],
            ),
          ),
          const SizedBox(height: Gaps.xl),
          const _StatusPreview(),
        ],
      ),
    );
  }
}

/// Shows the delivery ladder the roadmap defines, without pretending an order
/// is on it. It is labelled as a preview so it cannot be mistaken for progress.
class _StatusPreview extends StatelessWidget {
  const _StatusPreview();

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
      decoration: glassSurface(radius: Glass.cardRadius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'HOW TRACKING WILL WORK',
            style: AppText.overline.copyWith(
              fontSize: 9,
              letterSpacing: 1,
              color: AppColors.inkMutedOnDark,
            ),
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
                          color: Colors.transparent,
                          border: Border.all(color: AppColors.inkMutedOnDark, width: 1.2),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _steps[i],
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: AppText.caption.copyWith(
                          fontSize: 9.5,
                          color: AppColors.inkMutedOnDark,
                        ),
                      ),
                    ],
                  ),
                ),
                if (i != _steps.length - 1)
                  Expanded(
                    child: Container(
                      height: 1,
                      margin: const EdgeInsets.only(bottom: 18),
                      color: AppColors.glassDivider,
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

/// The one gold action on this screen: the empty state always leaves a way out.
class _BrowseButton extends StatelessWidget {
  const _BrowseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Browse shops',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: Gaps.lg, vertical: 11),
          decoration: BoxDecoration(
            color: AppColors.gold,
            borderRadius: BorderRadius.circular(Corners.chip),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'Browse shops',
                style: AppText.caption.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(width: 5),
              const Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.navy),
            ],
          ),
        ),
      ),
    );
  }
}
