import '../../domain/entities/menu_item.dart';

class MenuItemModel extends MenuItem {
  const MenuItemModel({
    required super.id,
    required super.restaurantId,
    required super.name,
    super.description,
    required super.price,
    super.imageUrl,
    required super.category,
    super.isAvailable,
    required super.createdAt,
    super.customizations,
    super.discountPrice,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: json['id'] as String,
      restaurantId: json['restaurant_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['image_url'] as String?,
      category: json['category'] as String,
      isAvailable: json['is_available'] == 1 || json['is_available'] == true,
      createdAt: DateTime.parse(json['created_at'] as String),
      customizations: json['customizations'] != null
          ? List<String>.from(json['customizations'] as List)
          : null,
      discountPrice: json['discount_price'] != null
          ? (json['discount_price'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurant_id': restaurantId,
      'name': name,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'category': category,
      'is_available': isAvailable ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'customizations': customizations,
      'discount_price': discountPrice,
    };
  }

  factory MenuItemModel.fromEntity(MenuItem menuItem) {
    return MenuItemModel(
      id: menuItem.id,
      restaurantId: menuItem.restaurantId,
      name: menuItem.name,
      description: menuItem.description,
      price: menuItem.price,
      imageUrl: menuItem.imageUrl,
      category: menuItem.category,
      isAvailable: menuItem.isAvailable,
      createdAt: menuItem.createdAt,
      customizations: menuItem.customizations,
      discountPrice: menuItem.discountPrice,
    );
  }
}
