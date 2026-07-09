import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../models/notification_model.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final SupabaseClient _supabaseClient;

  NotificationRepositoryImpl(this._supabaseClient);

  @override
  Future<List<AppNotification>> getUserNotifications(String? userId) async {
    if (userId == null) return [];
    
    final response = await _supabaseClient
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    
    return response.map((json) => _notificationFromJson(json)).toList();
  }

  @override
  Future<AppNotification> createNotification({
    required String userId,
    required String title,
    required String message,
    required NotificationType type,
    String? orderId,
    String? imageUrl,
  }) async {
    final notificationData = {
      'user_id': userId,
      'title': title,
      'message': message,
      'type': type.name,
      'is_read': false,
      'created_at': DateTime.now().toIso8601String(),
      'order_id': orderId,
      'image_url': imageUrl,
    };

    final response = await _supabaseClient
        .from('notifications')
        .insert(notificationData)
        .select()
        .single();
    
    return _notificationFromJson(response);
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await _supabaseClient
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    await _supabaseClient
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', userId)
        .eq('is_read', false);
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    await _supabaseClient
        .from('notifications')
        .delete()
        .eq('id', notificationId);
  }

  @override
  Future<int> getUnreadCount(String? userId) async {
    if (userId == null) return 0;
    
    final response = await _supabaseClient
        .from('notifications')
        .select('id')
        .eq('user_id', userId)
        .eq('is_read', false);
    
    return response.length;
  }

  AppNotification _notificationFromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      type: NotificationType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => NotificationType.order,
      ),
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      orderId: json['order_id'] as String?,
      imageUrl: json['image_url'] as String?,
    );
  }
}
