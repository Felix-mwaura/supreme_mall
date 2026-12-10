import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/order.dart';
import '../services/supabase_bootstrap.dart';
import '../utils/auth_errors.dart';

/// Thrown when a checkout or order read fails in a way the UI must show.
///
/// The message is written to be shown to a customer: the database raises plain
/// sentences ("Only 2 left of Tomatoes") and they are passed through unchanged.
class OrderFailure implements Exception {
  const OrderFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Everything that reads or writes orders.
///
/// Placing an order is a single call to `public.place_order`, which validates
/// stock, snapshots prices, decrements stock and empties the cart in one
/// transaction. The app never inserts into `orders` or `order_items`, and RLS
/// gives it no way to.
class OrderRepository {
  const OrderRepository();

  SupabaseClient? get _client =>
      SupabaseBootstrap.isInitialized ? SupabaseBootstrap.client : null;

  static const String _select =
      'id, status, delivery_area, note, subtotal_kes, delivery_fee_kes, total_kes, '
      'placed_at, businesses(name), order_items(name, quantity, unit_price_kes, line_total_kes)';

  /// The current delivery fee, read from `platform_settings` so the app never
  /// hard-codes a price the platform has not agreed.
  Future<double> deliveryFee() async {
    final SupabaseClient? client = _client;
    if (client == null) {
      return 0;
    }
    try {
      final Map<String, dynamic>? row = await client
          .from('platform_settings')
          .select('delivery_fee_kes')
          .eq('id', 'default')
          .maybeSingle();
      final Object? fee = row?['delivery_fee_kes'];
      if (fee is num) {
        return fee.toDouble();
      }
      return double.tryParse('${fee ?? ''}') ?? 0;
    } on PostgrestException catch (error) {
      throw OrderFailure(AuthErrorMapper.describe(pgCode: error.code, message: error.message));
    } catch (error) {
      throw OrderFailure(AuthErrorMapper.describe(message: error.toString()));
    }
  }

  /// This customer's orders, newest first.
  Future<List<PlacedOrder>> history({int limit = 30}) async {
    final SupabaseClient? client = _client;
    if (client == null) {
      return const <PlacedOrder>[];
    }
    try {
      final List<Map<String, dynamic>> rows = await client
          .from('orders')
          .select(_select)
          .order('placed_at', ascending: false)
          .limit(limit);

      return rows
          .map(PlacedOrder.tryFromMap)
          .whereType<PlacedOrder>()
          .toList(growable: false);
    } on PostgrestException catch (error) {
      throw OrderFailure(AuthErrorMapper.describe(pgCode: error.code, message: error.message));
    } catch (error) {
      throw OrderFailure(AuthErrorMapper.describe(message: error.toString()));
    }
  }

  /// Places one order per merchant in the cart. Returns the new order ids.
  Future<List<String>> place({
    required String area,
    String? note,
  }) async {
    final SupabaseClient? client = _client;
    if (client == null) {
      throw const OrderFailure('Orders need a connection to Supreme Mall.');
    }
    try {
      final dynamic result = await client.rpc(
        'place_order',
        params: <String, dynamic>{
          'p_area': area.trim(),
          'p_note': (note ?? '').trim(),
        },
      );

      if (result is List) {
        return result.map((dynamic id) => '$id').toList(growable: false);
      }
      if (result is String && result.isNotEmpty) {
        return <String>[result];
      }
      return const <String>[];
    } on PostgrestException catch (error) {
      // `place_order` raises plain sentences; show them rather than a code.
      final String message = error.message.trim();
      throw OrderFailure(message.isEmpty ? 'Could not place your order.' : message);
    } catch (error) {
      throw OrderFailure(AuthErrorMapper.describe(message: error.toString()));
    }
  }
}
