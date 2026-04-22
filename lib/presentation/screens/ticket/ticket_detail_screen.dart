import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/ticket.dart';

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
          if (authProvider.canManageTickets && ticket.assignedTo == null)
            IconButton(
              icon: const Icon(Icons.person_add),
              tooltip: 'Assign to me',
              onPressed: () async {
                await ticketProvider.assignTicket(ticket.id, authProvider.user!.id);
              },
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
    return Row(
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
          color: status.color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: status.color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, size: 8, color: status.color),
            const SizedBox(width: 6),
            Text(
              status.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: status.color,
              ),
            ),
            if (canManage) ...[
              const SizedBox(width: 4),
              Icon(Icons.arrow_drop_down, size: 16, color: status.color),
            ],
          ],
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
                    tileColor: status.color.withOpacity(0.08),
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
                      await ticketProvider.updateTicketStatus(ticket.id, status);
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildDetailRow('Category', ticket.category, Icons.folder_outlined),
            const Divider(height: 16),
            _buildDetailRow('Priority', ticket.priority.label, Icons.flag_outlined,
                valueColor: ticket.priority.color),
            const Divider(height: 16),
            _buildDetailRow(
              'Created',
              DateFormat('MMM dd, yyyy HH:mm').format(ticket.createdAt),
              Icons.calendar_today_outlined,
            ),
            if (ticket.assignedTo != null) ...[
              const Divider(height: 16),
              _buildDetailRow('Assigned To', ticket.assignedTo!, Icons.person_outline),
            ],
            if (ticket.resolvedAt != null) ...[
              const Divider(height: 16),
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
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: valueColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionCard(BuildContext context, Ticket ticket) {
    return Card(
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
    return Card(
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
    final isImage = _isImageUrl(attachment);
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => _showFullScreenImage(context, attachment),
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: colorScheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: isImage
            ? Image.network(
                attachment,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildFilePlaceholder(context, attachment),
                loadingBuilder: (_, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                },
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
        Icon(icon, size: 32, color: Colors.grey),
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

  void _showFullScreenImage(BuildContext context, String url) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            title: Text(url.split('/').last, style: const TextStyle(fontSize: 14)),
          ),
          body: Center(
            child: InteractiveViewer(
              child: Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.white54, size: 64),
                loadingBuilder: (_, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(child: CircularProgressIndicator(color: Colors.white));
                },
              ),
            ),
          ),
        ),
      ),
    );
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
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'No comments yet',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          ...ticket.comments.map((comment) => _buildCommentCard(context, comment)),
      ],
    );
  }

  Widget _buildCommentCard(BuildContext context, dynamic comment) {
    final isMe = comment.userId == context.read<AuthProvider>().user?.id;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: isMe
                      ? Theme.of(context).colorScheme.primaryContainer
                      : Colors.grey.shade200,
                  child: Icon(
                    Icons.person,
                    size: 16,
                    color: isMe
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey,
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
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isMe)
                  Icon(Icons.check_circle, size: 16, color: Colors.grey.shade400),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              comment.content,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentInput() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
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
                  fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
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
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white, size: 20),
                onPressed: _addComment,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
