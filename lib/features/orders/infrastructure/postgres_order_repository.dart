import 'dart:convert';

import 'package:postgres/postgres.dart';
import 'package:yumyum_backend/core/db/database_service.dart';
import 'package:yumyum_backend/features/orders/domain/order.dart';
import 'package:yumyum_backend/features/orders/domain/order_repository.dart';

const _columns = '''
  id, user_id, cost, status, order_time, restaurant_info, products,
  address_id, delivery_address, courier, payment_method_id, payment_detail,
  subtotal, discount, promo_code
''';

/// PostgreSQL-backed [OrderRepository].
class PostgresOrderRepository implements OrderRepository {
  /// Constructs a [PostgresOrderRepository] over the given [database].
  const PostgresOrderRepository(this.database);

  /// The database whose connection this repository executes against.
  final DatabaseService database;

  @override
  Future<List<Order>> findByUser(String userId) async {
    final db = await database.connection;
    final result = await db.execute(
      Sql.named(
        'SELECT $_columns FROM orders WHERE user_id = @user_id '
        'ORDER BY order_time DESC',
      ),
      parameters: {'user_id': userId},
    );
    return result.map((row) => Order.fromMap(row.toColumnMap())).toList();
  }

  @override
  Future<Order?> findById(String id) async {
    final db = await database.connection;
    final result = await db.execute(
      Sql.named('SELECT $_columns FROM orders WHERE id = @id'),
      parameters: {'id': id},
    );
    if (result.isEmpty) return null;
    return Order.fromMap(result.first.toColumnMap());
  }

  @override
  Future<Order> create(Order order) async {
    final db = await database.connection;
    await _insert(db, order);
    return order;
  }

  @override
  Future<Order?> createRedeemingOffer(Order order) async {
    final code = order.promoCode;
    if (code == null) {
      throw ArgumentError.value(order.id, 'order', 'carries no promo code');
    }
    final db = await database.connection;
    return db.runTx((tx) async {
      // The row lock serialises every order redeeming this offer, so the
      // counts read below cannot change before this transaction commits.
      final offer = await tx.execute(
        Sql.named(
          'SELECT usage_limit, per_user_limit FROM offers '
          'WHERE promo_code = @code AND is_active FOR UPDATE',
        ),
        parameters: {'code': code},
      );
      if (offer.isEmpty) return null;
      final limits = offer.first.toColumnMap();

      final used = await tx.execute(
        Sql.named(
          'SELECT count(*)::int AS total, '
          'count(*) FILTER (WHERE user_id = @user_id)::int AS by_user '
          'FROM orders WHERE promo_code = @code',
        ),
        parameters: {'code': code, 'user_id': order.userId},
      );
      final counts = used.first.toColumnMap();

      final usageLimit = limits['usage_limit'] as int?;
      final perUserLimit = limits['per_user_limit'] as int?;
      if (usageLimit != null && (counts['total'] as int) >= usageLimit) {
        return null;
      }
      if (perUserLimit != null && (counts['by_user'] as int) >= perUserLimit) {
        return null;
      }

      await _insert(tx, order);
      return order;
    });
  }

  Future<void> _insert(Session session, Order order) async {
    await session.execute(
      Sql.named('''
        INSERT INTO orders
          (id, user_id, cost, status, order_time, restaurant_info, products,
           address_id, delivery_address, courier, payment_method_id,
           payment_detail, subtotal, discount, promo_code)
        VALUES
          (@id, @user_id, @cost, @status, @order_time, @restaurant_info::jsonb,
           @products::jsonb, @address_id, @delivery_address::jsonb, NULL,
           @payment_method_id, @payment_detail::jsonb, @subtotal, @discount,
           @promo_code)
      '''),
      parameters: {
        'id': order.id,
        'user_id': order.userId,
        'cost': order.cost,
        'status': order.status,
        'order_time': order.orderTime,
        'restaurant_info': jsonEncode(order.restaurantInfo),
        'products': jsonEncode(
          order.products.map((p) => p.toJson()).toList(),
        ),
        'address_id': order.addressId,
        'delivery_address': order.deliveryAddress == null
            ? null
            : jsonEncode(order.deliveryAddress),
        'payment_method_id': order.paymentMethodId,
        'payment_detail': order.paymentDetail == null
            ? null
            : jsonEncode(order.paymentDetail),
        'subtotal': order.subtotal,
        'discount': order.discount,
        'promo_code': order.promoCode,
      },
    );
  }
}
