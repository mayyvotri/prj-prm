import '../entities/notification.dart';

abstract class NotificationRepository {
  Future<List<AppNotification>> getUserNotifications(String? userId);
  Future<AppNotification> createNotification({
    required String userId,
    required String title,
    required String message,
    required NotificationType type,
    String? orderId,
    String? imageUrl,
  });
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead(String userId);
  Future<void> deleteNotification(String notificationId);
  Future<int> getUnreadCount(String? userId);
}
