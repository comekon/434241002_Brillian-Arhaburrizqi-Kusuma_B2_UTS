import 'package:flutter/material.dart';
import '../../domain/entities/notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../data/repositories/supabase_notification_repository.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationRepository _repository = SupabaseNotificationRepository();

  List<TicketNotification> _notifications = [];
  bool _isLoading = false;
  int _unreadCount = 0;

  List<TicketNotification> get notifications => _notifications;
  bool get isLoading => _isLoading;
  int get unreadCount => _unreadCount;

  Future<void> loadNotifications(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _notifications = await _repository.getNotifications(userId);
      _unreadCount = await _repository.getUnreadCount(userId);
    } catch (e) {
      debugPrint('Error loading notifications: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String notificationId) async {
    await _repository.markAsRead(notificationId);
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      _unreadCount = _notifications.where((n) => !n.isRead).length;
      notifyListeners();
    }
  }

  Future<TicketNotification> createNotification({
    required String userId,
    required String title,
    required String message,
    required NotificationType type,
    required String ticketId,
  }) async {
    final notification = TicketNotification(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      title: title,
      message: message,
      type: type,
      ticketId: ticketId,
      createdAt: DateTime.now(),
    );
    final created = await _repository.createNotification(notification);
    notifyListeners();
    return created;
  }

  Future<void> markAllAsRead(String userId) async {
    await _repository.markAllAsRead(userId);
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    _unreadCount = 0;
    notifyListeners();
  }
}
