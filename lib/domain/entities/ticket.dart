enum TicketStatus { open, inProgress, resolved, closed }
enum TicketPriority { low, medium, high, urgent }
enum TicketActivityType { created, assigned, statusChanged, commented, closed }

class TicketActivity {
  final String id;
  final String ticketId;
  final TicketActivityType type;
  final String performedBy;
  final String performedByName;
  final DateTime timestamp;
  final String description;
  final TicketStatus? fromStatus;
  final TicketStatus? toStatus;
  final String? assignedToName;

  TicketActivity({
    required this.id,
    required this.ticketId,
    required this.type,
    required this.performedBy,
    required this.performedByName,
    required this.timestamp,
    required this.description,
    this.fromStatus,
    this.toStatus,
    this.assignedToName,
  });
}

class Ticket {
  final String id;
  final String title;
  final String description;
  final String category;
  final TicketStatus status;
  final TicketPriority priority;
  final String createdBy;
  final String? assignedTo;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? resolvedAt;
  final List<String> attachments;
  final List<Comment> comments;
  final List<TicketActivity> history;

  Ticket({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.priority,
    required this.createdBy,
    this.assignedTo,
    required this.createdAt,
    this.updatedAt,
    this.resolvedAt,
    this.attachments = const [],
    this.comments = const [],
    this.history = const [],
  });

  Ticket copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    TicketStatus? status,
    TicketPriority? priority,
    String? createdBy,
    String? assignedTo,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? resolvedAt,
    List<String>? attachments,
    List<Comment>? comments,
    List<TicketActivity>? history,
  }) {
    return Ticket(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      createdBy: createdBy ?? this.createdBy,
      assignedTo: assignedTo ?? this.assignedTo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      attachments: attachments ?? this.attachments,
      comments: comments ?? this.comments,
      history: history ?? this.history,
    );
  }
}

class Comment {
  final String id;
  final String ticketId;
  final String userId;
  final String userName;
  final String content;
  final DateTime createdAt;
  final bool isInternal;

  Comment({
    required this.id,
    required this.ticketId,
    required this.userId,
    required this.userName,
    required this.content,
    required this.createdAt,
    this.isInternal = false,
  });
}
