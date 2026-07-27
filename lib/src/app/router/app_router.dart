import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/notifications/presentation/screens/notification_detail_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/onboarding/presentation/screens/phone_number_screen.dart';
import '../../features/reload/presentation/screens/reload_screen.dart';
import '../../features/transactions/presentation/screens/transaction_receipt_screen.dart';
import '../../features/welcome/presentation/screens/welcome_screen.dart';

enum AppRoute {
  welcome('/'),
  phoneNumber('/phone-number'),
  dashboard('/dashboard'),
  reload('/reload'),
  notifications('/notifications'),
  notificationDetail('/notifications/:notificationId'),
  transactionReceipt('/transactions/:transactionId');

  const AppRoute(this.path);

  final String path;
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoute.welcome.path,
    routes: [
      GoRoute(
        path: AppRoute.welcome.path,
        name: AppRoute.welcome.name,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoute.phoneNumber.path,
        name: AppRoute.phoneNumber.name,
        pageBuilder: (context, state) {
          return NoTransitionPage<void>(
            key: state.pageKey,
            child: const PhoneNumberScreen(),
          );
        },
      ),
      GoRoute(
        path: AppRoute.dashboard.path,
        name: AppRoute.dashboard.name,
        pageBuilder: (context, state) {
          return NoTransitionPage<void>(
            key: state.pageKey,
            child: const DashboardScreen(),
          );
        },
      ),
      GoRoute(
        path: AppRoute.reload.path,
        name: AppRoute.reload.name,
        pageBuilder: (context, state) {
          return _softTransitionPage(
            key: state.pageKey,
            child: const ReloadScreen(),
          );
        },
      ),
      GoRoute(
        path: AppRoute.notifications.path,
        name: AppRoute.notifications.name,
        pageBuilder: (context, state) {
          return _softTransitionPage(
            key: state.pageKey,
            child: const NotificationsScreen(),
          );
        },
      ),
      GoRoute(
        path: AppRoute.notificationDetail.path,
        name: AppRoute.notificationDetail.name,
        pageBuilder: (context, state) {
          return _softTransitionPage(
            key: state.pageKey,
            child: NotificationDetailScreen(
              notificationId: state.pathParameters['notificationId'] ?? '',
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoute.transactionReceipt.path,
        name: AppRoute.transactionReceipt.name,
        pageBuilder: (context, state) {
          return _softTransitionPage(
            key: state.pageKey,
            child: TransactionReceiptScreen(
              transactionId: state.pathParameters['transactionId'] ?? '',
              doneLocation: state.uri.queryParameters['done'],
            ),
          );
        },
      ),
    ],
  );
});

CustomTransitionPage<void> _softTransitionPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );

      return FadeTransition(
        opacity: curve,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.02),
            end: Offset.zero,
          ).animate(curve),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.985, end: 1).animate(curve),
            child: child,
          ),
        ),
      );
    },
  );
}
