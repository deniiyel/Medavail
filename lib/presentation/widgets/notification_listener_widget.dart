import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/notification_model.dart';
import '../../data/services/notification_service.dart';
// lib/presentation/widgets/notification_listener_widget.dart


/// Wrap any screen with this widget to receive real-time in-app popup banners
/// whenever a new notification document appears for [recipientId].
///
/// How it works:
///   1. On first stream emission → records all existing IDs as "already seen"
///      (no popup for old notifications).
///   2. On every subsequent emission → compares IDs; any new unread one triggers
///      an animated banner at the top of the screen.
class NotificationListenerWidget extends StatefulWidget {
  final String recipientId;
  final Widget child;

  const NotificationListenerWidget({
    super.key,
    required this.recipientId,
    required this.child,
  });

  @override
  State<NotificationListenerWidget> createState() =>
      _NotificationListenerWidgetState();
}

class _NotificationListenerWidgetState
    extends State<NotificationListenerWidget> {
  StreamSubscription<List<NotificationModel>>? _sub;
  final Set<String> _seenIds = {};
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.recipientId.isEmpty) return;

    _sub = context
        .read<NotificationService>()
        .streamNotifications(widget.recipientId)
        .listen(_onNotifications);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _onNotifications(List<NotificationModel> notifications) {
    if (!_initialized) {
      // First batch — seed the known set so old notifications don't popup
      _seenIds.addAll(notifications.map((n) => n.id));
      _initialized = true;
      return;
    }

    for (final n in notifications) {
      if (!_seenIds.contains(n.id)) {
        _seenIds.add(n.id);
        if (!n.isRead) {
          _showBanner(n);
        }
      }
    }
  }

  void _showBanner(NotificationModel notification) {
    if (!mounted) return;

    // Use an OverlayEntry so the banner floats above everything
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _NotificationBanner(
        notification: notification,
        onDismiss: () {
          if (entry.mounted) entry.remove();
        },
      ),
    );

    Overlay.of(context).insert(entry);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// ─────────────────────────────────────────────────────────────────────────────
// Animated popup banner
// ─────────────────────────────────────────────────────────────────────────────

class _NotificationBanner extends StatefulWidget {
  final NotificationModel notification;
  final VoidCallback onDismiss;

  const _NotificationBanner({
    required this.notification,
    required this.onDismiss,
  });

  @override
  State<_NotificationBanner> createState() => _NotificationBannerState();
}

class _NotificationBannerState extends State<_NotificationBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<Offset> _slideAnim;
  late final Animation<double> _fadeAnim;
  Timer? _autoTimer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);

    _ctrl.forward();

    // Auto-dismiss after 4 seconds
    _autoTimer = Timer(const Duration(seconds: 4), _dismiss);
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _dismiss() async {
    if (!mounted) return;
    await _ctrl.reverse();
    widget.onDismiss();
  }

  Color get _accentColor {
    switch (widget.notification.type) {
      case NotificationModel.typeReservationConfirmed:
      case NotificationModel.typeReservationAutoConfirmed:
      case NotificationModel.typeReservationReady:
        return const Color(AppColors.success);
      case NotificationModel.typeReservationCancelled:
      case NotificationModel.typeReservationExpired:
        return const Color(AppColors.error);
      default:
        return const Color(AppColors.primaryBlue);
    }
  }

  IconData get _icon => widget.notification.icon;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Positioned(
      top: topPadding + 8,
      left: 16,
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: GestureDetector(
              onTap: _dismiss,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _accentColor.withValues(alpha: 0.25),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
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

                    // Text
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.notification.title,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(AppColors.textPrimary),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.notification.body,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(AppColors.textSecondary),
                              height: 1.4,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    // Dismiss X
                    GestureDetector(
                      onTap: _dismiss,
                      child: const Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: Color(AppColors.textHint),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
