import 'package:postgres/postgres.dart';
import 'package:yumyum_backend/core/db/database_service.dart';
import 'package:yumyum_backend/features/offers/domain/offer.dart';
import 'package:yumyum_backend/features/offers/domain/offer_repository.dart';

const _columns = '''
  id, promo_code, title_en, title_ru, title_uz, description_en,
  description_ru, description_uz, image, discount_type, discount_value,
  min_order_amount, max_discount, restaurant_id, starts_at, expires_at,
  usage_limit, per_user_limit, is_active
''';

/// PostgreSQL-backed [OfferRepository].
class PostgresOfferRepository implements OfferRepository {
  /// Constructs a [PostgresOfferRepository] over the given [database].
  const PostgresOfferRepository(this.database);

  /// The database whose connection this repository executes against.
  final DatabaseService database;

  @override
  Future<List<Offer>> findLive(DateTime now) async {
    final db = await database.connection;
    final result = await db.execute(
      Sql.named(
        'SELECT $_columns FROM offers WHERE is_active '
        'AND (starts_at IS NULL OR starts_at <= @now) '
        'AND (expires_at IS NULL OR expires_at > @now) '
        'ORDER BY expires_at NULLS LAST, id',
      ),
      parameters: {'now': now},
    );
    return result.map((row) => Offer.fromRow(row.toColumnMap())).toList();
  }

  @override
  Future<Offer?> findByPromoCode(String promoCode) async {
    final db = await database.connection;
    final result = await db.execute(
      Sql.named('SELECT $_columns FROM offers WHERE promo_code = @code'),
      parameters: {'code': promoCode},
    );
    if (result.isEmpty) return null;
    return Offer.fromRow(result.first.toColumnMap());
  }

  @override
  Future<OfferUsage> usage(String promoCode, String userId) async {
    final db = await database.connection;
    final result = await db.execute(
      Sql.named(
        'SELECT count(*)::int AS total, '
        'count(*) FILTER (WHERE user_id = @user_id)::int AS by_user '
        'FROM orders WHERE promo_code = @code',
      ),
      parameters: {'code': promoCode, 'user_id': userId},
    );
    final row = result.first.toColumnMap();
    return (total: row['total'] as int, byUser: row['by_user'] as int);
  }
}
