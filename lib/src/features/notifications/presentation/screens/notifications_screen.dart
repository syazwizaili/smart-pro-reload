import 'package:flutter/material.dart';
import 'package:flutter_custom_icons/flutter_custom_icons.dart';
import 'package:go_router/go_router.dart';

import '../../data/mock_notifications.dart';
import '../../domain/entities/notification_record.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _listController;

  @override
  void initState() {
    super.initState();
    _listController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 980),
    )..forward();
  }

  @override
  void dispose() {
    _listController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(FluentIcons.arrow_left_2),
          tooltip: 'Back',
        ),
        title: Text(
          'Notifications',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF111318),
            fontSize: 14,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
        children: [
          for (var index = 0; index < mockNotifications.length; index++) ...[
            _AnimatedNotificationTile(
              animation: _listController,
              index: index,
              notification: mockNotifications[index],
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _AnimatedNotificationTile extends StatelessWidget {
  const _AnimatedNotificationTile({
    required this.animation,
    required this.index,
    required this.notification,
  });

  final Animation<double> animation;
  final int index;
  final NotificationRecord notification;

  @override
  Widget build(BuildContext context) {
    final start = (index * 0.09).clamp(0.0, 0.82).toDouble();
    final end = (start + 0.48).clamp(start + 0.01, 1.0).toDouble();

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final rawProgress = ((animation.value - start) / (end - start))
            .clamp(0.0, 1.0)
            .toDouble();
        final progress = Curves.easeOutCubic.transform(rawProgress);

        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, 28 * (1 - progress)),
            child: child,
          ),
        );
      },
      child: _NotificationTile(notification: notification),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification});

  final NotificationRecord notification;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF7F8FB),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => context.push('/notifications/${notification.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: notification.isRead
                      ? const Color(0xFFEFEFF4)
                      : const Color(0xFFF2E8FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  FluentIcons.notification,
                  color: notification.isRead
                      ? const Color(0xFF6B7280)
                      : const Color(0xFF7C3AED),
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: const Color(0xFF111318),
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0,
                                ),
                          ),
                        ),
                        if (!notification.isRead) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF7C3AED),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      notification.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF111318).withValues(alpha: 0.55),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0,
                        height: 1.32,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      notification.formattedDate,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF111318).withValues(alpha: 0.38),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                FluentIcons.arrow_right_3,
                color: Color(0xFF9EA3AF),
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension NotificationPresentation on NotificationRecord {
  String get formattedDate {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[createdAt.month - 1];
    final hour = createdAt.hour.toString().padLeft(2, '0');
    final minute = createdAt.minute.toString().padLeft(2, '0');

    return '${createdAt.day} $month ${createdAt.year}, $hour:$minute';
  }
}
