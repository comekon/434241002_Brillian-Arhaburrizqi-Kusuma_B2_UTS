import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/ticket.dart' as app;
import '../../domain/entities/user.dart' as app_user;
import '../../domain/repositories/ticket_repository.dart';

DateTime _parseDate(dynamic value) {
  if (value == null) return DateTime.now();
  final dt = DateTime.parse(value.toString());
  return dt.toLocal();
}

class SupabaseTicketRepository implements TicketRepository {
  final SupabaseClient _client = Supabase.instance.client;

  // ─── READ operations (direct queries — will be protected by RLS) ───────

  @override
  Future<List<app.Ticket>> getTickets({
    app_user.UserRole? role,
    String? userId,
    app.TicketStatus? status,
  }) async {
    var query = _client.from('tickets').select('''
      *,
      comments:comments(*),
      attachments:attachments(*),
      history:ticket_activities(*)
    ''');

    if (role == app_user.UserRole.user && userId != null) {
      query = query.eq('created_by', userId);
    } else if (role == app_user.UserRole.helpdesk && userId != null) {
      query = query.eq('assigned_to', userId);
    }

    if (status != null) {
      query = query.eq('status', status.name);
    }

    final data = await query.order('created_at', ascending: false);
    return (data as List).map((e) => _mapToTicket(e)).toList();
  }

  @override
  Future<app.Ticket> getTicketById(String id) async {
    final data = await _client.from('tickets').select('''
      *,
      comments:comments(*),
      attachments:attachments(*),
      history:ticket_activities(*)
    ''').eq('id', id).single();

    return _mapToTicket(data);
  }

  // ─── WRITE operations (via Edge Functions — server-side validated) ─────

