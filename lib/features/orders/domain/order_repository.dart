import 'package:yumyum_backend/features/orders/domain/order.dart';

/// Read and write access to the `orders` table.
abstract class OrderRepository {
  /// Returns the orders placed by the given user, newest first.
  Future<List<Order>> findByUser(String userId);

  /// Returns the order with the given id, or null when absent.
  ///
  /// Ownership is not checked here; the caller compares [Order.userId].
  Future<Order?> findById(String id);

  /// Persists [order] and returns it.
  Future<Order> create(Order order);

  /// Persists [order], which redeems the offer with [Order.promoCode], and
  /// returns it.
  ///
  /// The offer's usage limits are re-checked atomically with the insert, so
  /// two concurrent orders cannot both take its last redemption. Returns
  /// null, saving nothing, when the offer is gone, switched off, or its total
  /// or per-user limit has been reached by the time the order is written.
  Future<Order?> createRedeemingOffer(Order order);
}
