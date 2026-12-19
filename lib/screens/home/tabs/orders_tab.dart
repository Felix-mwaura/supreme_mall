import 'package:flutter/material.dart';

import '../../../models/order.dart';
import '../../../repositories/order_repository.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../theme/design.dart';
import '../../../utils/money.dart';
import '../../../widgets/dark_surface.dart';
import '../../../widgets/supreme_glass.dart';

/// The customer's real orders.
///
/// Everything here comes from `public.orders` and `public.order_items` — the
/// rows `place_order` wrote. Amounts are the ones stored on the order, never
/// recomputed, and the status is whatever the merchant has actually set.
///
/// The empty state still explains the ladder, because a customer who has never
/// checked out deserves to know what the dots will mean; it is labelled as an
/// explanation, not as progress.
class OrdersTab extends StatefulWidget {
  const OrdersTab({
    super.key,
    this.onBrowse,
    this.repository = const OrderRepository(),
  });

  /// Switches the shell to Categories, so the empty state has somewhere to go.
  final VoidCallback? onBrowse;

  /// Injectable so widget tests never touch the network.
  final OrderRepository repository;

  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  late Future<List<PlacedOrder>> _orders = widget.repository.history();

  Future<void> _reload() async {
    setState(() => _orders = widget.repository.history());
    try {
      await _orders;
    } on OrderFailure {
      // The FutureBuilder renders the failure state.
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: FutureBuilder<List<PlacedOrder>>(
        future: _orders,
        builder: (BuildContext context, AsyncSnapshot<List<PlacedOrder>> snapshot) {
          final List<PlacedOrder> orders = snapshot.data ?? const <PlacedOrder>[];
          final bool loading = snapshot.connectionState == ConnectionState.waiting;

          return RefreshIndicator(
            color: AppColors.emerald,
            backgroundColor: AppColors.brandEmerald,
            onRefresh: _reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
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
                const SizedBox(height: Gaps.xl),
                if (loading && orders.isEmpty)
                  const _OrdersSkeleton()
                else if (snapshot.hasError && orders.isEmpty)
                  _OrdersError(
                    message: snapshot.error is OrderFailure
                        ? (snapshot.error! as OrderFailure).message
                        : 'Check your connection and try again.',
                    onRetry: _reload,
                  )
                else if (orders.isEmpty)
                  _EmptyOrders(onBrowse: widget.onBrowse)
                else
                  for (final PlacedOrder order in orders)
                    _OrderCard(order: order),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final PlacedOrder order;

  @override
  Widget build(BuildContext context) {
    final bool cancelled = order.status.isCancelled;

    return Padding(
      padding: const EdgeInsets.only(bottom: Gaps.md),
      child: SupremeGlassCard(
        radius: Glass.cardRadius,
        tone: GlassTone.cream,
        padding: const EdgeInsets.all(Gaps.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    order.businessName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.cardTitle.copyWith(
                      fontSize: 14.5,
                      color: AppColors.inkOnDark,
                    ),
                  ),
                ),
                _StatusChip(status: order.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${order.reference} · ${_dateLabel(order.placedAt)} · '
              '${order.itemCount} ${order.itemCount == 1 ? 'item' : 'items'}',
              style: AppText.caption.copyWith(fontSize: 10, color: AppColors.mutedText),
            ),
            const SizedBox(height: Gaps.sm),
            for (final OrderItem item in order.items.take(3))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 1.5),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '${item.quantity} × ${item.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(
                          fontSize: 11,
                          color: AppColors.inkOnDark,
                        ),
                      ),
                    ),
                    Text(
                      ksh(item.lineTotal.round()),
                      style: AppText.caption.copyWith(
                        fontSize: 11,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            if (order.items.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '+ ${order.items.length - 3} more',
                  style: AppText.caption.copyWith(fontSize: 10, color: AppColors.mutedText),
                ),
              ),
            const SizedBox(height: Gaps.sm),
            Container(height: 1, color: AppColors.glassDivider),
            const SizedBox(height: Gaps.sm),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Deliver to ${order.deliveryArea}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(fontSize: 10.5, color: AppColors.mutedText),
                  ),
                ),
                Text(
                  ksh(order.total.round()),
                  style: AppText.caption.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: cancelled ? AppColors.mutedText : AppColors.goldInk,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'Items ${ksh(order.subtotal.round())} · delivery ${ksh(order.deliveryFee.round())}',
              style: AppText.caption.copyWith(fontSize: 9.5, color: AppColors.mutedText),
            ),
            if (!cancelled) ...<Widget>[
              const SizedBox(height: Gaps.md),
              _Ladder(status: order.status),
            ],
          ],
        ),
      ),
    );
  }

  static String _dateLabel(DateTime? when) {
    if (when == null) {
      return 'Just now';
    }
    const List<String> months = <String>[
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final String time =
        '${when.hour.toString().padLeft(2, '0')}:${when.minute.toString().padLeft(2, '0')}';
    return '${when.day} ${months[when.month - 1]}, $time';
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final OrderStatus status;

  /// One pair of tokens per state. `received` was styled with the navy-era sky
  /// blue, which put a pale blue chip on a cream card (owner's screenshot).
  ({Color ink, Color fill, Color edge}) get _style {
    switch (status) {
      case OrderStatus.received:
      case OrderStatus.delivered:
        return (
          ink: AppColors.brandEmerald,
          fill: AppColors.emeraldTintSoft,
          edge: AppColors.emeraldEdge,
        );
      case OrderStatus.preparing:
      case OrderStatus.onTheWay:
        return (
          ink: AppColors.goldInk,
          fill: AppColors.goldSoft,
          edge: AppColors.goldEdge,
        );
      case OrderStatus.cancelled:
        return (
          ink: AppColors.brandInkMuted,
          fill: AppColors.brandCreamSunk,
          edge: AppColors.creamHairline,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ({Color ink, Color fill, Color edge}) style = _style;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: style.fill,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: style.edge),
      ),
      child: Text(
        status.label.toUpperCase(),
        style: AppText.sectionLabel.copyWith(
          fontSize: 8,
          letterSpacing: 0.9,
          color: style.ink,
        ),
      ),
    );
  }
}

