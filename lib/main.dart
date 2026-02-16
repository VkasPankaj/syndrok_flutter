import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/storage/token_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/presentation/auth_providers.dart';
import 'features/auth/presentation/auth_state.dart';
import 'router/app_router.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// Create root provider container
  final container = ProviderContainer();

  // ─────────────────────────────────────────────
  // Load AUTH state BEFORE app starts
  // ─────────────────────────────────────────────
 
  // ─────────────────────────────────────────────
  // Load THEME state BEFORE app starts
  // ─────────────────────────────────────────────
  final savedTheme = await loadSavedThemeMode();
  container.read(themeModeProvider.notifier).initialize(savedTheme);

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
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Syndrok',
      debugShowCheckedModeBanner: false,

      // ───── Navigation ─────
      routerConfig: router,

      // ───── Theme ─────
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
    );
  }
}
