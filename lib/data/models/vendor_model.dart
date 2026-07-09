import '../../domain/entities/vendor.dart';

class VendorModel extends Vendor {
  const VendorModel({
    required super.id,
    required super.userId,
    required super.businessName,
    super.description,
    super.address,
    super.phone,
    super.email,
    super.avatarUrl,
    super.isActive,
    super.isApproved,
    super.openingTime,
    super.closingTime,
    required super.createdAt,
    super.rating,
    super.totalOrders,
  });

  factory VendorModel.fromJson(Map<String, dynamic> json) {
    return VendorModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      businessName: json['business_name'] as String,
      description: json['description'] as String?,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      isApproved: json['is_approved'] == 1 || json['is_approved'] == true,
      openingTime: json['opening_time'] as String? ?? '10:00',
      closingTime: json['closing_time'] as String? ?? '22:00',
      createdAt: DateTime.parse(json['created_at'] as String),
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      totalOrders: json['total_orders'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'business_name': businessName,
      'description': description,
      'address': address,
      'phone': phone,
      'email': email,
      'avatar_url': avatarUrl,
      'is_active': isActive ? 1 : 0,
      'is_approved': isApproved ? 1 : 0,
      'opening_time': openingTime,
      'closing_time': closingTime,
      'created_at': createdAt.toIso8601String(),
      'rating': rating,
      'total_orders': totalOrders,
    };
  }

  factory VendorModel.fromEntity(Vendor vendor) {
    return VendorModel(
      id: vendor.id,
      userId: vendor.userId,
      businessName: vendor.businessName,
      description: vendor.description,
      address: vendor.address,
      phone: vendor.phone,
      email: vendor.email,
      avatarUrl: vendor.avatarUrl,
      isActive: vendor.isActive,
      isApproved: vendor.isApproved,
      openingTime: vendor.openingTime,
      closingTime: vendor.closingTime,
      createdAt: vendor.createdAt,
      rating: vendor.rating,
      totalOrders: vendor.totalOrders,
    );
  }
}
