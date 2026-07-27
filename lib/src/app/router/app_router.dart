import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/onboarding/presentation/screens/phone_number_screen.dart';
import '../../features/transactions/presentation/screens/transaction_receipt_screen.dart';
import '../../features/welcome/presentation/screens/welcome_screen.dart';

enum AppRoute {
  welcome('/'),
  phoneNumber('/phone-number'),
  dashboard('/dashboard'),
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
        path: AppRoute.transactionReceipt.path,
        name: AppRoute.transactionReceipt.name,
        pageBuilder: (context, state) {
          return CustomTransitionPage<void>(
            key: state.pageKey,
            transitionDuration: const Duration(milliseconds: 420),
            reverseTransitionDuration: const Duration(milliseconds: 320),
            child: TransactionReceiptScreen(
              transactionId: state.pathParameters['transactionId'] ?? '',
            ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  final curve = CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                    reverseCurve: Curves.easeInCubic,
                  );

                  return FadeTransition(
                    opacity: curve,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.035),
                        end: Offset.zero,
                      ).animate(curve),
                      child: ScaleTransition(
                        scale: Tween<double>(
                          begin: 0.985,
                          end: 1,
                        ).animate(curve),
                        child: child,
                      ),
                    ),
                  );
                },
          );
        },
      ),
    ],
  );
});
