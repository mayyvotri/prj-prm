import '../entities/restaurant.dart';
import '../entities/menu_item.dart';

abstract class RestaurantRepository {
  Future<List<Restaurant>> getRestaurants();
  Future<List<Restaurant>> searchRestaurants(String query);
  Future<List<Restaurant>> getRestaurantsByCategory(String category);
  Future<Restaurant?> getRestaurantById(String id);
  Future<List<MenuItem>> getMenuItems(String restaurantId);
  Future<List<MenuItem>> searchMenuItems(String query);
  Future<MenuItem?> getMenuItemById(String id);
  Future<List<String>> getCategories();
}
