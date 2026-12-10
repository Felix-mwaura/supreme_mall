import 'catalogue.dart';

/// One row of `public.cart_items`, joined to the product it points at.
///
/// The price is never copied into the cart: it is read from the live product
/// row every time, so a merchant's price change is reflected before checkout
/// rather than honoured from a stale snapshot.
class CartLine {
  const CartLine({
    required this.id,
    required this.product,
    required this.quantity,
  });

  final String id;
  final CatalogueProduct product;
  final int quantity;

  double get lineTotal => product.price * quantity;

  CartLine withQuantity(int value) =>
      CartLine(id: id, product: product, quantity: value);

  /// Null when the joined product is missing — a cart line without a product
  /// cannot be priced and must not be rendered as a zero-shilling row.
  static CartLine? tryFromMap(Map<String, dynamic> map) {
    final Object? product = map['products'];
    if (product is! Map<String, dynamic>) {
      return null;
    }
    final String id = (map['id'] as String?) ?? '';
    if (id.isEmpty) {
      return null;
    }
    return CartLine(
      id: id,
      product: CatalogueProduct.fromMap(product),
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}

/// The cart as the UI needs it: lines, a count, a subtotal, and nothing else.
///
/// There is deliberately no discount, delivery fee or total: those belong to
/// checkout, where the platform's rules decide them. A subtotal that quietly
/// grew into a "total" would be a promise nobody has made yet.
class Cart {
  const Cart(this.lines);

  static const Cart empty = Cart(<CartLine>[]);

  final List<CartLine> lines;

  bool get isEmpty => lines.isEmpty;

  /// Total number of items, not lines — the badge counts what you would carry.
  int get itemCount =>
      lines.fold<int>(0, (int sum, CartLine line) => sum + line.quantity);

  double get subtotal =>
      lines.fold<double>(0, (double sum, CartLine line) => sum + line.lineTotal);

  /// Lines grouped by merchant, in the order the merchants first appear.
  ///
  /// Checkout will create one order per merchant, so the cart already shows the
  /// split the customer will meet at that point.
  Map<String, List<CartLine>> get byMerchant {
    final Map<String, List<CartLine>> grouped = <String, List<CartLine>>{};
    for (final CartLine line in lines) {
      final String name = line.product.businessName;
      grouped.putIfAbsent(name, () => <CartLine>[]).add(line);
    }
    return grouped;
  }

  /// True when the cart already holds stock of this product.
  CartLine? lineFor(String productId) {
    for (final CartLine line in lines) {
      if (line.product.id == productId) {
        return line;
      }
    }
    return null;
  }
}
