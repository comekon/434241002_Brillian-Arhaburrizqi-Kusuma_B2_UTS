import '../entities/notification.dart';

abstract class NotificationRepository {
  Future<List<TicketNotification>> getNotifications(String userId);
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead(String userId);
  Future<int> getUnreadCount(String userId);
  Future<TicketNotification> createNotification(TicketNotification notification);
}
