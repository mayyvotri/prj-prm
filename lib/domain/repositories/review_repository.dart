import '../entities/review.dart';

abstract class ReviewRepository {
  Future<List<Review>> getRestaurantReviews(String restaurantId);
  Future<Review> createReview({
    required String orderId,
    required String userId,
    required String userName,
    required String restaurantId,
    required int foodRating,
    required int serviceRating,
    String? comment,
    String? imageUrl,
  });
  Future<double> getAverageRating(String restaurantId);
  Future<bool> hasReviewedOrder(String orderId);
}
