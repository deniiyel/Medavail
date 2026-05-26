import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/notification_model.dart';
import '../../data/services/notification_service.dart';
// lib/presentation/widgets/notification_bell.dart


/// Bell icon with an unread-count badge.
/// Tapping it opens a bottom-sheet notification panel.
///
/// Usage:
///   NotificationBell(recipientId: pharmacyId)   // in pharmacy AppBar
///   NotificationBell(recipientId: userId)        // in user screen
class NotificationBell extends StatelessWidget {
  final String recipientId;
  final Color iconColor;

  const NotificationBell({
    super.key,
    required this.recipientId,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    if (recipientId.isEmpty) return const SizedBox.shrink();

    return StreamBuilder<int>(
      stream: context.read<NotificationService>().streamUnreadCount(recipientId),
      builder: (context, snap) {
        final unread = snap.data ?? 0;
        return IconButton(
          tooltip: 'Notifications',
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                unread > 0
                    ? Icons.notifications_rounded
                    : Icons.notifications_none_rounded,
                color: iconColor,
              ),
              if (unread > 0)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: Color(AppColors.error),
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      unread > 99 ? '99+' : '$unread',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          onPressed: () => _openPanel(context),
        );
      },
    );
  }

  void _openPanel(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _NotificationPanel(recipientId: recipientId),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _NotificationPanel extends StatelessWidget {
  final String recipientId;
  const _NotificationPanel({required this.recipientId});

  @override
  Widget build(BuildContext context) {
    final service = context.read<NotificationService>();

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFDDE3ED),
                borderRadius: BorderRadius.circular(4),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
              child: Row(
                children: [
                  const Icon(Icons.notifications_rounded,
                      color: Color(AppColors.primaryBlue), size: 22),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Notifications',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(AppColors.textPrimary),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => service.markAllAsRead(recipientId),
                    child: const Text(
                      'Mark all read',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(AppColors.primaryBlue),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Notification list
            Expanded(
              child: StreamBuilder<List<NotificationModel>>(
                stream: service.streamNotifications(recipientId),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final notifications = snap.data ?? [];
                  if (notifications.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_none_rounded,
                            size: 56,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No notifications yet',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.separated(
                    controller: controller,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: notifications.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, indent: 70),
                    itemBuilder: (ctx, i) => _NotificationTile(
                      notification: notifications[i],
                      onTap: () {
                        if (!notifications[i].isRead) {
                          service.markAsRead(notifications[i].id);
                        }
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const _NotificationTile({required this.notification, required this.onTap});

  Color get _accentColor {
    switch (notification.type) {
      case NotificationModel.typeReservationConfirmed:
      case NotificationModel.typeReservationAutoConfirmed:
      case NotificationModel.typeReservationReady:
        return const Color(AppColors.success);
      case NotificationModel.typeReservationCancelled:
      case NotificationModel.typeReservationExpired:
        return const Color(AppColors.error);
      case NotificationModel.typeReservationPlaced:
        return const Color(AppColors.primaryBlue);
      default:
        return const Color(AppColors.textSecondary);
    }
  }

  IconData get _icon {
    switch (notification.type) {
      case NotificationModel.typeReservationAutoConfirmed:
        return Icons.flash_on_rounded;
      case NotificationModel.typeReservationConfirmed:
        return Icons.check_circle_rounded;
      case NotificationModel.typeReservationReady:
        return Icons.storefront_rounded;
      case NotificationModel.typeReservationCancelled:
        return Icons.cancel_rounded;
      case NotificationModel.typeReservationExpired:
        return Icons.timer_off_rounded;
      case NotificationModel.typeReservationPlaced:
        return Icons.bookmark_add_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = !notification.isRead;

    return InkWell(
      onTap: onTap,
      child: Container(
        color: unread
            ? const Color(AppColors.primaryBlue).withValues(alpha: 0.04)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon circle
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _accentColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(_icon, color: _accentColor, size: 20),
            ),
            const SizedBox(width: 12),

            // Content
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
                            fontSize: 13,
                            fontWeight: unread
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: const Color(AppColors.textPrimary),
                          ),
                        ),
                      ),
                      if (unread)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(AppColors.primaryBlue),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    notification.body,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(AppColors.textSecondary),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _formatTime(notification.createdAt),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(AppColors.textHint),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('dd MMM, hh:mm a').format(dt);
  }
}
