import 'package:yumyum_backend/features/catalog/domain/menu_category.dart';

/// Read access to the `menu_categories` table.
/// ignore: one_member_abstracts
abstract class MenuCategoryRepository {
  /// Returns every menu category for a given restaurant, ordered by id.
  Future<List<MenuCategory>> findByRestaurantId(int restaurantId);
}
