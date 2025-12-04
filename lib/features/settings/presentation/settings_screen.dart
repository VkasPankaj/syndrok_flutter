import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final darkMode = ref.watch(darkModeProvider);
    final language = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text("Dark Mode"),
            value: darkMode,
            onChanged: (value) =>
                ref.read(darkModeProvider.notifier).state = value,
          ),
          ListTile(
            title: const Text("Language"),
            subtitle: Text(language),
            onTap: () {
              ref.read(languageProvider.notifier).state =
                  (language == "en") ? "hi" : "en";
            },
          ),
          ListTile(
            title: const Text("Logout"),
            onTap: () async {
              await ref.read(settingsControllerProvider).logout();
            },
          ),
         ListTile(
  title: const Text(
    "Delete All My Data",
    style: TextStyle(color: Colors.red),
  ),
  onTap: () async {
    final confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete ALL data?"),
        content: const Text(
            "This will permanently delete your chats, profile & account!"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete",
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final result =
        await ref.read(deleteMyDataProvider).deleteMyData();

    if (!result && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to delete data")),
      );
    }
  },
),
ListTile(
  title: const Text("Send Feedback"),
  leading: const Icon(Icons.feedback_outlined),
  onTap: () => context.go('/settings/feedback'),
),


        ],
      ),
    );
  }
}
