import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cart.dart';
import '../models/catalogue.dart';
import '../services/supabase_bootstrap.dart';
import '../utils/auth_errors.dart';
import 'catalogue_repository.dart';

/// Thrown when a cart read or write fails in a way the UI must show.
class CartFailure implements Exception {
  const CartFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Every cart read and write goes through here.
///
/// The table is `public.cart_items`; RLS decides whose rows exist, so this class
/// never filters by customer itself. The database also refuses to add a product
/// that is inactive, out of stock, or sold by an unapproved merchant — the check
/// in the UI is a courtesy, not the guarantee.
class CartRepository {
  const CartRepository();

  SupabaseClient? get _client =>
      SupabaseBootstrap.isInitialized ? SupabaseBootstrap.client : null;

  static const String _select =
      'id, quantity, products(${CatalogueRepository.productSelectColumns})';

  /// The signed-in customer, or null when there is no session.
  String? get _uid => _client?.auth.currentUser?.id;

  Future<List<CartLine>> lines() async {
    final SupabaseClient? client = _client;
    final String? uid = _uid;
    if (client == null || uid == null) {
      return const <CartLine>[];
    }
    try {
      final List<Map<String, dynamic>> rows = await client
          .from('cart_items')
          .select(_select)
          .eq('customer_id', uid)
          .order('created_at');

      return rows
          .map(CartLine.tryFromMap)
          .whereType<CartLine>()
          .toList(growable: false);
    } on PostgrestException catch (error) {
      throw CartFailure(AuthErrorMapper.describe(pgCode: error.code, message: error.message));
    } catch (error) {
      throw CartFailure(AuthErrorMapper.describe(message: error.toString()));
    }
  }

  /// Adds [quantity] of [product], or tops up the quantity already there.
  ///
  /// Read-then-write rather than an upsert, because an upsert would replace a
  /// quantity of 3 with 1 when the customer taps add twice.
  Future<void> add(CatalogueProduct product, {int quantity = 1}) async {
    final SupabaseClient? client = _client;
    final String? uid = _uid;
    if (client == null || uid == null) {
      throw const CartFailure('Sign in to use the cart.');
    }
    final int step = quantity.clamp(1, 99).toInt();
    try {
      final Map<String, dynamic>? existing = await client
          .from('cart_items')
          .select('id, quantity')
          .eq('customer_id', uid)
          .eq('product_id', product.id)
          .maybeSingle();

      if (existing == null) {
        await client.from('cart_items').insert(<String, dynamic>{
          'customer_id': uid,
          'product_id': product.id,
          'quantity': step.clamp(1, product.stockQuantity.clamp(1, 99)).toInt(),
        });
        return;
      }

      final int current = (existing['quantity'] as num?)?.toInt() ?? 1;
      final int ceiling = product.stockQuantity <= 0 ? 99 : product.stockQuantity;
      final int next = (current + step).clamp(1, ceiling.clamp(1, 99)).toInt();
      if (next == current) {
        return;
      }
      await client
          .from('cart_items')
          .update(<String, dynamic>{'quantity': next}).eq('id', existing['id'] as String);
    } on PostgrestException catch (error) {
      throw CartFailure(AuthErrorMapper.describe(pgCode: error.code, message: error.message));
    } catch (error) {
      throw CartFailure(AuthErrorMapper.describe(message: error.toString()));
    }
  }

  Future<void> setQuantity(String lineId, int quantity) async {
    final SupabaseClient? client = _client;
    if (client == null) {
      throw const CartFailure('Sign in to use the cart.');
    }
    final int value = quantity.clamp(1, 99).toInt();
    try {
      await client
          .from('cart_items')
          .update(<String, dynamic>{'quantity': value}).eq('id', lineId);
    } on PostgrestException catch (error) {
      throw CartFailure(AuthErrorMapper.describe(pgCode: error.code, message: error.message));
    } catch (error) {
      throw CartFailure(AuthErrorMapper.describe(message: error.toString()));
    }
  }

  Future<void> remove(String lineId) async {
    final SupabaseClient? client = _client;
    if (client == null) {
      throw const CartFailure('Sign in to use the cart.');
    }
    try {
      await client.from('cart_items').delete().eq('id', lineId);
    } on PostgrestException catch (error) {
      throw CartFailure(AuthErrorMapper.describe(pgCode: error.code, message: error.message));
    } catch (error) {
      throw CartFailure(AuthErrorMapper.describe(message: error.toString()));
    }
  }

  Future<void> clear() async {
    final SupabaseClient? client = _client;
    final String? uid = _uid;
    if (client == null || uid == null) {
      return;
    }
    try {
      await client.from('cart_items').delete().eq('customer_id', uid);
    } on PostgrestException catch (error) {
      throw CartFailure(AuthErrorMapper.describe(pgCode: error.code, message: error.message));
    } catch (error) {
      throw CartFailure(AuthErrorMapper.describe(message: error.toString()));
    }
  }
}
