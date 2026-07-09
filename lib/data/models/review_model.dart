import '../../domain/entities/review.dart';

class ReviewModel extends Review {
  const ReviewModel({
    required super.id,
    required super.orderId,
    required super.userId,
    required super.userName,
    required super.restaurantId,
    required super.foodRating,
    required super.serviceRating,
    super.comment,
    super.imageUrl,
    required super.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      userId: json['user_id'] as String,
      userName: json['user_name'] as String,
      restaurantId: json['restaurant_id'] as String,
      foodRating: json['food_rating'] as int,
      serviceRating: json['service_rating'] as int,
      comment: json['comment'] as String?,
      imageUrl: json['image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'user_id': userId,
      'user_name': userName,
      'restaurant_id': restaurantId,
      'food_rating': foodRating,
      'service_rating': serviceRating,
      'comment': comment,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ReviewModel.fromEntity(Review review) {
    return ReviewModel(
      id: review.id,
      orderId: review.orderId,
      userId: review.userId,
      userName: review.userName,
      restaurantId: review.restaurantId,
      foodRating: review.foodRating,
      serviceRating: review.serviceRating,
      comment: review.comment,
      imageUrl: review.imageUrl,
      createdAt: review.createdAt,
    );
  }
}
