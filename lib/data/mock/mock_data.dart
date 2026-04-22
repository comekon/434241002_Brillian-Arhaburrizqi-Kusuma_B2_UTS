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
          userName: 'John Doe',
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
    ),
  ];

  static final List<TicketNotification> notifications = [
    TicketNotification(
      id: 'notif_001',
      title: 'Tiket Update',
      message: 'Tiket "WiFi tidak terhubung" sedang ditangani',
      type: NotificationType.ticketUpdated,
      ticketId: 'TICKET_001',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    TicketNotification(
      id: 'notif_002',
      title: 'Tiket Resolved',
      message: 'Tiket "Email tidak bisa login" sudah diselesaikan',
      type: NotificationType.ticketResolved,
      ticketId: 'TICKET_003',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];
}