/// The four-step delivery ladder, showing where this order actually is.
class _Ladder extends StatelessWidget {
  const _Ladder({required this.status});

  final OrderStatus status;

  static const List<OrderStatus> _steps = <OrderStatus>[
    OrderStatus.received,
    OrderStatus.preparing,
    OrderStatus.onTheWay,
    OrderStatus.delivered,
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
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
                    color: i <= status.step ? AppColors.gold : Colors.transparent,
                    border: Border.all(
                      color: i <= status.step ? AppColors.gold : AppColors.inkMutedOnDark,
                      width: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _steps[i].label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: AppText.caption.copyWith(
                    fontSize: 8.5,
                    fontWeight: i == status.step ? FontWeight.w800 : FontWeight.w500,
                    color: i <= status.step ? AppColors.inkOnDark : AppColors.mutedText,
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
                color: i < status.step ? AppColors.gold : AppColors.glassDivider,
              ),
            ),
        ],
      ],
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders({this.onBrowse});

  final VoidCallback? onBrowse;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const DarkEmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'No orders yet',
          message: 'Check out a cart and the order will appear here, with its '
              'status updating as the shop prepares it.',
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
        const SizedBox(height: Gaps.xl),
        const _LadderPreview(),
      ],
    );
  }
}

/// Explains the ladder before it can be seen on a real order.
class _LadderPreview extends StatelessWidget {
  const _LadderPreview();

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
              for (final OrderStatus step in _Ladder._steps) ...<Widget>[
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
                        step.label,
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
                if (step != _Ladder._steps.last)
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

class _OrdersError extends StatelessWidget {
  const _OrdersError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        DarkEmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'Could not load your orders',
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

class _OrdersSkeleton extends StatelessWidget {
  const _OrdersSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (int i = 0; i < 2; i++)
          Container(
            height: 150,
            margin: const EdgeInsets.only(bottom: Gaps.md),
            decoration: glassSurface(radius: Glass.cardRadius),
          ),
      ],
    );
  }
}
