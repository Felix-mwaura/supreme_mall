/// Orders as the app reads them.
///
/// Amounts are the ones stored on the order row, snapshotted when it was placed:
/// a later price change never rewrites history, and nothing here recomputes a
/// total from the catalogue.
library;

/// The delivery ladder. The database owns the same five values in
/// `public.order_status`; this enum is the display side, not the source of truth.
enum OrderStatus {
  received('received', 'Received'),
  preparing('preparing', 'Preparing'),
  onTheWay('on_the_way', 'On the way'),
  delivered('delivered', 'Delivered'),
  cancelled('cancelled', 'Cancelled');

  const OrderStatus(this.value, this.label);

  /// The value stored in Postgres.
  final String value;

  /// The words a customer sees.
  final String label;

  static OrderStatus fromValue(String? raw) {
    for (final OrderStatus status in OrderStatus.values) {
      if (status.value == raw) {
        return status;
      }
    }
    // An unknown status from a newer server must not crash the list; it reads as
    // the first honest step rather than inventing progress.
    return OrderStatus.received;
  }

  bool get isCancelled => this == OrderStatus.cancelled;

  bool get isComplete => this == OrderStatus.delivered;

  /// Position on the ladder, 0-based, for the progress dots. Cancelled orders
  /// have no position: they left the ladder.
  int get step {
    switch (this) {
      case OrderStatus.received:
        return 0;
      case OrderStatus.preparing:
        return 1;
      case OrderStatus.onTheWay:
        return 2;
      case OrderStatus.delivered:
        return 3;
      case OrderStatus.cancelled:
        return -1;
    }
  }
}

/// One line of an order: the name and price as they were when it was placed.
class OrderItem {
  const OrderItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  final String name;
  final int quantity;
  final double unitPrice;
  final double lineTotal;

  static OrderItem? tryFromMap(Map<String, dynamic> map) {
    final String name = (map['name'] as String?) ?? '';
    if (name.isEmpty) {
      return null;
    }
    return OrderItem(
      name: name,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: _toDouble(map['unit_price_kes']),
      lineTotal: _toDouble(map['line_total_kes']),
    );
  }
}

/// A placed order, joined to its merchant and its lines.
class PlacedOrder {
  const PlacedOrder({
    required this.id,
    required this.businessName,
    required this.status,
    required this.deliveryArea,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.placedAt,
    required this.items,
    this.note,
  });

  final String id;
  final String businessName;
  final OrderStatus status;
  final String deliveryArea;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final DateTime? placedAt;
  final List<OrderItem> items;
  final String? note;

  int get itemCount => items.fold<int>(0, (int sum, OrderItem item) => sum + item.quantity);

  /// Short human reference: the first eight characters of the row id.
  String get reference => id.length >= 8 ? id.substring(0, 8).toUpperCase() : id.toUpperCase();

  static PlacedOrder? tryFromMap(Map<String, dynamic> map) {
    final String id = (map['id'] as String?) ?? '';
    if (id.isEmpty) {
      return null;
    }

    final Map<String, dynamic>? business = map['businesses'] as Map<String, dynamic>?;
    final List<dynamic> rawItems = (map['order_items'] as List<dynamic>?) ?? const <dynamic>[];
    final String placed = (map['placed_at'] as String?) ?? '';

    return PlacedOrder(
      id: id,
      businessName: (business?['name'] as String?) ?? 'Merchant',
      status: OrderStatus.fromValue(map['status'] as String?),
      deliveryArea: (map['delivery_area'] as String?) ?? '',
      subtotal: _toDouble(map['subtotal_kes']),
      deliveryFee: _toDouble(map['delivery_fee_kes']),
      total: _toDouble(map['total_kes']),
      placedAt: DateTime.tryParse(placed)?.toLocal(),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(OrderItem.tryFromMap)
          .whereType<OrderItem>()
          .toList(growable: false),
      note: (map['note'] as String?)?.trim().isEmpty ?? true
          ? null
          : (map['note'] as String).trim(),
    );
  }
}

double _toDouble(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse('${value ?? ''}') ?? 0;
}
