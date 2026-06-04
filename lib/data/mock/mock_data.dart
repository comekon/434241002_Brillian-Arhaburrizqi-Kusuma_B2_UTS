import '../../domain/entities/user.dart';
import '../../domain/entities/ticket.dart';
import '../../domain/entities/notification.dart';

class MockData {
  static User? currentUser;

  static final List<User> users = [
    User(
      id: 'admin_001',
      username: 'admin',
      email: 'admin@helpdesk.com',
      fullName: 'Administrator',
      role: UserRole.admin,
      createdAt: DateTime.now().subtract(const Duration(days: 365)),
    ),
    User(
      id: 'helpdesk_001',
      username: 'helpdesk1',
      email: 'helpdesk1@helpdesk.com',
      fullName: 'Helpdesk Staff 1',
      role: UserRole.helpdesk,
      createdAt: DateTime.now().subtract(const Duration(days: 180)),
    ),
    User(
      id: 'user_001',
      username: 'subri',
      email: 'subri@example.com',
      fullName: 'Subri',
      role: UserRole.user,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    User(
      id: 'user_002',
      username: 'jane_smith',
      email: 'jane@example.com',
      fullName: 'Jane Smith',
      role: UserRole.user,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
  ];

  static final List<Ticket> tickets = [
    Ticket(
      id: 'TICKET_001',
      title: 'WiFi tidak terhubung di Lab A',
      description: 'WiFi di Laboratorium A tidak bisa terhubung sejak pagi ini. Sudah dicoba restart tetap tidak bisa.',
      category: 'Network',
      status: TicketStatus.inProgress,
      priority: TicketPriority.high,
      createdBy: 'user_001',
      assignedTo: 'helpdesk_001',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
      comments: [
        Comment(
          id: 'comment_001',
          ticketId: 'TICKET_001',
          userId: 'user_001',
          userName: 'Subri',
          content: 'Mohon segera ditangani, ada kelas jam 10.',
          createdAt: DateTime.now().subtract(const Duration(hours: 4)),
        ),
        Comment(
          id: 'comment_002',
          ticketId: 'TICKET_001',
          userId: 'helpdesk_001',
          userName: 'Helpdesk Staff 1',
          content: 'Sedang dicek, kemungkinan masalah di access point.',
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      ],
      attachments: [
        'https://picsum.photos/seed/wifi1/400/300',
        'https://picsum.photos/seed/wifi2/400/300',
      ],
      history: [
        TicketActivity(
          id: 'act_001', ticketId: 'TICKET_001', type: TicketActivityType.created,
          performedBy: 'user_001', performedByName: 'Subri',
          timestamp: DateTime.now().subtract(const Duration(hours: 5)),
          description: 'Tiket dibuat',
        ),
        TicketActivity(
          id: 'act_002', ticketId: 'TICKET_001', type: TicketActivityType.assigned,
          performedBy: 'admin_001', performedByName: 'Administrator',
          timestamp: DateTime.now().subtract(const Duration(hours: 4, minutes: 30)),
          description: 'Ditugaskan kepada Helpdesk Staff 1',
          assignedToName: 'Helpdesk Staff 1',
        ),
        TicketActivity(
          id: 'act_003', ticketId: 'TICKET_001', type: TicketActivityType.statusChanged,
          performedBy: 'admin_001', performedByName: 'Administrator',
          timestamp: DateTime.now().subtract(const Duration(hours: 4, minutes: 30)),
          description: 'Status berubah dari Open ke In Progress',
          fromStatus: TicketStatus.open, toStatus: TicketStatus.inProgress,
        ),
        TicketActivity(
          id: 'act_004', ticketId: 'TICKET_001', type: TicketActivityType.commented,
          performedBy: 'user_001', performedByName: 'Subri',
          timestamp: DateTime.now().subtract(const Duration(hours: 4)),
          description: 'Menambahkan komentar',
        ),
        TicketActivity(
          id: 'act_005', ticketId: 'TICKET_001', type: TicketActivityType.commented,
          performedBy: 'helpdesk_001', performedByName: 'Helpdesk Staff 1',
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
          description: 'Menambahkan komentar',
        ),
      ],
    ),
    Ticket(
      id: 'TICKET_002',
      title: 'Printer tidak bisa print',
      description: 'Printer di ruang dosen tidak bisa melakukan print. Tinta masih ada tapi tidak keluar kertas.',
      category: 'Hardware',
      status: TicketStatus.open,
      priority: TicketPriority.medium,
      createdBy: 'user_002',
      createdAt: DateTime.now().subtract(const Duration(hours: 8)),
      attachments: [
        'https://picsum.photos/seed/printer1/400/300',
      ],
      history: [
        TicketActivity(
          id: 'act_006', ticketId: 'TICKET_002', type: TicketActivityType.created,
          performedBy: 'user_002', performedByName: 'Jane Smith',
          timestamp: DateTime.now().subtract(const Duration(hours: 8)),
          description: 'Tiket dibuat',
        ),
      ],
    ),
    Ticket(
      id: 'TICKET_003',
      title: 'Email tidak bisa login',
      description: 'Tidak bisa login ke email kampus dengan password yang benar. Muncul error authentication failed.',
      category: 'Account',
      status: TicketStatus.resolved,
      priority: TicketPriority.urgent,
      createdBy: 'user_001',
      assignedTo: 'admin_001',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      resolvedAt: DateTime.now().subtract(const Duration(days: 1)),
      comments: [
        Comment(
          id: 'comment_003',
          ticketId: 'TICKET_003',
          userId: 'admin_001',
          userName: 'Administrator',
          content: 'Password sudah direset. Silakan coba login dengan password baru: Unair2024!',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ],
      history: [
        TicketActivity(
          id: 'act_007', ticketId: 'TICKET_003', type: TicketActivityType.created,
          performedBy: 'user_001', performedByName: 'Subri',
          timestamp: DateTime.now().subtract(const Duration(days: 2)),
          description: 'Tiket dibuat',
        ),
        TicketActivity(
          id: 'act_008', ticketId: 'TICKET_003', type: TicketActivityType.assigned,
          performedBy: 'admin_001', performedByName: 'Administrator',
          timestamp: DateTime.now().subtract(const Duration(days: 2, hours: 1)),
          description: 'Ditugaskan kepada Administrator',
          assignedToName: 'Administrator',
        ),
        TicketActivity(
          id: 'act_009', ticketId: 'TICKET_003', type: TicketActivityType.statusChanged,
          performedBy: 'admin_001', performedByName: 'Administrator',
          timestamp: DateTime.now().subtract(const Duration(days: 2, hours: 1)),
          description: 'Status berubah dari Open ke In Progress',
          fromStatus: TicketStatus.open, toStatus: TicketStatus.inProgress,
        ),
        TicketActivity(
          id: 'act_010', ticketId: 'TICKET_003', type: TicketActivityType.commented,
          performedBy: 'admin_001', performedByName: 'Administrator',
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
          description: 'Menambahkan komentar',
        ),
        TicketActivity(
          id: 'act_011', ticketId: 'TICKET_003', type: TicketActivityType.statusChanged,
          performedBy: 'admin_001', performedByName: 'Administrator',
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
          description: 'Status berubah dari In Progress ke Resolved',
          fromStatus: TicketStatus.inProgress, toStatus: TicketStatus.resolved,
        ),
      ],
    ),
    Ticket(
      id: 'TICKET_004',
      title: 'Aplikasi e-Learning error',
      description: 'Halaman e-learning muncul error 500 ketika ingin upload tugas.',
      category: 'Software',
      status: TicketStatus.closed,
      priority: TicketPriority.low,
      createdBy: 'user_002',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      resolvedAt: DateTime.now().subtract(const Duration(days: 3)),
      history: [
        TicketActivity(
          id: 'act_012', ticketId: 'TICKET_004', type: TicketActivityType.created,
          performedBy: 'user_002', performedByName: 'Jane Smith',
          timestamp: DateTime.now().subtract(const Duration(days: 5)),
          description: 'Tiket dibuat',
        ),
        TicketActivity(
          id: 'act_013', ticketId: 'TICKET_004', type: TicketActivityType.assigned,
          performedBy: 'admin_001', performedByName: 'Administrator',
          timestamp: DateTime.now().subtract(const Duration(days: 4)),
          description: 'Ditugaskan kepada Helpdesk Staff 1',
          assignedToName: 'Helpdesk Staff 1',
        ),
        TicketActivity(
          id: 'act_014', ticketId: 'TICKET_004', type: TicketActivityType.statusChanged,
          performedBy: 'admin_001', performedByName: 'Administrator',
          timestamp: DateTime.now().subtract(const Duration(days: 4)),
          description: 'Status berubah dari Open ke In Progress',
          fromStatus: TicketStatus.open, toStatus: TicketStatus.inProgress,
        ),
        TicketActivity(
          id: 'act_015', ticketId: 'TICKET_004', type: TicketActivityType.statusChanged,
          performedBy: 'helpdesk_001', performedByName: 'Helpdesk Staff 1',
          timestamp: DateTime.now().subtract(const Duration(days: 3, hours: 2)),
          description: 'Status berubah dari In Progress ke Resolved',
          fromStatus: TicketStatus.inProgress, toStatus: TicketStatus.resolved,
        ),
        TicketActivity(
          id: 'act_016', ticketId: 'TICKET_004', type: TicketActivityType.closed,
          performedBy: 'admin_001', performedByName: 'Administrator',
          timestamp: DateTime.now().subtract(const Duration(days: 3)),
          description: 'Tiket ditutup',
        ),
      ],
    ),
  ];

  static final List<TicketNotification> notifications = [
    TicketNotification(
      id: 'notif_001',
      userId: 'user_001',
      title: 'Tiket Update',
      message: 'Tiket "WiFi tidak terhubung" sedang ditangani',
      type: NotificationType.ticketUpdated,
      ticketId: 'TICKET_001',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    TicketNotification(
      id: 'notif_002',
      userId: 'user_001',
      title: 'Tiket Resolved',
      message: 'Tiket "Email tidak bisa login" sudah diselesaikan',
      type: NotificationType.ticketResolved,
      ticketId: 'TICKET_003',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];
}
