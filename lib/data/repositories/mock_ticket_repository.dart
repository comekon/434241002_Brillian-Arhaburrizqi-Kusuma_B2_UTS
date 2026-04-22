import '../../domain/entities/ticket.dart';
import '../../domain/repositories/ticket_repository.dart';
import '../mock/mock_data.dart';

class MockTicketRepository implements TicketRepository {
  @override
  Future<List<Ticket>> getTickets({String? userId, TicketStatus? status}) async {
    await Future.delayed(const Duration(milliseconds: 800));

    var result = MockData.tickets;

    if (userId != null) {
      result = result.where((t) => t.createdBy == userId || t.assignedTo == userId).toList();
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

    final newTicket = Ticket(
      id: 'TICKET_${DateTime.now().millisecondsSinceEpoch}',
      title: ticket.title,
      description: ticket.description,
      category: ticket.category,
      status: TicketStatus.open,
      priority: ticket.priority,
      createdBy: ticket.createdBy,
      createdAt: DateTime.now(),
      attachments: ticket.attachments,
    );

    MockData.tickets.insert(0, newTicket);
    return newTicket;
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
    final updated = ticket.copyWith(
      status: status,
      updatedAt: DateTime.now(),
      resolvedAt: status == TicketStatus.resolved ? DateTime.now() : ticket.resolvedAt,
    );

    return await updateTicket(updated);
  }

  @override
  Future<Ticket> assignTicket(String ticketId, String helpdeskId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final ticket = await getTicketById(ticketId);
    final updated = ticket.copyWith(
      assignedTo: helpdeskId,
      status: TicketStatus.inProgress,
      updatedAt: DateTime.now(),
    );

    return await updateTicket(updated);
  }

  @override
  Future<Ticket> addComment(String ticketId, String userId, String userName, String content) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final ticket = await getTicketById(ticketId);
    final comment = Comment(
      id: 'comment_${DateTime.now().millisecondsSinceEpoch}',
      ticketId: ticketId,
      userId: userId,
      userName: userName,
      content: content,
      createdAt: DateTime.now(),
    );

    final updated = ticket.copyWith(
      comments: [...ticket.comments, comment],
      updatedAt: DateTime.now(),
    );

    return await updateTicket(updated);
  }

  @override
  Future<Map<String, int>> getTicketStatistics() async {
    await Future.delayed(const Duration(milliseconds: 300));

    final stats = <String, int>{};
    for (final status in TicketStatus.values) {
      stats[status.name] = MockData.tickets.where((t) => t.status == status).length;
    }
    stats['total'] = MockData.tickets.length;
    return stats;
  }
}
