import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/notification.dart' as app;
import '../../domain/repositories/notification_repository.dart';

class SupabaseNotificationRepository implements NotificationRepository {
  final SupabaseClient _client = Supabase.instance.client;

  @override
  Future<List<app.TicketNotification>> getNotifications(String userId) async {
    final data = await _client
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (data as List).map((e) => _mapToNotification(e)).toList();
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await _client
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    await _client
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', userId);
  }

  @override
  Future<int> getUnreadCount(String userId) async {
    final data = await _client
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .eq('is_read', false);

    return (data as List).length;
  }

  @override
  Future<app.TicketNotification> createNotification(app.TicketNotification notification) async {
    final data = await _client.from('notifications').insert({
      'user_id': notification.userId,
      'title': notification.title,
      'message': notification.message,
      'notification_type': notification.type.name,
      'ticket_id': notification.ticketId,
      'is_read': false,
    }).select().single();

    return _mapToNotification(data);
  }

  app.TicketNotification _mapToNotification(Map<String, dynamic> data) {
    return app.TicketNotification(
      id: data['id'],
      userId: data['user_id'],
      title: data['title'],
      message: data['message'],
      type: _parseNotificationType(data['notification_type']),
      ticketId: data['ticket_id'],
      isRead: data['is_read'] ?? false,
      createdAt: DateTime.parse(data['created_at']),
    );
  }

  app.NotificationType _parseNotificationType(String type) {
    return app.NotificationType.values.firstWhere(
      (t) => t.name == type,
      orElse: () => app.NotificationType.ticketUpdated,
    );
  }
}
