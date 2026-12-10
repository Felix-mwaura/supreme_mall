import 'package:flutter_test/flutter_test.dart';
import 'package:supreme_mall/models/cart.dart';
import 'package:supreme_mall/models/catalogue.dart';
import 'package:supreme_mall/repositories/cart_repository.dart';
import 'package:supreme_mall/services/cart_service.dart';

CatalogueProduct product({
  String id = 'p1',
  String name = 'Unga wa Dola 2kg',
  double price = 199,
  int stock = 10,
  String business = 'Nyeri Fresh Mart',
}) {
  return CatalogueProduct(
    id: id,
    name: name,
    price: price,
    stockQuantity: stock,
    categoryId: 'groceries',
    categoryName: 'Groceries',
    departmentId: 'shopping',
    businessId: 'b1',
    businessName: business,
    businessArea: 'Nyeri Town',
  );
}

/// In-memory stand-in for `cart_items`, so the cart logic is tested without a
/// database. It mirrors the real repository's contract, not its SQL.
class FakeCartRepository extends CartRepository {
  FakeCartRepository();

  final Map<String, CartLine> store = <String, CartLine>{};
  bool failNext = false;

  @override
  Future<List<CartLine>> lines() async {
    if (failNext) {
      failNext = false;
      throw const CartFailure('Network unreachable');
    }
    return store.values.toList(growable: false);
  }

  @override
  Future<void> add(CatalogueProduct item, {int quantity = 1}) async {
    final CartLine? existing = store[item.id];
    store[item.id] = CartLine(
      id: existing?.id ?? 'line-${item.id}',
      product: item,
      quantity: (existing?.quantity ?? 0) + quantity,
    );
  }

  @override
  Future<void> setQuantity(String lineId, int quantity) async {
    for (final MapEntry<String, CartLine> entry in store.entries.toList()) {
      if (entry.value.id == lineId) {
        store[entry.key] = entry.value.withQuantity(quantity);
      }
    }
  }

  @override
  Future<void> remove(String lineId) async {
    store.removeWhere((String _, CartLine line) => line.id == lineId);
  }

  @override
  Future<void> clear() async => store.clear();
}

void main() {
  group('CartLine', () {
    test('is dropped when the joined product is missing', () {
      expect(CartLine.tryFromMap(<String, dynamic>{'id': 'line-1', 'quantity': 2}), isNull);
    });

    test('reads the quantity and the joined product', () {
      final CartLine? line = CartLine.tryFromMap(<String, dynamic>{
        'id': 'line-1',
        'quantity': 3,
        'products': <String, dynamic>{
          'id': 'p1',
          'name': 'Unga wa Dola 2kg',
          'price_kes': 199,
          'stock_quantity': 40,
          'business_id': 'b1',
          'businesses': <String, dynamic>{'name': 'Nyeri Fresh Mart', 'area': 'Nyeri Town'},
          'product_categories': <String, dynamic>{'name': 'Groceries', 'department_id': 'shopping'},
        },
      });

      expect(line, isNotNull);
      expect(line!.product.name, 'Unga wa Dola 2kg');
      expect(line.quantity, 3);
      expect(line.lineTotal, 597);
    });
  });

  group('Cart', () {
    final CartLine flour = CartLine(id: 'l1', product: product(), quantity: 2);
    final CartLine tomatoes = CartLine(
      id: 'l2',
      product: product(id: 'p2', name: 'Tomatoes', price: 120, business: 'Karatina Greens'),
      quantity: 3,
    );
    final Cart cart = Cart(<CartLine>[flour, tomatoes]);

    test('counts items, not lines', () {
      expect(cart.itemCount, 5);
      expect(cart.lines.length, 2);
    });

    test('subtotal is the sum of the lines, with no invented fees', () {
      expect(cart.subtotal, 2 * 199 + 3 * 120);
    });

    test('groups by merchant, because checkout is one order per shop', () {
      final Map<String, List<CartLine>> grouped = cart.byMerchant;
      expect(grouped.keys, <String>['Nyeri Fresh Mart', 'Karatina Greens']);
      expect(grouped['Karatina Greens']!.single.product.name, 'Tomatoes');
    });

    test('finds a line by product id', () {
      expect(cart.lineFor('p2')?.quantity, 3);
      expect(cart.lineFor('nope'), isNull);
    });

    test('empty cart is honestly empty', () {
      expect(Cart.empty.isEmpty, isTrue);
      expect(Cart.empty.itemCount, 0);
      expect(Cart.empty.subtotal, 0);
    });
  });

  group('CartService', () {
    test('adding the same product twice tops up the quantity', () async {
      final FakeCartRepository repository = FakeCartRepository();
      final CartService service = CartService(repository: repository);

      expect(await service.add(product()), isTrue);
      expect(await service.add(product()), isTrue);

      expect(service.itemCount, 2);
      expect(service.lines.single.quantity, 2);
      expect(service.subtotal, 398);
    });

    test('setting a quantity of zero removes the line', () async {
      final FakeCartRepository repository = FakeCartRepository();
      final CartService service = CartService(repository: repository);
      await service.add(product());

      await service.setQuantity(service.lines.single, 0);

      expect(service.lines, isEmpty);
      expect(service.itemCount, 0);
    });

    test('a failure is surfaced and leaves the cart untouched', () async {
      final FakeCartRepository repository = FakeCartRepository();
      final CartService service = CartService(repository: repository);

      repository.failNext = true;
      await service.load();

      expect(service.error, isNotNull);
      expect(service.lines, isEmpty);
    });

    test('reset drops the previous basket', () async {
      final FakeCartRepository repository = FakeCartRepository();
      final CartService service = CartService(repository: repository);
      await service.add(product());
      expect(service.itemCount, 1);

      service.reset();

      expect(service.itemCount, 0);
      expect(service.lines, isEmpty);
    });
  });
}