  @override
  Future<app.Ticket> createTicket(app.Ticket ticket) async {
    final response = await _client.functions.invoke(
      'create-ticket',
      body: {
        'callerId': ticket.createdBy,
        'title': ticket.title,
        'description': ticket.description,
        'category': ticket.category,
        'priority': ticket.priority.name,
      },
    );

    final result = response.data as Map<String, dynamic>;
    if (result['success'] != true) {
      throw Exception(result['error'] ?? 'Failed to create ticket');
    }

    return _mapToTicket(result['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> uploadAttachments(String ticketId, List<File> files) async {
    for (final file in files) {
      final bytes = await file.readAsBytes();
      final base64Data = base64Encode(bytes);
      final fileName = file.path.split('/').last;

      // Determine content type from extension
      final ext = fileName.split('.').last.toLowerCase();
      final contentType = switch (ext) {
        'jpg' || 'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        'gif' => 'image/gif',
        'webp' => 'image/webp',
        'pdf' => 'application/pdf',
        _ => 'application/octet-stream',
      };

      // Get callerId from SharedPreferences (same session mechanism)
      final prefs = await SharedPreferences.getInstance();
      final callerId = prefs.getString('current_user_id');
      if (callerId == null) throw Exception('Not authenticated');

      final response = await _client.functions.invoke(
        'upload-attachment',
        body: {
          'ticketId': ticketId,
          'callerId': callerId,
          'fileName': fileName,
          'fileDataBase64': base64Data,
          'contentType': contentType,
        },
      );

      final result = response.data as Map<String, dynamic>;
      if (result['success'] != true) {
        throw Exception(result['error'] ?? 'Failed to upload attachment');
      }
    }
  }

  @override
  Future<app.Ticket> updateTicket(app.Ticket ticket) async {
    // General update — still direct for now (title/description changes)
    await _client.from('tickets').update({
      'title': ticket.title,
      'description': ticket.description,
      'category': ticket.category,
      'status': ticket.status.name,
      'priority': ticket.priority.name,
      'assigned_to': ticket.assignedTo,
      'updated_at': ticket.updatedAt?.toUtc().toIso8601String(),
      'resolved_at': ticket.resolvedAt?.toUtc().toIso8601String(),
    }).eq('id', ticket.id);

    return getTicketById(ticket.id);
  }

  @override
  Future<void> deleteTicket(String id) async {
    await _client.from('tickets').delete().eq('id', id);
  }

  @override
  Future<app.Ticket> updateTicketStatus(
    String ticketId,
    app.TicketStatus status,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final callerId = prefs.getString('current_user_id');
    if (callerId == null) throw Exception('Not authenticated');

    final response = await _client.functions.invoke(
      'escalate-ticket',
      body: {
        'ticketId': ticketId,
        'status': status.name,
        'callerId': callerId,
      },
    );

    final result = response.data as Map<String, dynamic>;
    if (result['success'] != true) {
      throw Exception(result['error'] ?? 'Failed to update ticket status');
    }

    return _mapToTicket(result['data'] as Map<String, dynamic>);
  }

  @override
  Future<app.Ticket> assignTicket(
    String ticketId,
    String helpdeskId,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final callerId = prefs.getString('current_user_id');
    if (callerId == null) throw Exception('Not authenticated');

    final response = await _client.functions.invoke(
      'assign-ticket',
      body: {
        'ticketId': ticketId,
        'helpdeskId': helpdeskId,
        'callerId': callerId,
      },
    );

    final result = response.data as Map<String, dynamic>;
    if (result['success'] != true) {
      throw Exception(result['error'] ?? 'Failed to assign ticket');
    }

    return _mapToTicket(result['data'] as Map<String, dynamic>);
  }

  @override
  Future<app.Ticket> addComment(
    String ticketId,
    String userId,
    String userName,
    String content,
  ) async {
    final response = await _client.functions.invoke(
      'add-comment',
      body: {
        'ticketId': ticketId,
        'userId': userId,
        'userName': userName,
        'content': content,
        'callerId': userId,
      },
    );

    final result = response.data as Map<String, dynamic>;
    if (result['success'] != true) {
      throw Exception(result['error'] ?? 'Failed to add comment');
    }

    return _mapToTicket(result['data'] as Map<String, dynamic>);
  }

  @override
  Future<Map<String, int>> getTicketStatistics({
    app_user.UserRole? role,
    String? userId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final callerId = prefs.getString('current_user_id') ?? userId;
    if (callerId == null) throw Exception('Not authenticated');

    final response = await _client.functions.invoke(
      'get-dashboard-stats',
      body: {'callerId': callerId},
    );

    final result = response.data as Map<String, dynamic>;
    if (result['success'] != true) {
      throw Exception(result['error'] ?? 'Failed to get statistics');
    }

    final data = result['data'] as Map<String, dynamic>;
    final byStatus = data['byStatus'] as Map<String, dynamic>;

    // Convert to Map<String, int> to match the existing interface
    final stats = <String, int>{};
    for (final entry in byStatus.entries) {
      stats[entry.key] = (entry.value as num).toInt();
    }

    return stats;
  }

  // ─── Data mapping (unchanged) ──────────────────────────────────────────

  app.Ticket _mapToTicket(Map<String, dynamic> data) {
    final comments = (data['comments'] as List? ?? [])
        .map(
          (c) => app.Comment(
            id: c['id'],
            ticketId: c['ticket_id'],
            userId: c['user_id'],
            userName: c['user_name'],
            content: c['content'],
            createdAt: _parseDate(c['created_at']),
            isInternal: c['is_internal'] ?? false,
          ),
        )
        .toList();

    final attachments = (data['attachments'] as List? ?? [])
        .map((a) => a['file_url'] as String)
        .toList();

    final history = (data['history'] as List? ?? [])
        .map(
          (h) => app.TicketActivity(
            id: h['id'],
            ticketId: h['ticket_id'],
            type: _parseActivityType(h['activity_type']),
            performedBy: h['performed_by'] ?? '',
            performedByName: h['performed_by_name'] ?? '',
            timestamp: _parseDate(h['created_at']),
            description: h['description'] ?? '',
            fromStatus: h['from_status'] != null
                ? _parseStatus(h['from_status'])
                : null,
            toStatus:
                h['to_status'] != null ? _parseStatus(h['to_status']) : null,
            assignedToName: h['assigned_to_name'],
          ),
        )
        .toList();

    return app.Ticket(
      id: data['id'],
      title: data['title'],
      description: data['description'],
      category: data['category'],
      status: _parseStatus(data['status']),
      priority: _parsePriority(data['priority']),
      createdBy: data['created_by'],
      assignedTo: data['assigned_to'],
      createdAt: _parseDate(data['created_at']),
      updatedAt: _parseDate(data['updated_at']),
      resolvedAt:
          data['resolved_at'] != null ? _parseDate(data['resolved_at']) : null,
      comments: comments,
      attachments: attachments,
      history: history,
    );
  }

  app.TicketStatus _parseStatus(String status) {
    return app.TicketStatus.values.firstWhere(
      (s) => s.name == status,
      orElse: () => app.TicketStatus.open,
    );
  }

  app.TicketPriority _parsePriority(String priority) {
    return app.TicketPriority.values.firstWhere(
      (p) => p.name == priority,
      orElse: () => app.TicketPriority.medium,
    );
  }

  app.TicketActivityType _parseActivityType(String type) {
    return app.TicketActivityType.values.firstWhere(
      (t) => t.name == type,
      orElse: () => app.TicketActivityType.created,
    );
  }
}
