import '../../domain/entities/notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../mock/mock_data.dart';

class MockNotificationRepository implements NotificationRepository {
  @override
  Future<List<TicketNotification>> getNotifications(String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return MockData.notifications
        .where((n) => n.userId == userId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final index = MockData.notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      MockData.notifications[index] = MockData.notifications[index].copyWith(isRead: true);
    }
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    for (var i = 0; i < MockData.notifications.length; i++) {
      if (MockData.notifications[i].userId == userId) {
        MockData.notifications[i] = MockData.notifications[i].copyWith(isRead: true);
      }
    }
  }

  @override
  Future<int> getUnreadCount(String userId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return MockData.notifications.where((n) => n.userId == userId && !n.isRead).length;
  }

  @override
  Future<TicketNotification> createNotification(TicketNotification notification) async {
    await Future.delayed(const Duration(milliseconds: 200));
    MockData.notifications.insert(0, notification);
    return notification;
  }
}
