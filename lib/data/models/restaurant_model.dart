import '../../domain/entities/restaurant.dart';

class RestaurantModel extends Restaurant {
  const RestaurantModel({
    required super.id,
    required super.vendorId,
    required super.name,
    super.description,
    super.address,
    super.imageUrl,
    super.rating,
    super.deliveryTime,
    super.isActive,
    required super.createdAt,
    super.category,
    super.distance,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: json['id'] as String,
      vendorId: json['vendor_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      address: json['address'] as String?,
      imageUrl: json['image_url'] as String?,
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : 0,
      deliveryTime: json['delivery_time'] as String? ?? '30-45 min',
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      createdAt: DateTime.parse(json['created_at'] as String),
      category: json['category'] as String?,
      distance: json['distance'] != null ? (json['distance'] as num).toDouble() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vendor_id': vendorId,
      'name': name,
      'description': description,
      'address': address,
      'image_url': imageUrl,
      'rating': rating,
      'delivery_time': deliveryTime,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'category': category,
      'distance': distance,
    };
  }

  factory RestaurantModel.fromEntity(Restaurant restaurant) {
    return RestaurantModel(
      id: restaurant.id,
      vendorId: restaurant.vendorId,
      name: restaurant.name,
      description: restaurant.description,
      address: restaurant.address,
      imageUrl: restaurant.imageUrl,
      rating: restaurant.rating,
      deliveryTime: restaurant.deliveryTime,
      isActive: restaurant.isActive,
      createdAt: restaurant.createdAt,
      category: restaurant.category,
      distance: restaurant.distance,
    );
  }
}
