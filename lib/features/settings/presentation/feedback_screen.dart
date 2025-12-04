import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/features/settings/data/app_feedback.dart';
import 'package:syndrok/features/settings/settings_controller.dart';

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String selectedType = "bug";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Send Feedback")),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField(
              initialValue: selectedType,
              items: const [
                DropdownMenuItem(value: "bug", child: Text("Bug Report")),
                DropdownMenuItem(value: "feature", child: Text("Feature Request")),
                DropdownMenuItem(value: "improvement", child: Text("Improvement")),
              ],
              onChanged: (v) => setState(() => selectedType = v!),
            ),

            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: "Title"),
            ),

            TextField(
              controller: _descCtrl,
              maxLines: 5,
              decoration: const InputDecoration(labelText: "Description"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              child: const Text("Submit"),
              onPressed: () async {
                final req = AppFeedbackRequest(
                  type: selectedType,
                  title: _titleCtrl.text,
                  description: _descCtrl.text,
                );

                final ok = await ref.read(appFeedbackProvider).send(req);

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(ok
                          ? "Feedback sent!"
                          : "Failed to send feedback"),
                    ),
                  );
                }
              },
            )
          ],
        ),
      ),
    );
  }
}
