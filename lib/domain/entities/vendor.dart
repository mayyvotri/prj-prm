import 'package:equatable/equatable.dart';

class Vendor extends Equatable {
  final String id;
  final String? userId;
  final String businessName;
  final String? description;
  final String? address;
  final String? phone;
  final String? email;
  final String? avatarUrl;
  final bool isActive;
  final bool isApproved;
  final String openingTime;
  final String closingTime;
  final DateTime createdAt;
  final double? rating;
  final int? totalOrders;

  const Vendor({
    required this.id,
    this.userId,
    required this.businessName,
    this.description,
    this.address,
    this.phone,
    this.email,
    this.avatarUrl,
    this.isActive = false,
    this.isApproved = false,
    this.openingTime = '10:00',
    this.closingTime = '22:00',
    required this.createdAt,
    this.rating,
    this.totalOrders,
  });

  Vendor copyWith({
    String? id,
    String? userId,
    String? businessName,
    String? description,
    String? address,
    String? phone,
    String? email,
    String? avatarUrl,
    bool? isActive,
    bool? isApproved,
    String? openingTime,
    String? closingTime,
    DateTime? createdAt,
    double? rating,
    int? totalOrders,
  }) {
    return Vendor(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      businessName: businessName ?? this.businessName,
      description: description ?? this.description,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isActive: isActive ?? this.isActive,
      isApproved: isApproved ?? this.isApproved,
      openingTime: openingTime ?? this.openingTime,
      closingTime: closingTime ?? this.closingTime,
      createdAt: createdAt ?? this.createdAt,
      rating: rating ?? this.rating,
      totalOrders: totalOrders ?? this.totalOrders,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        businessName,
        description,
        address,
        phone,
        email,
        avatarUrl,
        isActive,
        isApproved,
        openingTime,
        closingTime,
        createdAt,
        rating,
        totalOrders,
      ];
}
