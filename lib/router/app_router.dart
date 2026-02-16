import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:syndrok/core/widgets/shell_screen.dart';

import 'package:syndrok/features/OpenUp/presentation/vent_screen.dart';
import 'package:syndrok/features/auth/presentation/auth_providers.dart';
import 'package:syndrok/features/auth/presentation/auth_state.dart';
import 'package:syndrok/features/auth/presentation/forgot_password_screen.dart';
import 'package:syndrok/features/auth/presentation/login_screen.dart';
import 'package:syndrok/features/auth/presentation/reset_password_screen.dart';
import 'package:syndrok/features/auth/presentation/signup_screen.dart';
import 'package:syndrok/features/auth/presentation/splash_screen.dart';

import 'package:syndrok/features/breath/presentation/breath_screen.dart';
import 'package:syndrok/features/chat/presentation/chat_screen.dart';
import 'package:syndrok/features/chat/presentation/threads_list_screen.dart';

import 'package:syndrok/features/home/presentation/home_screen.dart';

import 'package:syndrok/features/mood/presentation/mood_checkin_screen.dart';
import 'package:syndrok/features/mood/presentation/mood_history_screen.dart';
import 'package:syndrok/features/mood/presentation/mood_insights_screen.dart';

import 'package:syndrok/features/onboarding/presentation/onboarding_providers.dart';
import 'package:syndrok/features/onboarding/presentation/onboarding_screen.dart';

import 'package:syndrok/features/profile/presentation/profile_screen.dart';

import 'package:syndrok/features/settings/presentation/feedback_screen.dart';
import 'package:syndrok/features/settings/presentation/privacy_screen.dart';
import 'package:syndrok/features/settings/presentation/settings_screen.dart';
import 'package:syndrok/features/settings/presentation/terms_screen.dart';

import 'package:syndrok/features/voice/presentation/voice_chat_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorHomeKey = GlobalKey<NavigatorState>();
final _shellNavigatorMoodKey = GlobalKey<NavigatorState>();
final _shellNavigatorSettingsKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final authStatus = ref.watch(authStatusProvider);

  // onboarding refresh
  ref.watch(needsOnboardingProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    debugLogDiagnostics: true,

    redirect: (context, state) {
      final location = state.uri.path;

      // Booting
      if (authStatus == AuthStatus.unknown) {
        return location == '/' ? null : '/';
      }

      // Not logged in
      if (authStatus == AuthStatus.unauthenticated) {
        final allowedRoutes = [
          '/login',
          '/signup',
          '/forgot-password',
          '/reset-password',
        ];

        return allowedRoutes.contains(location) ? null : '/login';
      }

      // Logged in
      if (authStatus == AuthStatus.authenticated) {
        final onboardingAsync = ref.read(needsOnboardingProvider);

        if (onboardingAsync.isLoading) {
          return location == '/' ? null : '/';
        }

        final needsOnboarding = onboardingAsync.value ?? true;

        if (needsOnboarding) {
          return location == '/onboarding' ? null : '/onboarding';
        }

        // if onboarding done, block auth pages
        if (location == '/' ||
            location == '/login' ||
            location == '/signup' ||
            location == '/onboarding') {
          return '/home';
        }

        return null;
      }

      return null;
    },

    routes: [
      // SPLASH
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (_, __) => const SplashScreen(),
      ),

      // AUTH
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (_, __) => const LoginScreen(),
      ),

      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (_, __) => const SignupScreen(),
      ),

      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (_, __) => const ForgotPasswordScreen(),
      ),

      GoRoute(
        path: '/reset-password',
        name: 'reset-password',
        builder: (_, state) {
          final token = state.uri.queryParameters['token'] ?? '';
          return ResetPasswordScreen(token: token);
        },
      ),

      // ONBOARDING
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),

      // MAIN APP WITH BOTTOM NAV ONLY
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ShellScreen(navigationShell: navigationShell);
        },
        branches: [
          // HOME TAB
          StatefulShellBranch(
            navigatorKey: _shellNavigatorHomeKey,
            routes: [
              GoRoute(
                path: '/home',
                name: 'home',
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const HomeScreen(),
                ),
              ),
            ],
          ),

          // MOOD TAB
          StatefulShellBranch(
            navigatorKey: _shellNavigatorMoodKey,
            routes: [
              GoRoute(
                path: '/mood/insights',
                name: 'mood-insights',
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const MoodInsightsScreen(),
                ),
              ),
            ],
          ),

          // SETTINGS TAB
          StatefulShellBranch(
            navigatorKey: _shellNavigatorSettingsKey,
            routes: [
              GoRoute(
                path: '/settings',
                name: 'settings',
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const SettingsScreen(),
                ),
              ),
            ],
          ),
        ],
      ),

      // ==============================
      // FULL SCREEN ROUTES (NO BOTTOM NAV)
      // ==============================

      GoRoute(
        path: '/profile',
        name: 'profile',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ProfileScreen(),
      ),

      GoRoute(
        path: '/voice',
        name: 'voice',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const VoiceChatScreen(),
      ),

      GoRoute(
        path: '/breath',
        name: 'breath',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const BreathScreen(),
      ),

      GoRoute(
        path: '/mood-checkin',
        name: 'mood-checkin',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const MoodCheckinScreen(),
      ),

      GoRoute(
        path: '/openup',
        name: 'openup',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const VentScreen(),
      ),

      GoRoute(
        path: '/threads',
        name: 'threads',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ThreadsListScreen(),
      ),

      // ✅ FIXED MOOD HISTORY ROUTE
      GoRoute(
        path: '/mood/history',
        name: 'mood-history',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const MoodHistoryScreen(),
      ),

      // SETTINGS SUBPAGES (FULLSCREEN)
      GoRoute(
        path: '/settings/feedback',
        name: 'feedback',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const FeedbackScreen(),
      ),

      GoRoute(
        path: '/settings/terms',
        name: 'settings-terms',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const TermsScreen(),
      ),

      GoRoute(
        path: '/settings/privacy',
        name: 'settings-privacy',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const PrivacyScreen(),
      ),

      // CHAT FULLSCREEN
      GoRoute(
        path: '/chat/:threadId',
        name: 'chat',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final threadId = state.pathParameters['threadId']!;
          return MaterialPage(
            key: ValueKey('chat_$threadId'),
            child: ChatScreen(threadId: threadId),
          );
        },
      ),
    ],
  );
});
