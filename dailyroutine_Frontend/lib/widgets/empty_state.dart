import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Polished empty state used wherever a list has nothing to show yet.
/// Keeps the design language consistent (icon bubble + headline + CTA).
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String? emoji;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Gradient? gradient;

  const EmptyState({
    super.key,
    this.icon = Icons.inbox_outlined,
    this.emoji,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final isDark = t.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              color: (gradient != null
                      ? AppColors.primary
                      : t.colorScheme.primary)
                  .withValues(alpha: isDark ? 0.2 : 0.1),
              gradient: gradient,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: emoji != null
                ? Text(emoji!, style: const TextStyle(fontSize: 40))
                : Icon(icon, size: 38, color: gradient != null ? Colors.white : t.colorScheme.primary),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: -0.1),
          ),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: t.textTheme.bodySmall?.color,
                height: 1.4,
              ),
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.add, size: 18),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tiny inline skeleton row used inside lists while data loads. Uses a
/// moving highlight sweep — the Flutter equivalent of a CSS `shimmer` keyframe.
class SkeletonTile extends StatefulWidget {
  final double height;
  final double radius;
  const SkeletonTile({super.key, this.height = 80, this.radius = 16});

  @override
  State<SkeletonTile> createState() => _SkeletonTileState();
}

class _SkeletonTileState extends State<SkeletonTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
        ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? Colors.white : Colors.black;

    return Container(
      height: widget.height,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: base.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(widget.radius),
      ),
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            final w = bounds.width;
            final x = _c.value * (w * 2) - w;
            return const LinearGradient(
              colors: [
                Colors.transparent,
                Colors.white,
                Colors.transparent,
              ],
              stops: [0.35, 0.5, 0.65],
            ).createShader(Rect.fromLTWH(x, 0, w, bounds.height));
          },
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}