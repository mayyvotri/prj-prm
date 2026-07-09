import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../../domain/entities/restaurant.dart';
import '../../domain/entities/menu_item.dart';

class SupabaseRepositoryImpl {
  final supabase.SupabaseClient _client;

  SupabaseRepositoryImpl(this._client);

  // ============ RESTAURANTS ============
  
  Future<List<Restaurant>> getRestaurants() async {
    final response = await _client.from('restaurants').select();

    return (response as List).map((data) {
      return Restaurant(
        id: data['id'] ?? '',
      vendorId: data['vendor_id'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      address: null,
      imageUrl: data['image_url'],
      rating: (data['rating'] ?? 0).toDouble(),
      deliveryTime: data['delivery_time'] ?? '30-45 min',
      isActive: data['is_active'] ?? true,
      createdAt: DateTime.tryParse(data['created_at'] ?? '') ?? DateTime.now(),
      category: null,
      distance: null,
    );
  }).toList();
}

Future<Restaurant?> getRestaurant(String id) async {
  final response = await _client.from('restaurants').select().eq('id', id).maybeSingle();
  if (response == null) return null;
  
  return Restaurant(
    id: response['id'] ?? '',
    vendorId: response['vendor_id'] ?? '',
      name: response['name'] ?? '',
      description: response['description'] ?? '',
      address: null,
      imageUrl: response['image_url'],
      rating: (response['rating'] ?? 0).toDouble(),
      deliveryTime: response['delivery_time'] ?? '30-45 min',
      isActive: response['is_active'] ?? true,
      createdAt: DateTime.tryParse(response['created_at'] ?? '') ?? DateTime.now(),
      category: null,
      distance: null,
    );
  }

  // ============ MENU ITEMS (Products) ============
  
  Future<List<MenuItem>> getMenuItems(String restaurantId) async {
    final items = await _client.from('menu_items')
        .select()
        .eq('restaurant_id', restaurantId);

    if ((items as List).isEmpty) return [];

    return (items as List).map((item) {
      return MenuItem(
        id: item['id'] ?? '',
        restaurantId: restaurantId,
        name: item['name'] ?? '',
        description: item['description'] ?? '',
        price: (item['price'] ?? 0).toDouble(),
        imageUrl: item['image_url'],
        category: item['category'] ?? '',
        isAvailable: item['is_available'] ?? true,
        createdAt: DateTime.tryParse(item['created_at'] ?? '') ?? DateTime.now(),
        customizations: item['customizations'] != null 
            ? List<String>.from(item['customizations'] as List)
            : null,
        discountPrice: item['discount_price'] != null 
            ? (item['discount_price'] as num).toDouble() 
            : null,
      );
    }).toList();
  }

  Future<List<MenuItem>> getAllMenuItems() async {
    final items = await _client.from('menu_items').select();

    return (items as List).map((item) {
      return MenuItem(
        id: item['id'] ?? '',
        restaurantId: item['restaurant_id'] ?? '',
        name: item['name'] ?? '',
        description: item['description'] ?? '',
        price: (item['price'] ?? 0).toDouble(),
        imageUrl: item['image_url'],
        category: item['category'] ?? '',
        isAvailable: item['is_available'] ?? true,
        createdAt: DateTime.tryParse(item['created_at'] ?? '') ?? DateTime.now(),
        customizations: item['customizations'] != null 
            ? List<String>.from(item['customizations'] as List)
            : null,
        discountPrice: item['discount_price'] != null 
            ? (item['discount_price'] as num).toDouble() 
            : null,
      );
    }).toList();
  }

  // ============ CART OPERATIONS ============

  Future<List<Map<String, dynamic>>> getCartItems(String userId) async {
    final response = await _client.from('cart_items')
        .select()
        .eq('user_id', userId);
    return List<Map<String, dynamic>>.from(response as List);
  }

  Future<void> addToCart(String userId, String productId, int quantity) async {
    final existing = await _client.from('cart_items')
        .select()
        .eq('user_id', userId)
        .eq('product_id', productId)
        .maybeSingle();

    if (existing != null) {
      await _client.from('cart_items').update({
        'quantity': (existing['quantity'] as int) + quantity
      }).eq('user_id', userId).eq('product_id', productId);
    } else {
      await _client.from('cart_items').insert({
        'user_id': userId,
        'product_id': productId,
        'quantity': quantity
      });
    }
  }

  Future<void> updateCartItem(String userId, String productId, int quantity) async {
    if (quantity <= 0) {
      await removeFromCart(userId, productId);
    } else {
      await _client.from('cart_items')
          .update({'quantity': quantity})
          .eq('user_id', userId)
          .eq('product_id', productId);
    }
  }

  Future<void> removeFromCart(String userId, String productId) async {
    await _client.from('cart_items')
        .delete()
        .eq('user_id', userId)
        .eq('product_id', productId);
  }

  Future<void> clearCart(String userId) async {
    await _client.from('cart_items').delete().eq('user_id', userId);
  }

  // ============ NOTIFICATIONS ============

  Future<List<Map<String, dynamic>>> getNotifications(String userId) async {
    final response = await _client.from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response as List);
  }

  Future<void> createNotification({
    required String userId,
    required String title,
    required String message,
  }) async {
    await _client.from('notifications').insert({
      'user_id': userId,
      'title': title,
      'message': message,
      'is_read': false,
    });
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    await _client.from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);
  }
}
