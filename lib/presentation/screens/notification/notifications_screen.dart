import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/notification_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/notification.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthProvider>().user?.id ?? '';
    final provider = context.watch<NotificationProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (provider.notifications.any((n) => !n.isRead))
            TextButton(
              onPressed: () => provider.markAllAsRead(userId),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.notifications.isEmpty
              ? _buildEmptyState(context)
              : RefreshIndicator(
                  onRefresh: () => provider.loadNotifications(userId),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.notifications.length,
                    itemBuilder: (context, index) {
                      return _NotificationCard(
                        notification: provider.notifications[index],
                        colorIndex: index,
                        onTap: () {
                          provider.markAsRead(provider.notifications[index].id);
                          Navigator.pushNamed(
                            context,
                            '/ticket-detail',
                            arguments: provider.notifications[index].ticketId,
                          );
                        },
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(32),
        decoration: isDark
            ? BoxDecoration(
                color: AppTheme.darkLavender,
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                border: Border.all(
                  color: const Color(0xFF2A2A2A),
                  width: 1.5,
                ),
              )
            : AppTheme.bentoBox(isDark: isDark, colorIndex: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 64,
              color: isDark
                  ? AppTheme.dkLavender
                  : Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No notifications',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final TicketNotification notification;
  final VoidCallback onTap;
  final int colorIndex;

  const _NotificationCard({
    required this.notification,
    required this.onTap,
    required this.colorIndex,
  });

  IconData _iconForType(NotificationType type) {
    switch (type) {
      case NotificationType.ticketCreated:
        return Icons.add_circle_outline;
      case NotificationType.ticketUpdated:
        return Icons.update;
      case NotificationType.ticketAssigned:
        return Icons.person_add_outlined;
      case NotificationType.ticketResolved:
        return Icons.check_circle_outline;
      case NotificationType.commentAdded:
        return Icons.comment_outlined;
    }
  }

  Color _colorForType(NotificationType type) {
    switch (type) {
      case NotificationType.ticketCreated:
        return AppTheme.openColor;
      case NotificationType.ticketUpdated:
        return AppTheme.inProgressColor;
      case NotificationType.ticketAssigned:
        return const Color(0xFF8B7EC8);
      case NotificationType.ticketResolved:
        return AppTheme.resolvedColor;
      case NotificationType.commentAdded:
        return const Color(0xFF6BA3A8);
    }
  }

  Color _colorForTypeDark(NotificationType type) {
    switch (type) {
      case NotificationType.ticketCreated:
        return AppTheme.dkPeriwinkle;
      case NotificationType.ticketUpdated:
        return AppTheme.dkLavender;
      case NotificationType.ticketAssigned:
        return const Color(0xFFB5AAFF);
      case NotificationType.ticketResolved:
        return AppTheme.dkMintGreen;
      case NotificationType.commentAdded:
        return AppTheme.dkSky;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? _colorForTypeDark(notification.type) : _colorForType(notification.type);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: isDark
          ? BoxDecoration(
              color: AppTheme.darkSurface,
              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
              border: Border.all(
                color: const Color(0xFF2A2A2A),
                width: 1.5,
              ),
            )
          : AppTheme.bentoBox(isDark: isDark, colorIndex: colorIndex),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                border: Border.all(
                  color: isDark ? const Color(0xFFE0E0E0) : AppTheme.black,
                  width: 2,
                ),
              ),
              child: Icon(_iconForType(notification.type), color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppTheme.errorColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.message,
                    style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    DateFormat('MMM dd, yyyy HH:mm').format(notification.createdAt),
                    style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.7)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
