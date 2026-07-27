import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/mock_notifications.dart';
import 'notifications_screen.dart';

class NotificationDetailScreen extends StatelessWidget {
  const NotificationDetailScreen({super.key, required this.notificationId});

  final String notificationId;

  @override
  Widget build(BuildContext context) {
    final notification = findMockNotification(notificationId);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const _NotificationGradientBackground(),
          SafeArea(
            child: notification == null
                ? const Center(child: Text('Notification not found.'))
                : _NotificationDetailContent(
                    title: notification.title,
                    dateTime: notification.formattedDate,
                    description: notification.description,
                  ),
          ),
          const Positioned(
            left: 22,
            right: 22,
            bottom: 0,
            child: SafeArea(child: _NotificationDoneButton()),
          ),
        ],
      ),
    );
  }
}

class _NotificationGradientBackground extends StatelessWidget {
  const _NotificationGradientBackground();

  @override
  Widget build(BuildContext context) {
    return const Positioned.fill(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-0.95, -0.22),
              radius: 1.12,
              colors: [Color(0x55B05CFF), Color(0x2DFF6CB7), Color(0x00FFFFFF)],
              stops: [0, 0.45, 1],
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.74, 0.28),
                radius: 0.9,
                colors: [
                  Color(0x42FF8F70),
                  Color(0x228B5CF6),
                  Color(0x00FFFFFF),
                ],
                stops: [0, 0.52, 1],
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFFFFFF),
                    Color(0x00FFFFFF),
                    Color(0xFFFFFFFF),
                  ],
                  stops: [0, 0.52, 1],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationDetailContent extends StatefulWidget {
  const _NotificationDetailContent({
    required this.title,
    required this.dateTime,
    required this.description,
  });

  final String title;
  final String dateTime;
  final String description;

  @override
  State<_NotificationDetailContent> createState() =>
      _NotificationDetailContentState();
}

class _NotificationDetailContentState extends State<_NotificationDetailContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _timer = Timer(const Duration(milliseconds: 60), _controller.forward);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 28, 28, 112),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final progress = Curves.easeOutCubic.transform(_controller.value);

            return Opacity(
              opacity: progress,
              child: Transform.translate(
                offset: Offset(0, 24 * (1 - progress)),
                child: child,
              ),
            );
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  textAlign: TextAlign.start,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF111318),
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.dateTime,
                  textAlign: TextAlign.start,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF111318).withValues(alpha: 0.48),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 42),
                Text(
                  widget.description,
                  textAlign: TextAlign.start,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF111318).withValues(alpha: 0.68),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationDoneButton extends StatelessWidget {
  const _NotificationDoneButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SizedBox(
        height: 56,
        child: FilledButton(
          onPressed: () => context.pop(),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF111318),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
          child: const Text('Done'),
        ),
      ),
    );
  }
}
