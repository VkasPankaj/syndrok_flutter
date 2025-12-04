import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/core/storage/token_storage.dart';
import 'package:syndrok/features/auth/presentation/auth_providers.dart';
import 'package:syndrok/features/auth/presentation/auth_state.dart';

import 'router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final container = ProviderContainer();
  final token = await TokenStorage.getToken();

  // Update auth state BEFORE app starts
  if (token != null) {
    container.read(authStatusProvider.notifier).state = AuthStatus.authenticated;
  } else {
    container.read(authStatusProvider.notifier).state = AuthStatus.unauthenticated;
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const SyndrokApp(),
    ),
  );
}


class SyndrokApp extends ConsumerWidget {
  const SyndrokApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Syndrok',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1), // Indigo-ish
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      routerConfig: router,
    );
  }
}
