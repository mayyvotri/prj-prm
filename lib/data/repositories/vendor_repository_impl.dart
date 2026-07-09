import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/vendor.dart';
import '../../domain/entities/restaurant.dart';
import '../../domain/entities/menu_item.dart';
import '../../domain/repositories/vendor_repository.dart';
import '../models/vendor_model.dart';
import '../models/restaurant_model.dart';
import '../models/menu_item_model.dart';

class VendorRepositoryImpl implements VendorRepository {
  final SupabaseClient _supabaseClient;
  final _uuid = const Uuid();

  VendorRepositoryImpl(this._supabaseClient);

  @override
  Future<Vendor?> getVendorByUserId(String userId) async {
    final response = await _supabaseClient
        .from('vendors')
        .select()
        .eq('user_id', userId)
        .maybeSingle();
    
    if (response == null) return null;
    return _vendorFromJson(response);
  }

  @override
  Future<Vendor?> getVendorByEmail(String email) async {
    final response = await _supabaseClient
        .from('vendors')
        .select()
        .eq('email', email)
        .maybeSingle();
    
    if (response == null) return null;
    return _vendorFromJson(response);
  }

  @override
  Future<Vendor> createVendor({
    required String userId,
    required String businessName,
    required String description,
    required String address,
    required String phone,
    required String email,
  }) async {
    final vendorId = _uuid.v4();
    
    final vendorData = {
      'id': vendorId,
      'user_id': userId,
      'business_name': businessName,
      'description': description,
      'address': address,
      'phone': phone,
      'email': email,
      'is_active': false,
      'is_approved': false,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };

    await _supabaseClient.from('vendors').insert(vendorData);
    
    final response = await _supabaseClient
        .from('vendors')
        .select()
        .eq('id', vendorId)
        .single();
    
    return _vendorFromJson(response);
  }

  @override
  Future<Vendor> updateVendor(Vendor vendor) async {
    final vendorData = {
      'business_name': vendor.businessName,
      'description': vendor.description,
      'address': vendor.address,
      'phone': vendor.phone,
      'email': vendor.email,
      'is_active': vendor.isActive,
      'is_approved': vendor.isApproved,
      'opening_time': vendor.openingTime,
      'closing_time': vendor.closingTime,
      'updated_at': DateTime.now().toIso8601String(),
    };

    await _supabaseClient
        .from('vendors')
        .update(vendorData)
        .eq('id', vendor.id);
    
    final response = await _supabaseClient
        .from('vendors')
        .select()
        .eq('id', vendor.id)
        .single();
    
    return _vendorFromJson(response);
  }

  @override
  Future<List<Vendor>> getAllVendors() async {
    final response = await _supabaseClient
        .from('vendors')
        .select()
        .order('created_at', ascending: false);
    
    return response.map((json) => _vendorFromJson(json)).toList();
  }

  @override
  Future<List<Vendor>> getPendingVendors() async {
    final response = await _supabaseClient
        .from('vendors')
        .select()
        .eq('is_approved', false)
        .order('created_at', ascending: false);
    
    return response.map((json) => _vendorFromJson(json)).toList();
  }

