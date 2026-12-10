import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supreme_mall/models/cart.dart';
import 'package:supreme_mall/models/catalogue.dart';
import 'package:supreme_mall/models/order.dart';
import 'package:supreme_mall/repositories/order_repository.dart';
import 'package:supreme_mall/screens/checkout/checkout_screen.dart';

CatalogueProduct product({
  String id = 'p1',
  String name = 'Unga wa Dola 2kg',
  double price = 199,
  String business = 'Nyeri Fresh Mart',
}) {
  return CatalogueProduct(
    id: id,
    name: name,
    price: price,
    stockQuantity: 40,
    categoryId: 'groceries',
    categoryName: 'Groceries',
    departmentId: 'shopping',
    businessId: 'b1',
    businessName: business,
    businessArea: 'Nyeri Town',
  );
}

class FakeOrderRepository extends OrderRepository {
  FakeOrderRepository({this.fee = 100, this.failWith});

  final double fee;
  final String? failWith;
  int placed = 0;
  String? lastArea;
  String? lastNote;

  @override
  Future<double> deliveryFee() async => fee;

  @override
  Future<List<String>> place({required String area, String? note}) async {
    if (failWith != null) {
      throw OrderFailure(failWith!);
    }
    placed += 1;
    lastArea = area;
    lastNote = note;
    return <String>['order-1'];
  }

  @override
  Future<List<PlacedOrder>> history({int limit = 30}) async => const <PlacedOrder>[];
}

void main() {
  group('OrderStatus', () {
    test('maps the stored values and labels', () {
      expect(OrderStatus.fromValue('received'), OrderStatus.received);
      expect(OrderStatus.fromValue('on_the_way'), OrderStatus.onTheWay);
      expect(OrderStatus.onTheWay.label, 'On the way');
    });

    test('an unknown status reads as the first honest step', () {
      expect(OrderStatus.fromValue('refunded_pending'), OrderStatus.received);
      expect(OrderStatus.fromValue(null), OrderStatus.received);
    });

    test('walks the ladder, and cancelled sits outside it', () {
      expect(OrderStatus.received.step, 0);
      expect(OrderStatus.preparing.step, 1);
      expect(OrderStatus.onTheWay.step, 2);
      expect(OrderStatus.delivered.step, 3);
      expect(OrderStatus.cancelled.step, -1);
      expect(OrderStatus.cancelled.isCancelled, isTrue);
      expect(OrderStatus.delivered.isComplete, isTrue);
    });
  });

  group('PlacedOrder', () {
    Map<String, dynamic> row() => <String, dynamic>{
          'id': 'abcdef12-3456-7890-abcd-ef1234567890',
          'status': 'preparing',
          'delivery_area': 'Nyeri Town',
          'note': '  ',
          'subtotal_kes': '398.00',
          'delivery_fee_kes': 100,
          'total_kes': 498,
          'placed_at': '2026-12-10T16:40:00+00:00',
          'businesses': <String, dynamic>{'name': 'Nyeri Fresh Mart'},
          'order_items': <dynamic>[
            <String, dynamic>{
              'name': 'Unga wa Dola 2kg',
              'quantity': 2,
              'unit_price_kes': 199,
              'line_total_kes': 398,
            },
            <String, dynamic>{'name': '', 'quantity': 1},
          ],
        };

    test('reads amounts from the order, never recomputed', () {
      final PlacedOrder? order = PlacedOrder.tryFromMap(row());
      expect(order, isNotNull);
      expect(order!.subtotal, 398);
      expect(order.deliveryFee, 100);
      expect(order.total, 498);
      expect(order.businessName, 'Nyeri Fresh Mart');
      expect(order.status, OrderStatus.preparing);
      expect(order.reference, 'ABCDEF12');
    });

    test('counts items and drops nameless lines', () {
      final PlacedOrder order = PlacedOrder.tryFromMap(row())!;
      expect(order.items.length, 1);
      expect(order.itemCount, 2);
    });

    test('a blank note is no note', () {
      expect(PlacedOrder.tryFromMap(row())!.note, isNull);
    });

    test('a row without an id is skipped', () {
      expect(PlacedOrder.tryFromMap(<String, dynamic>{'id': ''}), isNull);
    });
  });

  group('CheckoutScreen', () {
    final Cart cart = Cart(<CartLine>[
      CartLine(id: 'l1', product: product(), quantity: 2),
    ]);

    testWidgets('shows the arithmetic the customer is agreeing to', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: CheckoutScreen(
            cart: cart,
            initialArea: 'Nyeri Town',
            repository: FakeOrderRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 2 × 199 = 398, one shop, delivery 100, total 498.
      expect(find.textContaining('KSh 398'), findsWidgets);
      expect(find.textContaining('KSh 100'), findsWidgets);
      expect(find.textContaining('Place order · KSh 498'), findsOneWidget);
      expect(find.text('Nyeri Town'), findsWidgets);
    });

    testWidgets('does not invent a fee when the settings row cannot be read', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: CheckoutScreen(
            cart: cart,
            repository: _BrokenFeeRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The subtotal is still shown, the fee is not presented as KSh 0, and the
      // order button refuses to open a total the server has not quoted.
      expect(find.textContaining('KSh 398'), findsWidgets);
      expect(find.textContaining('Could not confirm the delivery fee'), findsOneWidget);
    });
  });
}

/// Simulates `platform_settings` being unreadable (offline, or RLS misconfigured).
class _BrokenFeeRepository extends OrderRepository {
  const _BrokenFeeRepository();

  @override
  Future<double> deliveryFee() async => throw const OrderFailure('offline');

  @override
  Future<List<PlacedOrder>> history({int limit = 30}) async => const <PlacedOrder>[];
}
