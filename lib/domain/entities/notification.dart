enum NotificationType {
  ticketCreated,
  ticketUpdated,
  ticketAssigned,
  ticketResolved,
  commentAdded,
}

class TicketNotification {
  final String id;
  final String userId;
  final String title;
  final String message;
  final NotificationType type;
  final String ticketId;
  final bool isRead;
  final DateTime createdAt;

  TicketNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.ticketId,
    this.isRead = false,
    required this.createdAt,
  });

  TicketNotification copyWith({
    String? id,
    String? userId,
    String? title,
    String? message,
    NotificationType? type,
    String? ticketId,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return TicketNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      ticketId: ticketId ?? this.ticketId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
