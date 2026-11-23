import 'package:postgres/postgres.dart';
import 'package:yumyum_backend/core/db/database_service.dart';
import 'package:yumyum_backend/features/catalog/domain/menu_category.dart';
import 'package:yumyum_backend/features/catalog/domain/menu_category_repository.dart';

/// PostgreSQL-backed [MenuCategoryRepository].
class PostgresMenuCategoryRepository implements MenuCategoryRepository {
  /// Constructs a [PostgresMenuCategoryRepository] over the given [database].
  const PostgresMenuCategoryRepository(this.database);

  /// The database whose connection this repository executes against.
  final DatabaseService database;

  @override
  Future<List<MenuCategory>> findByRestaurantId(int restaurantId) async {
    // Implementation for finding menu categories by restaurant ID
    final db = await database.connection;
    final result = await db.execute(
      Sql.named(
        'SELECT id, title_en, title_ru, title_uz FROM menu_categories '
        'WHERE restaurant_id = @restaurantId ORDER BY id',
      ),
      parameters: {'restaurantId': restaurantId},
    );
    return result
        .map((row) => MenuCategory.fromRow(row.toColumnMap()))
        .toList();
  }
}
