import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/review.dart';
import '../../domain/repositories/review_repository.dart';
import '../models/review_model.dart';

class ReviewRepositoryImpl implements ReviewRepository {
  final SupabaseClient _supabaseClient;
  final _uuid = const Uuid();

  ReviewRepositoryImpl(this._supabaseClient);

  @override
  Future<List<Review>> getRestaurantReviews(String restaurantId) async {
    final response = await _supabaseClient
        .from('reviews')
        .select()
        .eq('restaurant_id', restaurantId)
        .order('created_at', ascending: false);
    
    return response.map((json) => _reviewFromJson(json)).toList();
  }

  @override
  Future<Review> createReview({
    required String orderId,
    required String userId,
    required String userName,
    required String restaurantId,
    required int foodRating,
    required int serviceRating,
    String? comment,
    String? imageUrl,
  }) async {
    final reviewId = _uuid.v4();
    
    final reviewData = {
      'id': reviewId,
      'order_id': orderId,
      'user_id': userId,
      'user_name': userName,
      'restaurant_id': restaurantId,
      'food_rating': foodRating,
      'service_rating': serviceRating,
      'comment': comment,
      'created_at': DateTime.now().toIso8601String(),
    };

    await _supabaseClient.from('reviews').insert(reviewData);
    
    final response = await _supabaseClient
        .from('reviews')
        .select()
        .eq('id', reviewId)
        .single();
    
    return _reviewFromJson(response);
  }

  @override
  Future<double> getAverageRating(String restaurantId) async {
    final response = await _supabaseClient
        .from('reviews')
        .select('food_rating, service_rating')
        .eq('restaurant_id', restaurantId);
    
    if (response.isEmpty) return 0;

    double totalRating = 0;
    for (final review in response) {
      totalRating += (review['food_rating'] as int) + (review['service_rating'] as int);
    }

    return totalRating / (response.length * 2);
  }

  @override
  Future<bool> hasReviewedOrder(String orderId) async {
    final response = await _supabaseClient
        .from('reviews')
        .select('id')
        .eq('order_id', orderId)
        .maybeSingle();
    
    return response != null;
  }

  Review _reviewFromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as String,
      orderId: json['order_id'] as String?,
      userId: json['user_id'] as String?,
      userName: json['user_name'] as String? ?? '',
      restaurantId: json['restaurant_id'] as String?,
      foodRating: json['food_rating'] as int,
      serviceRating: json['service_rating'] as int,
      comment: json['comment'] as String?,
      imageUrl: json['image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
