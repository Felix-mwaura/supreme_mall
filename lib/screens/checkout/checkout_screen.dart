import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/cart.dart';
import '../../repositories/order_repository.dart';
import '../../services/cart_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../theme/design.dart';
import '../../utils/money.dart';
import '../../widgets/dark_surface.dart';

/// Confirms a cart and places the order.
///
/// The screen shows the arithmetic the customer is agreeing to — subtotal per
/// shop, one delivery fee per shop, grand total — and nothing else. The numbers
/// are the ones `place_order` will recompute server-side; if the catalogue moved
/// between opening this screen and tapping the button, the database wins and its
/// message is shown instead of a silent re-quote.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.cart,
    this.initialArea,
    this.onPlaced,
    this.repository = const OrderRepository(),
  });

  final Cart cart;
  final String? initialArea;

  /// Called after the orders exist, so the shell can move to the Orders tab.
  final VoidCallback? onPlaced;
  final OrderRepository repository;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late final TextEditingController _area =
      TextEditingController(text: widget.initialArea ?? '');
  final TextEditingController _note = TextEditingController();

  late Future<double> _fee = widget.repository.deliveryFee();
  bool _placing = false;
  String? _error;

  @override
  void dispose() {
    _area.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _place(double fee) async {
    final String area = _area.text.trim();
    if (area.length < 2) {
      setState(() => _error = 'Enter the area or estate to deliver to.');
      return;
    }

    setState(() {
      _placing = true;
      _error = null;
    });

    try {
      await widget.repository.place(area: area, note: _note.text);
      // The cart rows are gone server-side; reload so the badge and the cart
      // tab agree with the database before the shell moves on.
      await CartService.instance.load();
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
      widget.onPlaced?.call();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Order placed. The shop will confirm it.'),
            backgroundColor: AppColors.brandEmerald,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          ),
        );
    } on OrderFailure catch (failure) {
      if (!mounted) {
        return;
      }
      setState(() {
        _placing = false;
        _error = failure.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Cart cart = widget.cart;
    final Map<String, List<CartLine>> byMerchant = cart.byMerchant;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.midnight,
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: midnightBackground),
          child: SafeArea(
            child: FutureBuilder<double>(
              future: _fee,
              builder: (BuildContext context, AsyncSnapshot<double> snapshot) {
                final double fee = snapshot.data ?? 0;
                final bool waiting = snapshot.connectionState == ConnectionState.waiting;
                final bool feeKnown = !waiting && !snapshot.hasError;
                final double grandTotal = cart.subtotal + fee * byMerchant.length;

                return Column(
                  children: <Widget>[
                    _Header(onBack: () => Navigator.of(context).maybePop()),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(Gaps.page, 0, Gaps.page, Gaps.xl),
                        children: <Widget>[
                          _DeliveryPanel(area: _area, note: _note),
                          const SizedBox(height: Gaps.lg),
                          _Summary(
                            cart: cart,
                            byMerchant: byMerchant,
                            fee: fee,
                            feeKnown: feeKnown,
                            grandTotal: grandTotal,
                          ),
                          if (snapshot.hasError) ...<Widget>[
                            const SizedBox(height: Gaps.lg),
                            // The order's total is decided server-side. If the fee
                            // cannot be quoted here, the button stays closed rather
                            // than showing a total that will not be the one charged.
                            const _ErrorPanel(
                              message: 'Could not confirm the delivery fee. Check your '
                                  'connection and try again — nothing has been ordered.',
                            ),
                          ],
                          if (_error != null) ...<Widget>[
                            const SizedBox(height: Gaps.lg),
                            _ErrorPanel(message: _error!),
                          ],
                        ],
                      ),
                    ),
                    _PayBar(
                      total: grandTotal,
                      placing: _placing,
                      enabled: feeKnown && !_placing && !cart.isEmpty,
                      onPlace: () => _place(fee),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, Gaps.page, 8),
      child: Row(
        children: <Widget>[
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.inkOnDark),
            tooltip: 'Back',
          ),
          const SizedBox(width: 2),
          Text(
            'Checkout',
            style: AppText.screenTitle.copyWith(fontSize: 22, color: AppColors.inkOnDark),
          ),
        ],
      ),
    );
  }
}

class _DeliveryPanel extends StatelessWidget {
  const _DeliveryPanel({required this.area, required this.note});

