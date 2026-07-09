import 'package:equatable/equatable.dart';

class Review extends Equatable {
  final String id;
  final String? orderId;
  final String? userId;
  final String userName;
  final String? restaurantId;
  final int foodRating;
  final int serviceRating;
  final String? comment;
  final String? imageUrl;
  final DateTime createdAt;

  const Review({
    required this.id,
    this.orderId,
    this.userId,
    required this.userName,
    this.restaurantId,
    required this.foodRating,
    required this.serviceRating,
    this.comment,
    this.imageUrl,
    required this.createdAt,
  });

  double get averageRating => (foodRating + serviceRating) / 2;

  Review copyWith({
    String? id,
    String? orderId,
    String? userId,
    String? userName,
    String? restaurantId,
    int? foodRating,
    int? serviceRating,
    String? comment,
    String? imageUrl,
    DateTime? createdAt,
  }) {
    return Review(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      restaurantId: restaurantId ?? this.restaurantId,
      foodRating: foodRating ?? this.foodRating,
      serviceRating: serviceRating ?? this.serviceRating,
      comment: comment ?? this.comment,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        orderId,
        userId,
        userName,
        restaurantId,
        foodRating,
        serviceRating,
        comment,
        imageUrl,
        createdAt,
      ];
}
