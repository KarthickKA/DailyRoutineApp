import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'mascot/blaze.dart';

/// Duolingo-style confetti celebration overlay.
void showCelebration(BuildContext context,
    {required String title, String? subtitle}) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Celebration',
    barrierColor: Colors.black38,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, anim1, anim2) =>
        _CelebrationDialog(title: title, subtitle: subtitle),
    transitionBuilder: (context, anim, anim2, child) => FadeTransition(
      opacity: anim,
      child: ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
        child: child,
      ),
    ),
  );
}

class _Particle {
  final double startX;
  final double size;
  final Color color;
  final double speed;
  final bool swayLeft;

  _Particle({
    required this.startX,
    required this.size,
    required this.color,
    required this.speed,
    required this.swayLeft,
  });
}

class _CelebrationDialog extends StatefulWidget {
  final String title;
  final String? subtitle;

  const _CelebrationDialog({required this.title, this.subtitle});

  @override
  State<_CelebrationDialog> createState() => _CelebrationDialogState();
}

class _CelebrationDialogState extends State<_CelebrationDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;
  final _random = Random();

  static const _colors = [
    AppColors.primary,
    AppColors.secondary,
    AppColors.tertiary,
    AppColors.streakOrange,
    Colors.amber,
    Color(0xFF34D399),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..forward();

    _particles = List.generate(30, (i) {
      return _Particle(
        startX: _random.nextDouble(),
        size: 4 + _random.nextDouble() * 8,
        color: _colors[i % _colors.length],
        speed: 0.5 + _random.nextDouble() * 0.6,
        swayLeft: i.isEven,
      );
    });

    Future.delayed(const Duration(milliseconds: 2100), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          final width = MediaQuery.sizeOf(context).width;
          final height = MediaQuery.sizeOf(context).height;
          return Stack(
            alignment: Alignment.center,
            children: [
              ..._particles.map((p) {
                final fall = p.speed * t * height;
                final sway = sin(t * 6 + p.startX * 20) * 14 * (p.swayLeft ? -1 : 1);
                return Positioned(
                  left: (p.startX * width) + sway,
                  top: -20 + fall,
                  child: Transform.rotate(
                    angle: t * 12 * (p.swayLeft ? 1 : -1),
                    child: Container(
                      width: p.size,
                      height: p.size * 1.4,
                      decoration: BoxDecoration(
                        color: p.color,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                );
              }),
              child!,
            ],
          );
        },
        child: _buildCard(),
      ),
    );
  }

  Widget _buildCard() {
    return Container(
      width: 300,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 30,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BlazeMascot(
            mood: BlazeMood.celebrating,
            size: 90,
          ),
          const SizedBox(height: 12),
          Text(
            widget.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (widget.subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              widget.subtitle!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }
}
