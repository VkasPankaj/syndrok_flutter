import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:syndrok/features/chat/presentation/chat_screen.dart';
import 'package:syndrok/features/profile/presentation/profile_screen.dart';
import 'package:syndrok/features/settings/presentation/feedback_screen.dart';
import 'package:syndrok/features/settings/presentation/settings_screen.dart';
import 'package:syndrok/features/voice/presentation/voice_chat_screen.dart';

import '../features/auth/presentation/auth_providers.dart';
import '../features/auth/presentation/auth_state.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/signup_screen.dart';
import '../features/home/presentation/home_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authStatus = ref.watch(authStatusProvider);

  return GoRouter(
    initialLocation: '/login',
    debugLogDiagnostics: true,
    refreshListenable: GoRouterRefreshStream(
      // This stream will cause GoRouter to re-evaluate redirects when auth changes.
      ref.watch(authStatusProvider.notifier).stream,
    ),
    redirect: (context, state) {
      final isLoggingIn = state.uri.toString() == '/login' ||
          state.uri.toString() == '/signup';

      if (authStatus == AuthStatus.unknown) {
        // We could show a splash screen; for now, no redirect.
        return null;
      }

      if (authStatus == AuthStatus.unauthenticated && !isLoggingIn) {
        // Not logged in → force to login
        return '/login';
      }

      if (authStatus == AuthStatus.authenticated && isLoggingIn) {
        // Already logged in → go to home
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/chat/:threadId',
        name: 'chat',
        builder: (context, state) {
          final threadId = state.pathParameters['threadId']!;
          return ChatScreen(threadId: threadId);  
        },
      ),
       GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
       GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
  path: '/settings/feedback',
  name: 'feedback',
  builder: (context, state) => const FeedbackScreen(),
),
GoRoute(
  path: "/voice",
  builder: (_, __) => const VoiceChatScreen(),
),


    ],
  );
});

/// Helper class to hook a Stream into GoRouter refresh.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