  final TextEditingController area;
  final TextEditingController note;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Gaps.lg),
      decoration: glassSurface(radius: Glass.cardRadius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const DarkSectionLabel(label: 'Deliver to'),
          TextField(
            controller: area,
            textCapitalization: TextCapitalization.words,
            cursorColor: AppColors.goldInk,
            style: AppText.bodyTight.copyWith(color: AppColors.inkOnDark, fontSize: 13),
            decoration: _field('Area or estate, e.g. Nyeri Town', Icons.place_outlined),
          ),
          const SizedBox(height: Gaps.md),
          TextField(
            controller: note,
            maxLines: 2,
            cursorColor: AppColors.goldInk,
            style: AppText.bodyTight.copyWith(color: AppColors.inkOnDark, fontSize: 13),
            decoration: _field('Landmark or note for the rider (optional)', Icons.notes_rounded),
          ),
        ],
      ),
    );
  }

  InputDecoration _field(String hint, IconData icon) {
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: AppColors.whiteFaint,
      hintText: hint,
      hintStyle: AppText.caption.copyWith(fontSize: 11.5, color: AppColors.mutedText),
      prefixIcon: Icon(icon, size: 17, color: AppColors.mutedText),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Corners.chip),
        borderSide: const BorderSide(color: AppColors.glassBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Corners.chip),
        borderSide: const BorderSide(color: AppColors.gold, width: 1.4),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.cart,
    required this.byMerchant,
    required this.fee,
    required this.feeKnown,
    required this.grandTotal,
  });

  final Cart cart;
  final Map<String, List<CartLine>> byMerchant;
  final double fee;
  final bool feeKnown;
  final double grandTotal;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Gaps.lg),
      decoration: glassSurface(radius: Glass.cardRadius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const DarkSectionLabel(label: 'What you are buying'),
          for (final MapEntry<String, List<CartLine>> group in byMerchant.entries) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '${group.key} · ${group.value.length} ${group.value.length == 1 ? 'item' : 'items'}',
                      style: AppText.caption.copyWith(
                        fontSize: 11.5,
                        color: AppColors.inkOnDark,
                      ),
                    ),
                  ),
                  Text(
                    ksh(group.value
                        .fold<double>(0, (double sum, CartLine line) => sum + line.lineTotal)
                        .round()),
                    style: AppText.caption.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: Gaps.sm),
          Container(height: 1, color: AppColors.glassDivider),
          const SizedBox(height: Gaps.sm),
          _Line(label: 'Subtotal', value: ksh(cart.subtotal.round())),
          _Line(
            label: byMerchant.length == 1
                ? 'Delivery'
                : 'Delivery (${byMerchant.length} shops)',
            value: feeKnown
                ? ksh((fee * byMerchant.length).round())
                : 'Checking…',
          ),
          const SizedBox(height: Gaps.xs),
          Text(
            'One order per shop. Each shop delivers its own items and carries '
            'its own delivery fee. Pay on delivery for now — card payment is not '
            'connected yet.',
            style: AppText.caption.copyWith(
              fontSize: 10,
              height: 1.55,
              color: AppColors.mutedText,
            ),
          ),
          const SizedBox(height: Gaps.md),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Total',
                  style: AppText.caption.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkOnDark,
                  ),
                ),
              ),
              Text(
                ksh(grandTotal.round()),
                style: AppText.price.copyWith(fontSize: 22, color: AppColors.goldInk),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: AppText.caption.copyWith(fontSize: 11.5, color: AppColors.mutedText),
            ),
          ),
          Text(
            value,
            style: AppText.caption.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.inkOnDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _PayBar extends StatelessWidget {
  const _PayBar({
    required this.total,
    required this.placing,
    required this.enabled,
    required this.onPlace,
  });

  final double total;
  final bool placing;
  final bool enabled;
  final VoidCallback onPlace;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.glassFill, AppColors.glassFillDeep],
        ),
        border: Border(top: BorderSide(color: AppColors.glassBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gaps.page, 10, Gaps.page, 10),
          child: Semantics(
            button: true,
            enabled: enabled,
            label: 'Place order',
            child: GestureDetector(
              onTap: enabled ? onPlace : null,
              behavior: HitTestBehavior.opaque,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: !enabled
                      ? AppColors.gold.withValues(alpha: 0.45)
                      : (placing ? AppColors.gold.withValues(alpha: 0.55) : AppColors.gold),
                  borderRadius: BorderRadius.circular(Corners.chip),
                ),
                child: Text(
                  placing ? 'Placing order…' : 'Place order · ${ksh(total.round())}',
                  style: AppText.button.copyWith(fontSize: 13.5, color: AppColors.navy),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Gaps.md),
      decoration: BoxDecoration(
        color: const Color(0xFF8E1B12).withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(Corners.chip),
        border: Border.all(color: const Color(0xFF8E1B12).withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.error_outline_rounded, size: 16, color: Color(0xFFF3B0A8)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: AppText.caption.copyWith(fontSize: 11, height: 1.5, color: AppColors.inkOnDark),
            ),
          ),
        ],
      ),
    );
  }
}
