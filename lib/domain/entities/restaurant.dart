import 'package:equatable/equatable.dart';

class Restaurant extends Equatable {
  final String id;
  final String? vendorId;
  final String name;
  final String? description;
  final String? address;
  final String? imageUrl;
  final double rating;
  final String deliveryTime;
  final bool isActive;
  final DateTime createdAt;
  final String? category;
  final double? distance;

  const Restaurant({
    required this.id,
    this.vendorId,
    required this.name,
    this.description,
    this.address,
    this.imageUrl,
    this.rating = 0,
    this.deliveryTime = '30-45 min',
    this.isActive = true,
    required this.createdAt,
    this.category,
    this.distance,
  });

  Restaurant copyWith({
    String? id,
    String? vendorId,
    String? name,
    String? description,
    String? address,
    String? imageUrl,
    double? rating,
    String? deliveryTime,
    bool? isActive,
    DateTime? createdAt,
    String? category,
    double? distance,
  }) {
    return Restaurant(
      id: id ?? this.id,
      vendorId: vendorId ?? this.vendorId,
      name: name ?? this.name,
      description: description ?? this.description,
      address: address ?? this.address,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      deliveryTime: deliveryTime ?? this.deliveryTime,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      category: category ?? this.category,
      distance: distance ?? this.distance,
    );
  }

  @override
  List<Object?> get props => [
        id,
        vendorId,
        name,
        description,
        address,
        imageUrl,
        rating,
        deliveryTime,
        isActive,
        createdAt,
        category,
        distance,
      ];
}
