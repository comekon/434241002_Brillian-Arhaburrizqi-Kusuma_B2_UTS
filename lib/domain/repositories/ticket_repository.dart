import 'dart:io';
import '../entities/ticket.dart';
import '../entities/user.dart';

abstract class TicketRepository {
  Future<List<Ticket>> getTickets({UserRole? role, String? userId, TicketStatus? status});
  Future<Ticket> getTicketById(String id);
  Future<Ticket> createTicket(Ticket ticket);
  Future<void> uploadAttachments(String ticketId, List<File> files);
  Future<Ticket> updateTicket(Ticket ticket);
  Future<void> deleteTicket(String id);
  Future<Ticket> updateTicketStatus(String ticketId, TicketStatus status);
  Future<Ticket> assignTicket(String ticketId, String helpdeskId);
  Future<Ticket> addComment(String ticketId, String userId, String userName, String content);
  Future<Map<String, int>> getTicketStatistics({UserRole? role, String? userId});
}
