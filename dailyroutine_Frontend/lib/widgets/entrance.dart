import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Plays a one-time fade + slide-up entrance when the widget first mounts.
///
/// Used to give screens a gentle, staggered "breathing in" feel — the
/// CSS-animation equivalent of `@keyframes fadeInUp`. Rebuilds (data
/// refreshes) do not replay the animation because it is driven by a
/// one-shot [AnimationController] in [initState].
class Entrance extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Duration delay;
  final double offset;
  final Curve curve;

  const Entrance({
    super.key,
    required this.child,
    this.duration = AppSpacing.slow,
    this.delay = Duration.zero,
    this.offset = 0.06,
    this.curve = Curves.easeOutCubic,
  });

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _fade = Tween(begin: 0.0, end: 1.0).animate(
    CurvedAnimation(
      parent: _c,
      curve: const Interval(0, 0.75, curve: Curves.easeOut),
    ),
  );
  late final Animation<Offset> _slide = Tween(
    begin: Offset(0, widget.offset),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _c, curve: widget.curve));

  @override
  void initState() {
    super.initState();
    if (widget.delay > Duration.zero) {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Gentle infinite float used for decorative background orbs (login screen).
/// Pure [AnimationController] driven, so it costs almost nothing.
class FloatingOrb extends StatefulWidget {
  final Widget child;
  final double amplitude;
  final Duration duration;
  final Alignment alignment;

  const FloatingOrb({
    super.key,
    required this.child,
    this.amplitude = 14,
    this.duration = const Duration(seconds: 6),
    this.alignment = Alignment.topLeft,
  });

  @override
  State<FloatingOrb> createState() => _FloatingOrbState();
}

class _FloatingOrbState extends State<FloatingOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat(reverse: true);
  late final Animation<double> _drift = Tween(begin: 0.0, end: 1.0).animate(
    CurvedAnimation(parent: _c, curve: Curves.easeInOutSine),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _drift,
      builder: (_, child) {
        final t = _drift.value * widget.amplitude;
        return Transform.translate(
          offset: switch (widget.alignment) {
            Alignment.topRight => Offset(-t, t * 0.6),
            Alignment.bottomLeft => Offset(t, -t * 0.6),
            Alignment.bottomRight => Offset(-t, -t * 0.6),
            _ => Offset(t, t * 0.6),
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
