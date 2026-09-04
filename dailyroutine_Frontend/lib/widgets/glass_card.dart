import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A subtle "glassy" surface with a soft shadow, rounded corners and an
/// optional gradient. Used everywhere a card needs to feel premium without
/// being a full hero card.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Gradient? gradient;
  final Color? color;
  final double radius;
  final VoidCallback? onTap;
  final Border? border;
  final double elevation;
  final bool heroShadow;
  final Color? shadowColor;
  /// When tappable, scale the card slightly on press and lift a soft glow on
  /// hover — a "magnetic" feel for web/desktop.
  final bool pressable;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.gradient,
    this.color,
    this.radius = AppSpacing.radiusL,
    this.onTap,
    this.border,
    this.elevation = 0,
    this.heroShadow = false,
    this.shadowColor,
    this.pressable = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = color ??
        (gradient == null
            ? (isDark ? AppColors.darkCard : Colors.white)
            : null);

    final card = AnimatedContainer(
      duration: AppSpacing.fast,
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: fill,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: border ??
            Border.all(
              color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04),
              width: 1,
            ),
        boxShadow: heroShadow
            ? [
                BoxShadow(
                  color: (shadowColor ?? AppColors.primary)
                      .withValues(alpha: isDark ? 0.35 : 0.25),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ]
            : [
                if (elevation > 0)
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
              ],
      ),
      child: Padding(padding: padding, child: child),
    );

    if (onTap == null) return card;
    final tap = onTap!;
    return _PressableCard(
      radius: radius,
      onTap: tap,
      enabled: pressable,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: tap,
          child: card,
        ),
      ),
    );
  }
}

/// Adds a gentle press-scale + hover glow to a tappable card. Lightweight:
/// implicit animations only, no extra layout passes.
class _PressableCard extends StatefulWidget {
  final double radius;
  final VoidCallback onTap;
  final bool enabled;
  final Widget child;

  const _PressableCard({
    required this.radius,
    required this.onTap,
    required this.enabled,
    required this.child,
  });

  @override
  State<_PressableCard> createState() => _PressableCardState();
}

class _PressableCardState extends State<_PressableCard> {
  bool _pressed = false;
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() {
        _hover = false;
        _pressed = false;
      }),
      child: Listener(
        onPointerDown: (_) => setState(() => _pressed = true),
        onPointerUp: (_) => setState(() => _pressed = false),
        onPointerCancel: (_) => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed && widget.enabled ? 0.97 : 1.0,
          duration: AppSpacing.fast,
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: AppSpacing.medium,
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.radius),
              boxShadow: _hover && widget.enabled
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(
                          alpha: isDark ? 0.18 : 0.12,
                        ),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : const [],
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Soft inner surface used inside a hero card to differentiate rows.
class InsetTile extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;

  const InsetTile({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: color ?? (isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.03)),
      borderRadius: BorderRadius.circular(AppSpacing.radiusM),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusM),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}