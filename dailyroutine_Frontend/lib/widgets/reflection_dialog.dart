import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Polished honesty-moment dialog used whenever the app asks
/// *"What did you actually do?"*. The wording is consistent across Dashboard
/// (daily challenge) and Tasks (task completion).
class ReflectionDialog extends StatelessWidget {
  final TextEditingController controller;
  final String title;
  final String message;
  final String hint;
  final String actionLabel;

  const ReflectionDialog({
    super.key,
    required this.controller,
    this.title = "What did you actually do? 🎯",
    this.message =
        "One honest line makes your win real and keeps a memory of your journey toward your goals.",
    this.hint = "e.g. Focused on my project for an hour",
    this.actionLabel = "Done it! 🎉",
  });

  /// Convenience that shows the dialog and returns the trimmed reflection
  /// (or `null` if skipped / dismissed).
  static Future<String?> show(
    BuildContext context, {
    String title = "What did you actually do? 🎯",
    String message =
        "One honest line makes your win real and keeps a memory of your journey toward your goals.",
    String hint = "e.g. Focused on my project for an hour",
    String actionLabel = "Done it! 🎉",
  }) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (_) => ReflectionDialog(
        controller: controller,
        title: title,
        message: message,
        hint: hint,
        actionLabel: actionLabel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.favorite,
                      color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color,
                fontSize: 13,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              autofocus: true,
              maxLength: 120,
              decoration: InputDecoration(hintText: hint),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Skip"),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () =>
                      Navigator.pop(context, controller.text.trim()),
                  icon: const Icon(Icons.check, size: 18),
                  label: Text(actionLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}