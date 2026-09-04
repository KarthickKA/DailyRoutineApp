import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Pill-shaped chip with optional icon/emoji + a soft tinted background.
/// Used everywhere a value needs a tiny badge (level, streak, freeze count…).
class GradientPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final String? emoji;
  final Gradient? gradient;
  final Color? background;
  final Color? foreground;
  final EdgeInsetsGeometry padding;
  final double radius;

  const GradientPill({
    super.key,
    required this.label,
    this.icon,
    this.emoji,
    this.gradient,
    this.background,
    this.foreground,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    this.radius = AppSpacing.radiusPill,
  });

  /// Build a pill that uses a flat color background (good for "soft" labels).
  factory GradientPill.tonal({
    Key? key,
    required String label,
    IconData? icon,
    String? emoji,
    required Color color,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  }) {
    return GradientPill(
      key: key,
      label: label,
      icon: icon,
      emoji: emoji,
      background: color.withValues(alpha: 0.14),
      foreground: color,
      padding: padding,
    );
  }

  @override
  Widget build(BuildContext context) {
    final fg = foreground ??
        (gradient != null ? Colors.white : Theme.of(context).colorScheme.onSurface);

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (emoji != null) ...[
          Text(emoji!, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 5),
        ] else if (icon != null) ...[
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w700,
              fontSize: 12,
              letterSpacing: 0.1,
            ),
          ),
        ),
      ],
    );

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: content,
    );
  }
}