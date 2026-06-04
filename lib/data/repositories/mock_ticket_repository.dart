import 'dart:io';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/ticket.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/ticket_repository.dart';
import '../mock/mock_data.dart';

class MockTicketRepository implements TicketRepository {
  String _currentUserId() => MockData.currentUser?.id ?? 'system';
  String _currentUserName() => MockData.currentUser?.fullName ?? 'System';

  @override
  Future<List<Ticket>> getTickets({UserRole? role, String? userId, TicketStatus? status}) async {
    await Future.delayed(const Duration(milliseconds: 800));

    var result = MockData.tickets;

    if (role == UserRole.user && userId != null) {
      result = result.where((t) => t.createdBy == userId).toList();
    } else if (role == UserRole.helpdesk && userId != null) {
      result = result.where((t) => t.assignedTo == userId).toList();
    }

    if (status != null) {
      result = result.where((t) => t.status == status).toList();
    }

    return result..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<Ticket> getTicketById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));

    return MockData.tickets.firstWhere(
      (t) => t.id == id,
      orElse: () => throw Exception('Ticket not found'),
    );
  }

  @override
  Future<Ticket> createTicket(Ticket ticket) async {
    await Future.delayed(const Duration(seconds: 1));

    final now = DateTime.now();
    final ticketId = 'TICKET_${now.millisecondsSinceEpoch}';
    final activity = TicketActivity(
      id: 'act_${now.millisecondsSinceEpoch}',
      ticketId: ticketId,
      type: TicketActivityType.created,
      performedBy: _currentUserId(),
      performedByName: _currentUserName(),
      timestamp: now,
      description: 'Tiket dibuat',
    );

    final newTicket = Ticket(
      id: ticketId,
      title: ticket.title,
      description: ticket.description,
      category: ticket.category,
      status: TicketStatus.open,
      priority: ticket.priority,
      createdBy: ticket.createdBy,
      createdAt: now,
      attachments: ticket.attachments,
      history: [activity],
    );

    MockData.tickets.insert(0, newTicket);
    return newTicket;
  }

  @override
  Future<void> uploadAttachments(String ticketId, List<File> files) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<Ticket> updateTicket(Ticket ticket) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final index = MockData.tickets.indexWhere((t) => t.id == ticket.id);
    if (index == -1) throw Exception('Ticket not found');

    MockData.tickets[index] = ticket;
    return ticket;
  }

  @override
  Future<void> deleteTicket(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    MockData.tickets.removeWhere((t) => t.id == id);
  }

  @override
  Future<Ticket> updateTicketStatus(String ticketId, TicketStatus status) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final ticket = await getTicketById(ticketId);
    final now = DateTime.now();
    final activity = TicketActivity(
      id: 'act_${now.millisecondsSinceEpoch}',
      ticketId: ticketId,
      type: status == TicketStatus.closed ? TicketActivityType.closed : TicketActivityType.statusChanged,
      performedBy: _currentUserId(),
      performedByName: _currentUserName(),
      timestamp: now,
      description: 'Status berubah dari ${ticket.status.label} ke ${status.label}',
      fromStatus: ticket.status,
      toStatus: status,
    );

    final updated = ticket.copyWith(
      status: status,
      updatedAt: now,
      resolvedAt: status == TicketStatus.resolved ? now : ticket.resolvedAt,
      history: [...ticket.history, activity],
    );

    return await updateTicket(updated);
  }

  @override
  Future<Ticket> assignTicket(String ticketId, String helpdeskId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final ticket = await getTicketById(ticketId);
    final now = DateTime.now();
    final helpdeskUser = MockData.users.firstWhere((u) => u.id == helpdeskId);
    final activity = TicketActivity(
      id: 'act_${now.millisecondsSinceEpoch}',
      ticketId: ticketId,
      type: TicketActivityType.assigned,
      performedBy: _currentUserId(),
      performedByName: _currentUserName(),
      timestamp: now,
      description: 'Ditugaskan kepada ${helpdeskUser.fullName}',
      assignedToName: helpdeskUser.fullName,
    );

    final updated = ticket.copyWith(
      assignedTo: helpdeskId,
      status: TicketStatus.inProgress,
      updatedAt: now,
      history: [...ticket.history, activity],
    );

    return await updateTicket(updated);
  }

  @override
  Future<Ticket> addComment(String ticketId, String userId, String userName, String content) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final ticket = await getTicketById(ticketId);
    final now = DateTime.now();
    final comment = Comment(
      id: 'comment_${now.millisecondsSinceEpoch}',
      ticketId: ticketId,
      userId: userId,
      userName: userName,
      content: content,
      createdAt: now,
    );

    final activity = TicketActivity(
      id: 'act_${now.millisecondsSinceEpoch}',
      ticketId: ticketId,
      type: TicketActivityType.commented,
      performedBy: userId,
      performedByName: userName,
      timestamp: now,
      description: 'Menambahkan komentar',
    );

    final updated = ticket.copyWith(
      comments: [...ticket.comments, comment],
      updatedAt: now,
      history: [...ticket.history, activity],
    );

    return await updateTicket(updated);
  }

  @override
  Future<Map<String, int>> getTicketStatistics({UserRole? role, String? userId}) async {
    await Future.delayed(const Duration(milliseconds: 300));

    var tickets = MockData.tickets;

    if (role == UserRole.user && userId != null) {
      tickets = tickets.where((t) => t.createdBy == userId).toList();
    } else if (role == UserRole.helpdesk && userId != null) {
      tickets = tickets.where((t) => t.assignedTo == userId).toList();
    }

    final stats = <String, int>{};
    for (final status in TicketStatus.values) {
      stats[status.name] = tickets.where((t) => t.status == status).length;
    }
    stats['total'] = tickets.length;
    return stats;
  }
}
