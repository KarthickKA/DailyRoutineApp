import 'dart:math';
import 'package:flutter/material.dart';

enum BlazeMood {
  idle,
  happy,
  celebrating,
  encouraging,
  sleepy,
  welcome,
  worried,
}

class BlazeMascot extends StatefulWidget {
  final BlazeMood mood;
  final double size;

  const BlazeMascot({
    super.key,
    this.mood = BlazeMood.idle,
    this.size = 120,
  });

  @override
  State<BlazeMascot> createState() => _BlazeMascotState();
}

class _BlazeMascotState extends State<BlazeMascot>
    with TickerProviderStateMixin {
  late AnimationController _idleController;
  late AnimationController _celebrateController;
  late AnimationController _blinkController;

  BlazeMood _prevMood = BlazeMood.idle;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _celebrateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );

    _scheduleBlink();
    _prevMood = widget.mood;
  }

  void _scheduleBlink() {
    Future.delayed(
      Duration(milliseconds: 2000 + Random().nextInt(4000)),
      () {
        if (mounted) {
          _blinkController.forward().then((_) {
            if (mounted) {
              _blinkController.reverse().then((_) {
                if (mounted) _scheduleBlink();
              });
            }
          });
        }
      },
    );
  }

  @override
  void didUpdateWidget(BlazeMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.mood != oldWidget.mood) {
      _prevMood = oldWidget.mood;
      if (widget.mood == BlazeMood.celebrating) {
        _celebrateController.forward(from: 0).then((_) {
          if (mounted && widget.mood == BlazeMood.celebrating) {
            _celebrateController.repeat();
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _idleController.dispose();
    _celebrateController.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _idleController,
        _celebrateController,
        _blinkController,
      ]),
      builder: (context, _) {
        return CustomPaint(
          size: Size(widget.size, widget.size * 1.15),
          painter: _BlazePainter(
            mood: widget.mood,
            prevMood: _prevMood,
            mainPhase: _idleController.value * 2 * pi,
            celebratePhase: _celebrateController.value,
            blinkProgress: _blinkController.value,
            isDark: Theme.of(context).brightness == Brightness.dark,
          ),
        );
      },
    );
  }
}

class _BlazePainter extends CustomPainter {
  final BlazeMood mood;
  final BlazeMood prevMood;
  final double mainPhase;
  final double celebratePhase;
  final double blinkProgress;
  final bool isDark;

