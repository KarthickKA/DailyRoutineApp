import 'package:flutter/material.dart';

/// Smooth tween counter that animates between integer values.
class AnimatedCounter extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final Duration duration;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 600),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: value.toDouble(), end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (_, v, child) {
        final display = v.round().clamp(0, 1 << 30);
        return Text(
          '$display',
          style: style,
        );
      },
    );
  }
}

/// A radial progress ring with a label inside. Used for daily XP goal.
class ProgressRing extends StatelessWidget {
  final double progress; // 0..1
  final String label;
  final String? sublabel;
  final double size;
  final double strokeWidth;
  final Gradient? gradient;
  final Color? background;
  final Color? foreground;
  final Widget? centerIcon;
  final bool animate;

  const ProgressRing({
    super.key,
    required this.progress,
    required this.label,
    this.sublabel,
    this.size = 96,
    this.strokeWidth = 9,
    this.gradient,
    this.background,
    this.foreground,
    this.centerIcon,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    final p = progress.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: p),
        duration: animate ? const Duration(milliseconds: 700) : Duration.zero,
        curve: Curves.easeOutCubic,
        builder: (_, v, _) => Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: CircularProgressIndicator(
                value: 1,
                strokeWidth: strokeWidth,
                color: (background ?? Colors.grey).withValues(alpha: 0.18),
              ),
            ),
            ShaderMask(
              shaderCallback: (rect) => (gradient ??
                      const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFFEC4899)]))
                  .createShader(rect),
              child: SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(
                  value: v,
                  strokeWidth: strokeWidth,
                  strokeCap: StrokeCap.round,
                  color: Colors.white,
                  backgroundColor: Colors.transparent,
                ),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (centerIcon != null)
                  centerIcon!
                else
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: size > 80 ? 18 : 14,
                      fontWeight: FontWeight.w900,
                      color: foreground,
                    ),
                  ),
                if (sublabel != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      sublabel!,
                      style: TextStyle(fontSize: 10, color: foreground),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}