  @override
  Future<Vendor> approveVendor(String vendorId) async {
    await _supabaseClient
        .from('vendors')
        .update({
          'is_approved': true,
          'is_active': true,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', vendorId);
    
    final response = await _supabaseClient
        .from('vendors')
        .select()
        .eq('id', vendorId)
        .single();
    
    return _vendorFromJson(response);
  }

  @override
  Future<Vendor> rejectVendor(String vendorId) async {
    await _supabaseClient
        .from('vendors')
        .update({
          'is_approved': false,
          'is_active': false,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', vendorId);
    
    final response = await _supabaseClient
        .from('vendors')
        .select()
        .eq('id', vendorId)
        .single();
    
    return _vendorFromJson(response);
  }

  @override
  Future<Restaurant> createRestaurant({
    required String vendorId,
    required String name,
    required String description,
    required String address,
    required String category,
    String? imageUrl,
  }) async {
    final restaurantId = _uuid.v4();
    
    final restaurantData = {
      'id': restaurantId,
      'vendor_id': vendorId,
      'name': name,
      'description': description,
      'address': address,
      'category': category,
      'image_url': imageUrl,
      'is_active': true,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };

    await _supabaseClient.from('restaurants').insert(restaurantData);
    
    final response = await _supabaseClient
        .from('restaurants')
        .select()
        .eq('id', restaurantId)
        .single();
    
    return _restaurantFromJson(response);
  }

  @override
  Future<Restaurant> updateRestaurant(Restaurant restaurant) async {
    final restaurantData = {
      'name': restaurant.name,
      'description': restaurant.description,
      'address': restaurant.address,
      'category': restaurant.category,
      'image_url': restaurant.imageUrl,
      'is_active': restaurant.isActive,
      'updated_at': DateTime.now().toIso8601String(),
    };

    await _supabaseClient
        .from('restaurants')
        .update(restaurantData)
        .eq('id', restaurant.id);
    
    final response = await _supabaseClient
        .from('restaurants')
        .select()
        .eq('id', restaurant.id)
        .single();
    
    return _restaurantFromJson(response);
  }

  @override
  Future<MenuItem> createMenuItem({
    required String restaurantId,
    required String name,
    required String description,
    required double price,
    required String category,
    required List<String> customizations,
    String? imageUrl,
  }) async {
    final menuItemId = _uuid.v4();
    
    final menuItemData = {
      'id': menuItemId,
      'restaurant_id': restaurantId,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'customizations': customizations,
      'image_url': imageUrl,
      'is_available': true,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };

    await _supabaseClient.from('menu_items').insert(menuItemData);
    
    final response = await _supabaseClient
        .from('menu_items')
        .select()
        .eq('id', menuItemId)
        .single();
    
    return _menuItemFromJson(response);
  }

  @override
  Future<MenuItem> updateMenuItem(MenuItem menuItem) async {
    final menuItemData = {
      'name': menuItem.name,
      'description': menuItem.description,
      'price': menuItem.price,
      'category': menuItem.category,
      'customizations': menuItem.customizations,
      'image_url': menuItem.imageUrl,
      'is_available': menuItem.isAvailable,
      'discount_price': menuItem.discountPrice,
      'updated_at': DateTime.now().toIso8601String(),
    };

    await _supabaseClient
        .from('menu_items')
        .update(menuItemData)
        .eq('id', menuItem.id);
    
    final response = await _supabaseClient
        .from('menu_items')
        .select()
        .eq('id', menuItem.id)
        .single();
    
    return _menuItemFromJson(response);
  }

  @override
  Future<void> deleteMenuItem(String itemId) async {
    await _supabaseClient
        .from('menu_items')
        .delete()
        .eq('id', itemId);
  }

  @override
  Future<void> toggleMenuItemAvailability(String itemId) async {
    final response = await _supabaseClient
        .from('menu_items')
        .select('is_available')
        .eq('id', itemId)
        .maybeSingle();
    
    if (response != null) {
      final currentStatus = response['is_available'] as bool? ?? true;
      await _supabaseClient
          .from('menu_items')
          .update({
            'is_available': !currentStatus,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', itemId);
    }
  }

  Vendor _vendorFromJson(Map<String, dynamic> json) {
    return VendorModel(
      id: json['id'] as String,
      userId: json['user_id'] as String?,
      businessName: json['business_name'] as String,
      description: json['description'] as String?,
      address: json['address'] as String? ?? '',
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      isActive: json['is_active'] as bool? ?? false,
      isApproved: json['is_approved'] as bool? ?? false,
      openingTime: json['opening_time'] as String? ?? '09:00',
      closingTime: json['closing_time'] as String? ?? '21:00',
      createdAt: DateTime.parse(json['created_at'] as String),
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      totalOrders: json['total_orders'] as int? ?? 0,
    );
  }

  Restaurant _restaurantFromJson(Map<String, dynamic> json) {
    return RestaurantModel(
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
      category: json['category'] as String? ?? 'Other',
      distance: (json['distance'] as num?)?.toDouble(),
    );
  }

  MenuItem _menuItemFromJson(Map<String, dynamic> json) {
    List<String>? customizations;
    if (json['customizations'] != null) {
      customizations = List<String>.from(json['customizations'] as List);
    }
    
    return MenuItemModel(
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
