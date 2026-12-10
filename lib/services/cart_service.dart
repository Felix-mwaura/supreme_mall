import 'package:flutter/foundation.dart';

import '../models/cart.dart';
import '../models/catalogue.dart';
import '../repositories/cart_repository.dart';

/// The cart, as one object the whole app can listen to.
///
/// A [ChangeNotifier] rather than a state-management package: the brief bans new
/// dependencies, and a cart is a list plus three verbs. Widgets wrap the parts
/// that show a count or a total in [ListenableBuilder] and nothing else rebuilds.
///
/// The singleton exists because the product page is pushed onto the root
/// navigator, outside the customer shell's widget tree; an [InheritedWidget]
/// scoped to the shell would not reach it.
class CartService extends ChangeNotifier {
  CartService({CartRepository repository = const CartRepository()})
      : _repository = repository;

  static final CartService instance = CartService();

  final CartRepository _repository;

  List<CartLine> _lines = const <CartLine>[];
  bool _loading = false;
  String? _error;

  Cart get cart => Cart(_lines);
  List<CartLine> get lines => _lines;
  bool get loading => _loading;
  String? get error => _error;
  int get itemCount => cart.itemCount;
  double get subtotal => cart.subtotal;

  /// Reads the signed-in customer's cart. Silent no-op signed out or without
  /// Supabase: the cart is simply empty, which is the truth in both cases.
  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _lines = await _repository.lines();
    } on CartFailure catch (failure) {
      _error = failure.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Adds a product and returns true when the cart changed.
  Future<bool> add(CatalogueProduct product, {int quantity = 1}) async {
    try {
      await _repository.add(product, quantity: quantity);
      _lines = await _repository.lines();
      _error = null;
      notifyListeners();
      return true;
    } on CartFailure catch (failure) {
      _error = failure.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> setQuantity(CartLine line, int quantity) async {
    if (quantity < 1) {
      return remove(line);
    }
    try {
      await _repository.setQuantity(line.id, quantity);
      _lines = await _repository.lines();
      _error = null;
      notifyListeners();
      return true;
    } on CartFailure catch (failure) {
      _error = failure.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> remove(CartLine line) async {
    try {
      await _repository.remove(line.id);
      _lines = await _repository.lines();
      _error = null;
      notifyListeners();
      return true;
    } on CartFailure catch (failure) {
      _error = failure.message;
      notifyListeners();
      return false;
    }
  }

  Future<void> clear() async {
    try {
      await _repository.clear();
      _lines = const <CartLine>[];
      _error = null;
    } on CartFailure catch (failure) {
      _error = failure.message;
    }
    notifyListeners();
  }

  /// Drops local state without touching the database — used on sign-out, where
  /// the next customer must never see the previous one's basket.
  void reset() {
    _lines = const <CartLine>[];
    _error = null;
    _loading = false;
    notifyListeners();
  }
}
