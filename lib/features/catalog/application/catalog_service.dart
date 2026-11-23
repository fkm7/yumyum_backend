import 'package:yumyum_backend/features/catalog/domain/category.dart';
import 'package:yumyum_backend/features/catalog/domain/category_repository.dart';
import 'package:yumyum_backend/features/catalog/domain/cuisine.dart';
import 'package:yumyum_backend/features/catalog/domain/cuisine_repository.dart';
import 'package:yumyum_backend/features/catalog/domain/menu_category.dart';
import 'package:yumyum_backend/features/catalog/domain/menu_category_repository.dart';
import 'package:yumyum_backend/features/catalog/domain/product.dart';
import 'package:yumyum_backend/features/catalog/domain/product_repository.dart';
import 'package:yumyum_backend/features/catalog/domain/restaurant.dart';
import 'package:yumyum_backend/features/catalog/domain/restaurant_repository.dart';

/// A service that provides read access to the catalog domain.
class CatalogService {
  /// Constructs a [CatalogService] with the given repositories.
  const CatalogService({
    required CategoryRepository categories,
    required CuisineRepository cuisines,
    required MenuCategoryRepository menuCategories,
    required ProductRepository products,
    required RestaurantRepository restaurants,
  })  : _categories = categories,
        _cuisines = cuisines,
        _menuCategories = menuCategories,
        _products = products,
        _restaurants = restaurants;

  final CategoryRepository _categories;
  final CuisineRepository _cuisines;
  final MenuCategoryRepository _menuCategories;
  final ProductRepository _products;
  final RestaurantRepository _restaurants;

  /// Returns every category, ordered by id.
  Future<List<Category>> getCategories() => _categories.findAll();

  /// Returns every cuisine, ordered by id.
  Future<List<Cuisine>> getCuisines() => _cuisines.findAll();

  /// Returns every menu category belonging to the given restaurant, ordered by id.
  Future<List<MenuCategory>> getMenuCategories(int restaurantId) =>
      _menuCategories.findByRestaurantId(restaurantId);

  /// Returns every product belonging to the given restaurant, ordered by id.
  Future<List<Product>> getProducts(int restaurantId) =>
      _products.findByRestaurant(restaurantId);

  /// Returns every restaurant, ordered by id.
  Future<List<Restaurant>> getRestaurants() => _restaurants.findAll();
}
