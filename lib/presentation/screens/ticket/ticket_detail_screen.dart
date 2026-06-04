import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../providers/notification_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/ticket.dart';
import '../../../domain/entities/notification.dart';

class TicketDetailScreen extends StatefulWidget {
  final String ticketId;

  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TicketProvider>().loadTicketById(widget.ticketId);
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) return;

    final authProvider = context.read<AuthProvider>();
    final ticketProvider = context.read<TicketProvider>();

    final success = await ticketProvider.addComment(
      widget.ticketId,
      authProvider.user!.id,
      authProvider.user!.fullName,
      _commentController.text.trim(),
    );

    if (success && mounted) {
      final notificationProvider = context.read<NotificationProvider>();
      final ticket = ticketProvider.selectedTicket!;

      if (authProvider.user!.id != ticket.createdBy) {
        await notificationProvider.createNotification(
          userId: ticket.createdBy,
          title: 'Komentar Baru',
          message: '${authProvider.user!.fullName} menambahkan komentar pada tiket "${ticket.title}".',
          type: NotificationType.commentAdded,
          ticketId: ticket.id,
        );
      }
      if (ticket.assignedTo != null && authProvider.user!.id != ticket.assignedTo) {
        await notificationProvider.createNotification(
          userId: ticket.assignedTo!,
          title: 'Komentar Baru',
          message: '${authProvider.user!.fullName} menambahkan komentar pada tiket "${ticket.title}".',
          type: NotificationType.commentAdded,
          ticketId: ticket.id,
        );
      }

      _commentController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final ticketProvider = context.watch<TicketProvider>();
    final ticket = ticketProvider.selectedTicket;

    if (ticketProvider.isLoading || ticket == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ticket Details'),
        actions: [
          if (authProvider.isAdmin && ticket.assignedTo == null)
            IconButton(
              icon: const Icon(Icons.person_add),
              tooltip: 'Assign to Helpdesk',
              onPressed: () => _showHelpdeskPicker(context, ticket),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, ticket),
                  const SizedBox(height: 16),
                  _buildDetailsCard(context, ticket),
                  const SizedBox(height: 16),
                  _buildDescriptionCard(context, ticket),
                  const SizedBox(height: 16),
                  if (ticket.attachments.isNotEmpty)
                    _buildAttachmentsCard(context, ticket),
                  if (ticket.attachments.isNotEmpty)
                    const SizedBox(height: 16),
                  if (ticket.history.isNotEmpty)
                    _buildTimelineCard(context, ticket),
                  if (ticket.history.isNotEmpty)
                    const SizedBox(height: 16),
                  _buildCommentsSection(context, ticket),
                ],
              ),
            ),
          ),
          if (ticket.status != TicketStatus.closed && ticket.status != TicketStatus.resolved)
            _buildCommentInput(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Ticket ticket) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: isDark
          ? BoxDecoration(
              color: const Color(0xFF1C1B1B),
              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
              border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
            )
          : AppTheme.bentoBox(isDark: isDark, colorIndex: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ticket.id,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ticket.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          _buildStatusChip(context, ticket),
        ],
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, Ticket ticket) {
    final canManage = context.read<AuthProvider>().canManageTickets;
    final status = ticket.status;

    return GestureDetector(
      onTap: canManage
          ? () => _showStatusPicker(context, ticket)
          : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: status.color,
          borderRadius: BorderRadius.circular(AppTheme.borderRadius),
          border: Border.all(
            color: status.color,
            width: AppTheme.borderWidth,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.circle, size: 8, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              status.label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            if (canManage) ...[
              const SizedBox(width: 4),
              const Icon(Icons.arrow_drop_down, size: 16, color: Colors.white),
            ],
          ],
        ),
      ),
    );
  }

  void _showHelpdeskPicker(BuildContext context, Ticket ticket) async {
    final authProvider = context.read<AuthProvider>();
    final ticketProvider = context.read<TicketProvider>();

    final helpdeskUsers = await authProvider.getHelpdeskUsers();

    if (!mounted) return;
    if (helpdeskUsers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No helpdesk staff available')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Assign to Helpdesk',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ...helpdeskUsers.map((user) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    tileColor: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(Icons.headset_mic, color: Theme.of(context).colorScheme.primary, size: 20),
                    ),
                    title: Text(user.fullName),
                    subtitle: Text(user.email),
                    onTap: () {
                      Navigator.pop(context);
                      ticketProvider.assignTicket(ticket.id, user.id);
                      context.read<NotificationProvider>().createNotification(
                        userId: user.id,
                        title: 'Tiket Ditugaskan',
                        message: 'Admin menugaskan tiket "${ticket.title}" kepada Anda.',
                        type: NotificationType.ticketAssigned,
                        ticketId: ticket.id,
                      );
                    },
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _showStatusPicker(BuildContext context, Ticket ticket) {
    final ticketProvider = context.read<TicketProvider>();
    final otherStatuses = TicketStatus.values.where((s) => s != ticket.status).toList();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Change Status',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ...otherStatuses.map((status) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    tileColor: status.color.withValues(alpha: 0.08),
                    leading: Icon(Icons.circle, color: status.color),
                    title: Text('Mark as ${status.label}'),
                    trailing: Text(
                      'Currently: ${ticket.status.label}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    onTap: () async {
                      Navigator.pop(context);
                      final success = await ticketProvider.updateTicketStatus(ticket.id, status);
                      if (success) {
                        final notifProvider = context.read<NotificationProvider>();
                        await notifProvider.createNotification(
                          userId: ticket.createdBy,
                          title: 'Status Tiket Diubah',
                          message: 'Tiket "${ticket.title}" statusnya berubah menjadi ${status.label}.',
                          type: NotificationType.ticketUpdated,
                          ticketId: ticket.id,
                        );
                        if (ticket.assignedTo != null) {
                          await notifProvider.createNotification(
                            userId: ticket.assignedTo!,
                            title: 'Status Tiket Diubah',
                            message: 'Tiket "${ticket.title}" statusnya berubah menjadi ${status.label}.',
                            type: NotificationType.ticketUpdated,
                            ticketId: ticket.id,
                          );
                        }
                      }
                    },
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailsCard(BuildContext context, Ticket ticket) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = isDark
        ? const Color(0xFF2A2A2A)
        : const Color(0xFF000000);
    final dividerThickness = isDark ? 1.0 : 1.5;
    return Container(
      decoration: isDark
          ? BoxDecoration(
              color: AppTheme.darkMint,
              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
              border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
            )
          : AppTheme.bentoBox(isDark: isDark, colorIndex: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildDetailRow('Category', ticket.category, Icons.folder_outlined),
            Divider(color: dividerColor, thickness: dividerThickness, height: 24),
            _buildDetailRow('Priority', ticket.priority.label, Icons.flag_outlined,
                valueColor: ticket.priority.color),
            Divider(color: dividerColor, thickness: dividerThickness, height: 24),
            _buildDetailRow(
              'Created',
              DateFormat('MMM dd, yyyy HH:mm').format(ticket.createdAt),
              Icons.calendar_today_outlined,
            ),
            if (ticket.assignedTo != null) ...[
              Divider(color: dividerColor, thickness: dividerThickness, height: 24),
              Builder(builder: (context) {
                final assignActivity = ticket.history.where((h) => h.type == TicketActivityType.assigned).lastOrNull;
                final assignedName = assignActivity?.assignedToName;
                return _buildDetailRow(
                  'Assigned To',
                  assignedName ?? ticket.assignedTo!,
                  Icons.person_outline,
                );
              }),
            ],
            if (ticket.resolvedAt != null) ...[
              Divider(color: dividerColor, thickness: dividerThickness, height: 24),
              _buildDetailRow(
                'Resolved',
                DateFormat('MMM dd, yyyy HH:mm').format(ticket.resolvedAt!),
                Icons.check_circle_outline,
                valueColor: AppTheme.resolvedColor,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon,
      {Color? valueColor}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 20, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: valueColor ?? colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionCard(BuildContext context, Ticket ticket) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: isDark
          ? BoxDecoration(
              color: AppTheme.darkLemon,
              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
              border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
            )
          : AppTheme.bentoBox(isDark: isDark, colorIndex: 5),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Description',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              ticket.description,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentsCard(BuildContext context, Ticket ticket) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: isDark
          ? BoxDecoration(
              color: AppTheme.darkPeach,
              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
              border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
            )
          : AppTheme.bentoBox(isDark: isDark, colorIndex: 7),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Attachments (${ticket.attachments.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: ticket.attachments.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final attachment = ticket.attachments[index];
                  return _buildAttachmentThumbnail(context, attachment);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentThumbnail(BuildContext context, String attachment) {
    final isNetworkImage = _isImageUrl(attachment);
    final isLocalImage = _isLocalImagePath(attachment);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => _showFullScreenImage(context, attachment),
      child: Container(
        width: 100,
        height: 100,
        decoration: AppTheme.bentoBox(isDark: isDark, colorIndex: 0, shadow: false),
        clipBehavior: Clip.antiAlias,
        child: isNetworkImage
            ? Image.network(
                attachment,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildFilePlaceholder(context, attachment),
                loadingBuilder: (_, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                },
              )
            : isLocalImage
                ? Image.file(
                    File(attachment),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildFilePlaceholder(context, attachment),
                  )
                : _buildFilePlaceholder(context, attachment),
      ),
    );
  }

  Widget _buildFilePlaceholder(BuildContext context, String attachment) {
    final fileName = attachment.split('/').last;
    final ext = fileName.contains('.') ? fileName.split('.').last.toLowerCase() : '';
    final IconData icon;
    if (['pdf'].contains(ext)) {
      icon = Icons.picture_as_pdf;
    } else if (['doc', 'docx'].contains(ext)) {
      icon = Icons.description;
    } else if (['xls', 'xlsx'].contains(ext)) {
      icon = Icons.table_chart;
    } else {
      icon = Icons.insert_drive_file;
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 32, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            fileName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10),
          ),
        ),
      ],
    );
  }

  bool _isImageUrl(String path) {
    final lower = path.toLowerCase();
    return lower.startsWith('http') &&
        (lower.contains('.jpg') || lower.contains('.jpeg') || lower.contains('.png') || lower.contains('.gif') || lower.contains('.webp') || lower.contains('picsum'));
  }

  bool _isLocalImagePath(String path) {
    final lower = path.toLowerCase();
    return path.startsWith('/') &&
        (lower.endsWith('.jpg') || lower.endsWith('.jpeg') || lower.endsWith('.png') || lower.endsWith('.gif') || lower.endsWith('.webp'));
  }

  void _showFullScreenImage(BuildContext context, String path) {
    final isNetwork = _isImageUrl(path);
    final isLocal = _isLocalImagePath(path);
    final isImage = isNetwork || isLocal;

    if (!isImage) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            title: Text(path.split('/').last, style: const TextStyle(fontSize: 14)),
          ),
          body: Center(
            child: InteractiveViewer(
              child: isNetwork
                  ? Image.network(
                      path,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.white54, size: 64),
                      loadingBuilder: (_, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(child: CircularProgressIndicator(color: Colors.white));
                      },
                    )
                  : Image.file(
                      File(path),
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.white54, size: 64),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineCard(BuildContext context, Ticket ticket) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: isDark
          ? BoxDecoration(
              color: AppTheme.darkSkyBlue,
              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
              border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
            )
          : AppTheme.bentoBox(isDark: isDark, colorIndex: 2),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Riwayat Aktivitas',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...ticket.history.asMap().entries.map((entry) {
              final index = entry.key;
              final activity = entry.value;
              final isLast = index == ticket.history.length - 1;
              return _buildTimelineItem(context, activity, isLast);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(BuildContext context, TicketActivity activity, bool isLast) {
    final iconData = _getActivityIcon(activity.type);
    final iconColor = _getActivityColor(activity.type);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final borderColor = isDark ? const Color(0xFF2A2A2A) : const Color(0xFF000000);

    // In dark mode, tint the icon container with a dimmed version of the activity color
    final iconContainerColor = isDark
        ? Color.lerp(const Color(0xFF1C1B1B), iconColor, 0.3)
        : iconColor;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: iconContainerColor,
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    border: Border.all(
                      color: borderColor,
                      width: isDark ? 1.0 : AppTheme.borderWidth,
                    ),
                  ),
                  child: Icon(iconData, size: 16, color: isDark ? iconColor : Colors.white),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isDark ? const Color(0xFF555555) : const Color(0xFFD0D0D0),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.description,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${activity.performedByName}  -  ${DateFormat('MMM dd, HH:mm').format(activity.timestamp)}',
                    style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getActivityIcon(TicketActivityType type) {
    switch (type) {
      case TicketActivityType.created:       return Icons.add_circle_outline;
      case TicketActivityType.assigned:      return Icons.person_add_alt_1;
      case TicketActivityType.statusChanged: return Icons.swap_horiz;
      case TicketActivityType.commented:     return Icons.chat_bubble_outline;
      case TicketActivityType.closed:        return Icons.check_circle_outline;
    }
  }

  Color _getActivityColor(TicketActivityType type) {
    switch (type) {
      case TicketActivityType.created:       return AppTheme.skyBlue;
      case TicketActivityType.assigned:      return AppTheme.lavender;
      case TicketActivityType.statusChanged: return AppTheme.peach;
      case TicketActivityType.commented:     return AppTheme.mint;
      case TicketActivityType.closed:        return AppTheme.successColor;
    }
  }

  Widget _buildCommentsSection(BuildContext context, Ticket ticket) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Comments (${ticket.comments.length})',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (ticket.comments.isEmpty)
          _buildNoCommentsState(context)
        else
          ...ticket.comments.asMap().entries.map((entry) =>
              _buildCommentCard(context, entry.value, entry.key)),
      ],
    );
  }

  Widget _buildNoCommentsState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: isDark
          ? BoxDecoration(
              color: AppTheme.darkSurface,
              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
              border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
            )
          : AppTheme.bentoBox(isDark: isDark, colorIndex: 8),
      child: Center(
        child: Text(
          'No comments yet',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildCommentCard(BuildContext context, dynamic comment, int index) {
    final isMe = comment.userId == context.read<AuthProvider>().user?.id;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.bentoColor(index, false),
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        border: Border.all(
          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFF000000),
          width: isDark ? 1.5 : AppTheme.borderWidth,
        ),
        boxShadow: isDark ? null : AppTheme.stickerShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: isMe
                    ? colorScheme.primaryContainer
                    : AppTheme.bentoColor((index + 3) % 10, isDark),
                child: Icon(
                  Icons.person,
                  size: 16,
                  color: isMe
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comment.userName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      DateFormat('MMM dd, HH:mm').format(comment.createdAt),
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (isMe)
                Icon(Icons.check_circle, size: 16, color: colorScheme.onSurfaceVariant),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            comment.content,
            style: const TextStyle(fontSize: 14, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentInput() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.bentoColor(2, false),
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFF000000),
            width: AppTheme.borderWidth,
          ),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _commentController,
                decoration: InputDecoration(
                  hintText: 'Add a comment...',
                  filled: true,
                  fillColor: isDark ? AppTheme.darkSurface : AppTheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    borderSide: BorderSide(
                      color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFF000000),
                      width: 1.5,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    borderSide: BorderSide(
                      color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFF000000),
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                maxLines: null,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _addComment(),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppTheme.dkMintGreen : const Color(0xFFBDFF00),
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                border: Border.all(
                  color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFF000000),
                  width: AppTheme.borderWidth,
                ),
                boxShadow: isDark ? null : AppTheme.stickerShadow,
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.send,
                  size: 20,
                  color: Colors.black,
                ),
                onPressed: _addComment,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
