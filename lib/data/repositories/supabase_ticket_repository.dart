import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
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

  @override
  Future<List<app.Ticket>> getTickets({
    app_user.UserRole? role, String? userId, app.TicketStatus? status,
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

  @override
  Future<app.Ticket> createTicket(app.Ticket ticket) async {
    final now = DateTime.now().toUtc().toIso8601String();

    final data = await _client.from('tickets').insert({
      'title': ticket.title,
      'description': ticket.description,
      'category': ticket.category,
      'status': 'open',
      'priority': ticket.priority.name,
      'created_by': ticket.createdBy,
      'created_at': now,
    }).select().single();

    final ticketId = data['id'] as String;

    await _client.from('ticket_activities').insert({
      'ticket_id': ticketId,
      'activity_type': 'created',
      'performed_by_name': _getCurrentUserName(),
      'description': 'Tiket dibuat',
      'created_at': now,
    });

    final ticketData = await _client.from('tickets').select('''
      *,
      comments:comments(*),
      attachments:attachments(*),
      history:ticket_activities(*)
    ''').eq('id', ticketId).single();

    return _mapToTicket(ticketData);
  }

  @override
  Future<void> uploadAttachments(String ticketId, List<File> files) async {
    for (final file in files) {
      final ext = file.path.split('.').last;
      final fileName = '${const Uuid().v4()}.$ext';

      await _client.storage.from('attachments').upload(
        '$ticketId/$fileName',
        file,
      );

      final publicUrl = _client.storage.from('attachments').getPublicUrl('$ticketId/$fileName');

      await _client.from('attachments').insert({
        'ticket_id': ticketId,
        'file_url': publicUrl,
        'file_name': file.path.split('/').last,
      });
    }
  }

  @override
  Future<app.Ticket> updateTicket(app.Ticket ticket) async {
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
  Future<app.Ticket> updateTicketStatus(String ticketId, app.TicketStatus status) async {
    final ticket = await getTicketById(ticketId);
    final now = DateTime.now().toUtc().toIso8601String();

    await _client.from('tickets').update({
      'status': status.name,
      'updated_at': now,
      if (status == app.TicketStatus.resolved) ...{'resolved_at': now},
    }).eq('id', ticketId);

    final activityType = status == app.TicketStatus.closed ? 'closed' : 'statusChanged';

    await _client.from('ticket_activities').insert({
      'ticket_id': ticketId,
      'activity_type': activityType,
      'performed_by_name': _getCurrentUserName(),
      'description': 'Status berubah dari ${ticket.status.name} ke ${status.name}',
      'from_status': ticket.status.name,
      'to_status': status.name,
      'created_at': now,
    });

    return getTicketById(ticketId);
  }

  @override
  Future<app.Ticket> assignTicket(String ticketId, String helpdeskId) async {
    final ticket = await getTicketById(ticketId);
    final now = DateTime.now().toUtc().toIso8601String();

    final helpdeskData = await _client
        .from('profiles')
        .select('full_name')
        .eq('id', helpdeskId)
        .single();
    final helpdeskName = helpdeskData['full_name'];

    await _client.from('tickets').update({
      'assigned_to': helpdeskId,
      'status': 'inProgress',
      'updated_at': now,
    }).eq('id', ticketId);

    await _client.from('ticket_activities').insert({
      'ticket_id': ticketId,
      'activity_type': 'assigned',
      'performed_by_name': _getCurrentUserName(),
      'description': 'Ditugaskan kepada $helpdeskName',
      'assigned_to_name': helpdeskName,
      'created_at': now,
    });

    return getTicketById(ticketId);
  }

  @override
  Future<app.Ticket> addComment(String ticketId, String userId, String userName, String content) async {
    final now = DateTime.now().toUtc().toIso8601String();

    await _client.from('comments').insert({
      'ticket_id': ticketId,
      'user_id': userId,
      'user_name': userName,
      'content': content,
      'created_at': now,
    });

    await _client.from('tickets').update({
      'updated_at': now,
    }).eq('id', ticketId);

    await _client.from('ticket_activities').insert({
      'ticket_id': ticketId,
      'activity_type': 'commented',
      'performed_by': userId,
      'performed_by_name': userName,
      'description': 'Menambahkan komentar',
      'created_at': now,
    });

    return getTicketById(ticketId);
  }

  @override
  Future<Map<String, int>> getTicketStatistics({app_user.UserRole? role, String? userId}) async {
    var query = _client.from('tickets').select('status');

    if (role == app_user.UserRole.user && userId != null) {
      query = query.eq('created_by', userId);
    } else if (role == app_user.UserRole.helpdesk && userId != null) {
      query = query.eq('assigned_to', userId);
    }

    final data = await query;

    final stats = <String, int>{};
    for (final status in app.TicketStatus.values) {
      stats[status.name] = (data as List).where((t) => t['status'] == status.name).length;
    }
    stats['total'] = (data as List).length;
    return stats;
  }

  String _getCurrentUserName() {
    return 'System';
  }

  app.Ticket _mapToTicket(Map<String, dynamic> data) {
    final comments = (data['comments'] as List? ?? [])
        .map((c) => app.Comment(
              id: c['id'],
              ticketId: c['ticket_id'],
              userId: c['user_id'],
              userName: c['user_name'],
              content: c['content'],
              createdAt: _parseDate(c['created_at']),
              isInternal: c['is_internal'] ?? false,
            ))
        .toList();

    final attachments = (data['attachments'] as List? ?? [])
        .map((a) => a['file_url'] as String)
        .toList();

    final history = (data['history'] as List? ?? [])
        .map((h) => app.TicketActivity(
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
              toStatus: h['to_status'] != null
                  ? _parseStatus(h['to_status'])
                  : null,
              assignedToName: h['assigned_to_name'],
            ))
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
      resolvedAt: data['resolved_at'] != null ? _parseDate(data['resolved_at']) : null,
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
