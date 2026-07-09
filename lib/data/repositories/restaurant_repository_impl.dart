import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/restaurant.dart';
import '../../domain/entities/menu_item.dart';
import '../../domain/repositories/restaurant_repository.dart';

class RestaurantRepositoryImpl implements RestaurantRepository {
  final SupabaseClient _supabaseClient;

  RestaurantRepositoryImpl(this._supabaseClient);

  @override
  Future<List<Restaurant>> getRestaurants() async {
    final response = await _supabaseClient
        .from('restaurants')
        .select()
        .eq('is_active', true)
        .order('rating', ascending: false);
    
    return response.map((json) => _restaurantFromJson(json)).toList();
  }

  @override
  Future<List<Restaurant>> searchRestaurants(String query) async {
    final response = await _supabaseClient
        .from('restaurants')
        .select()
        .eq('is_active', true)
        .or('name.ilike.%$query%,description.ilike.%$query%,category.ilike.%$query%');
    
    return response.map((json) => _restaurantFromJson(json)).toList();
  }

  @override
  Future<List<Restaurant>> getRestaurantsByCategory(String category) async {
    if (category == 'All') {
      return getRestaurants();
    }
    
    final response = await _supabaseClient
        .from('restaurants')
        .select()
        .eq('is_active', true)
        .eq('category', category)
        .order('rating', ascending: false);
    
    return response.map((json) => _restaurantFromJson(json)).toList();
  }

  @override
  Future<Restaurant?> getRestaurantById(String id) async {
    final response = await _supabaseClient
        .from('restaurants')
        .select()
        .eq('id', id)
        .maybeSingle();
    
    if (response == null) return null;
    return _restaurantFromJson(response);
  }

  @override
  Future<List<MenuItem>> getMenuItems(String restaurantId) async {
    final response = await _supabaseClient
        .from('menu_items')
        .select()
        .eq('restaurant_id', restaurantId)
        .eq('is_available', true);
    
    return response.map((json) => _menuItemFromJson(json)).toList();
  }

  @override
  Future<List<MenuItem>> searchMenuItems(String query) async {
    final response = await _supabaseClient
        .from('menu_items')
        .select()
        .eq('is_available', true)
        .or('name.ilike.%$query%,description.ilike.%$query%,category.ilike.%$query%');
    
    return response.map((json) => _menuItemFromJson(json)).toList();
  }

  @override
  Future<MenuItem?> getMenuItemById(String id) async {
    final response = await _supabaseClient
        .from('menu_items')
        .select()
        .eq('id', id)
        .maybeSingle();
    
    if (response == null) return null;
    return _menuItemFromJson(response);
  }

  @override
  Future<List<String>> getCategories() async {
    final response = await _supabaseClient
        .from('restaurants')
        .select('category')
        .eq('is_active', true);
    
    final categories = response
        .map((r) => r['category'] as String?)
        .where((c) => c != null)
        .cast<String>()
        .toSet()
        .toList();
    
    categories.sort();
    return ['All', ...categories];
  }

  Restaurant _restaurantFromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'] as String,
      vendorId: json['vendor_id'] as String?,
      name: json['name'] as String,
      description: json['description'] as String?,
      address: json['address'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      deliveryTime: json['delivery_time'] as String? ?? '30-45 min',
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      category: json['category'] as String?,
      distance: (json['distance'] as num?)?.toDouble(),
    );
  }

  MenuItem _menuItemFromJson(Map<String, dynamic> json) {
    List<String>? customizations;
    if (json['customizations'] != null) {
      customizations = List<String>.from(json['customizations'] as List);
    }
    
    return MenuItem(
      id: json['id'] as String,
      restaurantId: json['restaurant_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['image_url'] as String?,
      category: json['category'] as String? ?? 'Other',
      isAvailable: json['is_available'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      customizations: customizations,
      discountPrice: (json['discount_price'] as num?)?.toDouble(),
    );
  }
}