  _BlazePainter({
    required this.mood,
    required this.prevMood,
    required this.mainPhase,
    required this.celebratePhase,
    required this.blinkProgress,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bobOffset = _getBobOffset();
    final tiltAngle = _getTiltAngle();
    final scale = _getScale();
    final flicker = sin(mainPhase * 1.3) * 0.03;

    canvas.save();
    canvas.translate(w * 0.5, h * 0.55 + bobOffset);
    canvas.rotate(tiltAngle);
    canvas.scale(scale, scale);
    canvas.translate(-w * 0.5, -h * 0.55);

    _drawShadow(canvas, w, h);
    _drawBody(canvas, w, h, flicker);
    _drawFlameTips(canvas, w, h, flicker);
    _drawFace(canvas, w, h);

    canvas.restore();

    if (mood == BlazeMood.celebrating) {
      _drawSparkles(canvas, w, h);
    }
  }

  double _getBobOffset() {
    switch (mood) {
      case BlazeMood.idle:
        return sin(mainPhase) * 4;
      case BlazeMood.happy:
        return sin(mainPhase * 1.8) * 6;
      case BlazeMood.celebrating:
        return sin(celebratePhase * pi * 2) * 12 - 8;
      case BlazeMood.encouraging:
        return sin(mainPhase * 0.8) * 3;
      case BlazeMood.sleepy:
        return sin(mainPhase * 0.4) * 2;
      case BlazeMood.welcome:
        return sin(mainPhase * 1.5) * 5;
      case BlazeMood.worried:
        return sin(mainPhase * 1.2) * 2;
    }
  }

  double _getTiltAngle() {
    switch (mood) {
      case BlazeMood.encouraging:
        return sin(mainPhase * 1.2) * 0.12;
      case BlazeMood.happy:
        return sin(mainPhase * 2) * 0.05;
      case BlazeMood.celebrating:
        return sin(celebratePhase * pi * 4) * 0.15;
      case BlazeMood.worried:
        return sin(mainPhase * 2) * 0.04;
      default:
        return sin(mainPhase * 0.7) * 0.02;
    }
  }

  double _getScale() {
    switch (mood) {
      case BlazeMood.celebrating:
        return 1.0 + sin(celebratePhase * pi * 4) * 0.06;
      case BlazeMood.happy:
        return 1.0 + sin(mainPhase * 3) * 0.03;
      case BlazeMood.sleepy:
        return 0.95 + sin(mainPhase * 0.5) * 0.02;
      default:
        return 1.0 + sin(mainPhase * 1.5) * 0.015;
    }
  }

  void _drawShadow(Canvas canvas, double w, double h) {
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.1)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.92),
        width: w * 0.5,
        height: h * 0.06,
      ),
      shadowPaint,
    );
  }

  void _drawBody(Canvas canvas, double w, double h, double flicker) {
    final bodyPath = Path();
    final cx = w * 0.5;
    final bottom = h * 0.88;
    final bodyTop = h * 0.38;
    final bodyRadiusX = w * 0.36;
    final bodyRadiusY = (bottom - bodyTop) * 0.5;
    final bodyCenterY = (bottom + bodyTop) * 0.5;

    bodyPath.moveTo(cx, bottom);
    bodyPath.cubicTo(
      cx - bodyRadiusX * 1.8, bottom - bodyRadiusY * 0.3,
      cx - bodyRadiusX * 1.6, bodyCenterY + bodyRadiusY * 0.5,
      cx - bodyRadiusX * 1.1, bodyCenterY,
    );
    bodyPath.cubicTo(
      cx - bodyRadiusX * 0.7, bodyCenterY - bodyRadiusY * 0.8,
      cx - bodyRadiusX * 0.3, bodyTop + h * 0.05,
      cx + flicker * w * 2, bodyTop,
    );
    bodyPath.cubicTo(
      cx + bodyRadiusX * 0.3, bodyTop + h * 0.05,
      cx + bodyRadiusX * 0.7, bodyCenterY - bodyRadiusY * 0.8,
      cx + bodyRadiusX * 1.1, bodyCenterY,
    );
    bodyPath.cubicTo(
      cx + bodyRadiusX * 1.6, bodyCenterY + bodyRadiusY * 0.5,
      cx + bodyRadiusX * 1.8, bottom - bodyRadiusY * 0.3,
      cx, bottom,
    );
    bodyPath.close();

    final bodyGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isDark
          ? [
              const Color(0xFFEC4899),
              const Color(0xFF8B5CF6),
              const Color(0xFF6366F1),
            ]
          : [
              const Color(0xFFEC4899),
              const Color(0xFF8B5CF6),
              const Color(0xFF6366F1),
            ],
    );

    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = bodyGradient.createShader(
          Rect.fromLTWH(0, bodyTop - h * 0.1, w, bottom - bodyTop + h * 0.2),
        ),
    );

    final highlightPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.25),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(w * 0.15, bodyTop, w * 0.35, h * 0.35));
    canvas.drawPath(bodyPath, highlightPaint);
  }

  void _drawFlameTips(Canvas canvas, double w, double h, double flicker) {
    final tipPaint = Paint()..style = PaintingStyle.fill;

    final tipSway1 = sin(mainPhase * 1.7) * w * 0.04;
    final tipSway2 = sin(mainPhase * 2.1 + 1) * w * 0.03;
    final tipSway3 = sin(mainPhase * 1.9 + 2) * w * 0.035;

    final tip1Path = Path();
    tip1Path.moveTo(w * 0.28, h * 0.38);
    tip1Path.quadraticBezierTo(
      w * 0.18 + tipSway1, h * 0.15,
      w * 0.32 + tipSway1 * 0.5, h * 0.22,
    );
    tip1Path.quadraticBezierTo(
      w * 0.25, h * 0.32,
      w * 0.28, h * 0.38,
    );
    tip1Path.close();

    tipPaint.shader = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [
        const Color(0xFF8B5CF6),
        const Color(0xFFEC4899).withValues(alpha: 0.9),
        const Color(0xFFFF6B9D).withValues(alpha: 0.7),
      ],
    ).createShader(Rect.fromLTWH(w * 0.15, h * 0.1, w * 0.25, h * 0.3));
    canvas.drawPath(tip1Path, tipPaint);

    final tip2Path = Path();
    tip2Path.moveTo(w * 0.42, h * 0.35);
    tip2Path.quadraticBezierTo(
      w * 0.45 + tipSway2, h * 0.04,
      w * 0.55 + tipSway2 * 0.5, h * 0.12,
    );
    tip2Path.quadraticBezierTo(
      w * 0.52, h * 0.28,
      w * 0.58, h * 0.35,
    );
    tip2Path.quadraticBezierTo(
      w * 0.5, h * 0.32,
      w * 0.42, h * 0.35,
    );
    tip2Path.close();

    tipPaint.shader = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [
        const Color(0xFFEC4899),
        const Color(0xFFFF6B9D),
        const Color(0xFFFFAB40).withValues(alpha: 0.8),
      ],
    ).createShader(Rect.fromLTWH(w * 0.38, h * 0.0, w * 0.24, h * 0.38));
    canvas.drawPath(tip2Path, tipPaint);

    final tip3Path = Path();
    tip3Path.moveTo(w * 0.72, h * 0.38);
    tip3Path.quadraticBezierTo(
      w * 0.82 + tipSway3, h * 0.15,
      w * 0.68 + tipSway3 * 0.5, h * 0.22,
    );
    tip3Path.quadraticBezierTo(
      w * 0.75, h * 0.32,
      w * 0.72, h * 0.38,
    );
    tip3Path.close();

    tipPaint.shader = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [
        const Color(0xFF8B5CF6),
        const Color(0xFFEC4899).withValues(alpha: 0.9),
        const Color(0xFFFF6B9D).withValues(alpha: 0.7),
      ],
    ).createShader(Rect.fromLTWH(w * 0.6, h * 0.1, w * 0.25, h * 0.3));
    canvas.drawPath(tip3Path, tipPaint);
  }

  void _drawFace(Canvas canvas, double w, double h) {
    final eyeY = h * 0.56;
    final leftEyeX = w * 0.38;
    final rightEyeX = w * 0.62;

    _drawCheeks(canvas, w, h, eyeY);

    switch (mood) {
      case BlazeMood.happy:
      case BlazeMood.celebrating:
      case BlazeMood.welcome:
        _drawHappyEyes(canvas, leftEyeX, rightEyeX, eyeY, w);
        break;
      case BlazeMood.sleepy:
        _drawSleepyEyes(canvas, leftEyeX, rightEyeX, eyeY, w);
        break;
      case BlazeMood.worried:
        _drawWorriedEyes(canvas, leftEyeX, rightEyeX, eyeY, w);
        break;
      default:
        _drawNormalEyes(canvas, leftEyeX, rightEyeX, eyeY, w);
        break;
    }

    _drawMouth(canvas, w, h);
  }

  void _drawNormalEyes(Canvas canvas, double lx, double rx, double y, double w) {
    final blinkSquish = 1.0 - blinkProgress * 0.9;

    final eyePaint = Paint()..color = Colors.white;
    final pupilPaint = Paint()..color = const Color(0xFF1A1A2E);
    final shinePaint = Paint()..color = Colors.white;

    final eyeW = w * 0.07;
    final eyeH = w * 0.085 * blinkSquish;

    canvas.drawOval(
      Rect.fromCenter(center: Offset(lx, y), width: eyeW * 2, height: eyeH * 2),
      eyePaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(rx, y), width: eyeW * 2, height: eyeH * 2),
      eyePaint,
    );

    if (blinkSquish > 0.3) {
      final pupilR = eyeW * 0.55;
      canvas.drawCircle(Offset(lx + w * 0.008, y - w * 0.005), pupilR, pupilPaint);
      canvas.drawCircle(Offset(rx + w * 0.008, y - w * 0.005), pupilR, pupilPaint);

      final shineR = pupilR * 0.35;
      canvas.drawCircle(
        Offset(lx + w * 0.002, y - w * 0.015),
        shineR,
        shinePaint,
      );
      canvas.drawCircle(
        Offset(rx + w * 0.002, y - w * 0.015),
        shineR,
        shinePaint,
      );
    }
  }

  void _drawHappyEyes(Canvas canvas, double lx, double rx, double y, double w) {
    final eyePaint = Paint()
      ..color = const Color(0xFF1A1A2E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.025
      ..strokeCap = StrokeCap.round;

    final eyeW = w * 0.065;

    canvas.drawPath(
      Path()
        ..moveTo(lx - eyeW, y + w * 0.01)
        ..quadraticBezierTo(lx, y - w * 0.035, lx + eyeW, y + w * 0.01),
      eyePaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(rx - eyeW, y + w * 0.01)
        ..quadraticBezierTo(rx, y - w * 0.035, rx + eyeW, y + w * 0.01),
      eyePaint,
    );
  }

  void _drawSleepyEyes(Canvas canvas, double lx, double rx, double y, double w) {
    final eyePaint = Paint()
      ..color = const Color(0xFF1A1A2E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.022
      ..strokeCap = StrokeCap.round;

    final eyeW = w * 0.055;

    canvas.drawLine(
      Offset(lx - eyeW, y),
      Offset(lx + eyeW, y),
      eyePaint,
    );
    canvas.drawLine(
      Offset(rx - eyeW, y),
      Offset(rx + eyeW, y),
      eyePaint,
    );
  }

  void _drawWorriedEyes(Canvas canvas, double lx, double rx, double y, double w) {
    final eyePaint = Paint()..color = Colors.white;
    final pupilPaint = Paint()..color = const Color(0xFF1A1A2E);

    final eyeW = w * 0.065;
    final eyeH = w * 0.08;

    canvas.drawOval(
      Rect.fromCenter(center: Offset(lx, y), width: eyeW * 2, height: eyeH * 2),
      eyePaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(rx, y), width: eyeW * 2, height: eyeH * 2),
      eyePaint,
    );

    final pupilR = eyeW * 0.5;
    canvas.drawCircle(Offset(lx, y + w * 0.012), pupilR, pupilPaint);
    canvas.drawCircle(Offset(rx, y + w * 0.012), pupilR, pupilPaint);
  }

  void _drawCheeks(Canvas canvas, double w, double h, double eyeY) {
    final cheekPaint = Paint()
      ..color = const Color(0xFFFF6B9D).withValues(alpha: 0.35);
    final cheekY = eyeY + w * 0.07;
    final cheekR = w * 0.055;

    canvas.drawCircle(Offset(w * 0.28, cheekY), cheekR, cheekPaint);
    canvas.drawCircle(Offset(w * 0.72, cheekY), cheekR, cheekPaint);
  }

  void _drawMouth(Canvas canvas, double w, double h) {
    final mouthY = h * 0.67;
    final mouthPaint = Paint()
      ..color = const Color(0xFF1A1A2E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.02
      ..strokeCap = StrokeCap.round;

    switch (mood) {
      case BlazeMood.happy:
      case BlazeMood.welcome:
        final smileW = w * 0.09;
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.5 - smileW, mouthY - w * 0.01)
            ..quadraticBezierTo(w * 0.5, mouthY + w * 0.05, w * 0.5 + smileW, mouthY - w * 0.01),
          mouthPaint,
        );
        final fillPaint = Paint()..color = const Color(0xFFE8447A);
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.5 - smileW, mouthY - w * 0.01)
            ..quadraticBezierTo(w * 0.5, mouthY + w * 0.06, w * 0.5 + smileW, mouthY - w * 0.01)
            ..close(),
          fillPaint,
        );
        break;

      case BlazeMood.celebrating:
        final smileW = w * 0.11;
        final openH = w * 0.04;
        final fillPaint = Paint()..color = const Color(0xFFE8447A);
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.5 - smileW, mouthY)
            ..quadraticBezierTo(w * 0.5, mouthY + openH * 2.5, w * 0.5 + smileW, mouthY)
            ..quadraticBezierTo(w * 0.5, mouthY + openH * 0.5, w * 0.5 - smileW, mouthY),
          fillPaint,
        );
        mouthPaint.strokeWidth = w * 0.018;
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.5 - smileW, mouthY)
            ..quadraticBezierTo(w * 0.5, mouthY + openH * 2.5, w * 0.5 + smileW, mouthY),
          mouthPaint,
        );
        break;

      case BlazeMood.sleepy:
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.5, mouthY + w * 0.02),
            width: w * 0.04,
            height: w * 0.035,
          ),
          Paint()..color = const Color(0xFF1A1A2E),
        );
        break;

      case BlazeMood.worried:
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.42, mouthY + w * 0.02)
            ..quadraticBezierTo(w * 0.5, mouthY - w * 0.01, w * 0.58, mouthY + w * 0.02),
          mouthPaint,
        );
        break;

      case BlazeMood.encouraging:
        final smileW = w * 0.07;
        mouthPaint.strokeWidth = w * 0.022;
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.5 - smileW, mouthY)
            ..quadraticBezierTo(w * 0.5, mouthY + w * 0.035, w * 0.5 + smileW, mouthY),
          mouthPaint,
        );
        break;

      default:
        final smileW = w * 0.06;
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.5 - smileW, mouthY)
            ..quadraticBezierTo(w * 0.5, mouthY + w * 0.025, w * 0.5 + smileW, mouthY),
          mouthPaint,
        );
        break;
    }
  }

  void _drawSparkles(Canvas canvas, double w, double h) {
    final sparklePaint = Paint()..style = PaintingStyle.fill;
    final rng = Random(42);

    for (int i = 0; i < 8; i++) {
      final angle = (i / 8) * 2 * pi + celebratePhase * pi * 2;
      final dist = w * 0.45 + sin(celebratePhase * pi * 3 + i) * w * 0.08;
      final sx = w * 0.5 + cos(angle) * dist;
      final sy = h * 0.45 + sin(angle) * dist * 0.7;
      final sparkleSize = (2 + rng.nextDouble() * 3) *
          (0.5 + sin(celebratePhase * pi * 4 + i * 1.5).abs() * 0.5);

      final colors = [
        const Color(0xFFFFAB40),
        const Color(0xFFEC4899),
        const Color(0xFF6366F1),
        const Color(0xFF22C55E),
      ];
      sparklePaint.color = colors[i % colors.length].withValues(
        alpha: 0.6 + sin(celebratePhase * pi * 4 + i).abs() * 0.4,
      );

      _drawStar(canvas, sx, sy, sparkleSize, sparklePaint);
    }
  }

  void _drawStar(Canvas canvas, double cx, double cy, double size, Paint paint) {
    final path = Path();
    for (int i = 0; i < 4; i++) {
      final angle = (i / 4) * 2 * pi - pi / 2;
      final outerX = cx + cos(angle) * size;
      final outerY = cy + sin(angle) * size;
      final innerAngle = angle + pi / 4;
      final innerX = cx + cos(innerAngle) * size * 0.35;
      final innerY = cy + sin(innerAngle) * size * 0.35;

      if (i == 0) {
        path.moveTo(outerX, outerY);
      } else {
        path.lineTo(outerX, outerY);
      }
      path.lineTo(innerX, innerY);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BlazePainter oldDelegate) => true;
}
