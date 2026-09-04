import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Global key attached to the HomeShell Scaffold so every SnackBar
/// appears above the NavigationBar, never behind it.
final rootScaffoldKey = GlobalKey<ScaffoldMessengerState>();

void showAppSnackBar(
  BuildContext context,
  String message, {
  Color? backgroundColor,
  SnackBarBehavior behavior = SnackBarBehavior.floating,
  Duration duration = const Duration(seconds: 2),
}) {
  final messenger = rootScaffoldKey.currentState;
  if (messenger == null) return;
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: backgroundColor ?? AppColors.primary,
        behavior: behavior,
        duration: duration,
      ),
    );
}
