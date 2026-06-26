import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/onboarding/onboarding_screen.dart';
import '../../features/permissions/permission_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/chunk_explorer/chunk_explorer_screen.dart';
import '../../features/chunk_explorer/chunk_detail_screen.dart';
import '../../features/fraud_log/fraud_log_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/admin/admin_screen.dart';
import '../providers/providers.dart';

/// Route names for the app.
class AppRoutes {
  AppRoutes._();

  static const String onboarding = '/onboarding';
  static const String permissions = '/permissions';
  static const String dashboard = '/dashboard';
  static const String chunks = '/chunks';
  static const String chunkDetail = '/chunks/detail';
  static const String fraudLog = '/fraud-log';
  static const String settings = '/settings';
  static const String admin = '/admin';
}

/// GoRouter configuration provider.
final appRouterProvider = Provider<GoRouter>((ref) {
  final isOnboarded = ref.watch(isOnboardedProvider);

  return GoRouter(
    initialLocation: isOnboarded ? AppRoutes.dashboard : AppRoutes.onboarding,
    debugLogDiagnostics: false,
    routes: [
      // Onboarding
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const OnboardingScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),

      // Permissions
      GoRoute(
        path: AppRoutes.permissions,
        name: 'permissions',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const PermissionScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
            child: child,
          ),
        ),
      ),

      // Dashboard (Home)
      GoRoute(
        path: AppRoutes.dashboard,
        name: 'dashboard',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const DashboardScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),

      // Chunk Explorer
      GoRoute(
        path: AppRoutes.chunks,
        name: 'chunks',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const ChunkExplorerScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
            child: child,
          ),
        ),
      ),

      // Chunk Detail
      GoRoute(
        path: '${AppRoutes.chunkDetail}/:chunkId',
        name: 'chunk-detail',
        pageBuilder: (context, state) {
          final chunkId = state.pathParameters['chunkId']!;
          return CustomTransitionPage(
            key: state.pageKey,
            child: ChunkDetailScreen(chunkId: chunkId),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) =>
                    SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                  parent: animation, curve: Curves.easeInOut)),
              child: child,
            ),
          );
        },
      ),

      // Fraud Log
      GoRoute(
        path: AppRoutes.fraudLog,
        name: 'fraud-log',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const FraudLogScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
            child: child,
          ),
        ),
      ),

      // Settings
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const SettingsScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
            child: child,
          ),
        ),
      ),

      // Admin
      GoRoute(
        path: AppRoutes.admin,
        name: 'admin',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const AdminScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
            child: child,
          ),
        ),
      ),
    ],

    // Error page
    errorPageBuilder: (context, state) => MaterialPage(
      child: Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Color(0xFFEF4444)),
              const SizedBox(height: 16),
              Text(
                'Page not found',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                state.uri.toString(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.dashboard),
                child: const Text('Go Home'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
});
