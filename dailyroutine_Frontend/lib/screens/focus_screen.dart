import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_counter.dart';
import '../widgets/glass_card.dart';

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  static const int _focusMinutes = 25;
  static const int _breakMinutes = 5;

  Timer? _timer;
  bool _isFocus = true;
  bool _isRunning = false;
  int _secondsLeft = _focusMinutes * 60;
  int _sessionsToday = 0;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final date = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = prefs.getString('focusDate') ?? '';
    final saved = prefs.getInt('focusSessions') ?? 0;
    if (mounted) {
      setState(() {
        _sessionsToday = savedDate == date ? saved : 0;
        if (savedDate != date) {
          prefs.setString('focusDate', date);
          prefs.setInt('focusSessions', 0);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft <= 1) {
        _timer?.cancel();
        _onComplete();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _secondsLeft = (_isFocus ? _focusMinutes : _breakMinutes) * 60;
    });
  }

  void _switchMode() {
    _timer?.cancel();
    setState(() {
      _isFocus = !_isFocus;
      _isRunning = false;
      _secondsLeft = (_isFocus ? _focusMinutes : _breakMinutes) * 60;
    });
  }

  Future<void> _onComplete() async {
    setState(() {
      _isRunning = false;
      if (_isFocus) _sessionsToday++;
    });

    if (_isFocus) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          'focusDate', DateTime.now().toIso8601String().substring(0, 10));
      await prefs.setInt('focusSessions', _sessionsToday);

      final xpResult = await ApiService.addXp(15);

      if (!mounted) return;
      final levelSuffix =
          xpResult != null ? ' • Level ${xpResult['level']}' : '';
      await showDialog<void>(
        context: context,
        builder: (_) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: AppColors.sunsetGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.streakOrange.withValues(alpha: 0.5),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.celebration,
                      color: Colors.white, size: 38),
                ),
                const SizedBox(height: 14),
                const Text(
                  "Focus session complete! 🎉",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Great job staying focused.\n\n+15 XP  +3 💎 earned$levelSuffix\n$_sessionsToday sessions today.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.streakOrange,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text("Nice!",
                        style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (mounted) {
      setState(() {
        _isFocus = !_isFocus;
        _secondsLeft = (_isFocus ? _focusMinutes : _breakMinutes) * 60;
      });
    }
  }

  String get _timeString {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  double get _progress {
    final total = (_isFocus ? _focusMinutes : _breakMinutes) * 60;
    return 1 - (_secondsLeft / total);
  }

  @override
  Widget build(BuildContext context) {
    final totalMinutes = _isFocus ? _focusMinutes : _breakMinutes;
    final modeGradient = _isFocus ? AppColors.primaryGradient : AppColors.sunsetGradient;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Focus Timer",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "$_sessionsToday sessions completed today",
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodySmall?.color,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),

                // Mode switcher
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusM),
                  ),
                  child: Row(
                    children: [
                      _modeButton("Focus", _isFocus, () => _switchMode()),
                      _modeButton("Break", !_isFocus, () => _switchMode()),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // Timer ring
                Center(
                  child: SizedBox(
                    width: 260,
                    height: 260,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer shadow circle
                        Container(
                          width: 260,
                          height: 260,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: (_isFocus
                                        ? AppColors.primary
                                        : AppColors.streakOrange)
                                    .withValues(alpha: 0.25),
                                blurRadius: 30,
                                spreadRadius: 6,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 260,
                          height: 260,
                          child: CircularProgressIndicator(
                            value: _progress,
                            strokeWidth: 12,
                            backgroundColor:
                                Theme.of(context).cardTheme.color,
                            valueColor: AlwaysStoppedAnimation(
                              _isFocus
                                  ? AppColors.primary
                                  : AppColors.streakOrange,
                            ),
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _isFocus ? "🎯" : "☕",
                              style: const TextStyle(fontSize: 40),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _timeString,
                              style: const TextStyle(
                                fontSize: 56,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -2,
                                height: 1,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                gradient: modeGradient,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _isFocus ? "Stay focused" : "Take a break",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Sessions summary
                Row(
                  children: [
                    Expanded(
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Column(
                          children: [
                            AnimatedCounter(
                              value: _sessionsToday,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: AppColors.streakOrange,
                                letterSpacing: -0.5,
                              ),
                            ),
                            Text(
                              "Sessions today",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Column(
                          children: [
                            Text(
                              "${_sessionsToday * totalMinutes}",
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primary,
                                letterSpacing: -0.5,
                              ),
                            ),
                            Text(
                              "Minutes focused",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.filledTonal(
                      onPressed: _reset,
                      icon: const Icon(Icons.restart_alt),
                      iconSize: 26,
                      tooltip: "Reset",
                      style: IconButton.styleFrom(
                          padding: const EdgeInsets.all(16)),
                    ),
                    const SizedBox(width: 20),
                    Container(
                      decoration: BoxDecoration(
                        gradient: modeGradient,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: (_isFocus
                                    ? AppColors.primary
                                    : AppColors.streakOrange)
                                .withValues(alpha: 0.45),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(30),
                          onTap: _isRunning ? _pause : _start,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 28, vertical: 16),
                            child: Row(
                              children: [
                                Icon(
                                  _isRunning ? Icons.pause : Icons.play_arrow,
                                  color: Colors.white,
                                  size: 26,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _isRunning ? "Pause" : "Start",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    IconButton.filledTonal(
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) => AlertDialog(
                          icon: const Icon(Icons.emoji_events,
                              color: AppColors.streakOrange),
                          title: const Text("Focus with DailyRoutine"),
                          content: const Text(
                            "Complete a 25-minute focus session to earn 15 XP.\n\n"
                            "Aim for 4 sessions a day — the classic Pomodoro rhythm.",
                            textAlign: TextAlign.center,
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Got it"),
                            ),
                          ],
                        ),
                      ),
                      icon: const Icon(Icons.info_outline),
                      iconSize: 22,
                      tooltip: "How it works",
                      style: IconButton.styleFrom(
                          padding: const EdgeInsets.all(16)),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                GlassCard(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      _tipRow(Icons.lightbulb_outline,
                          "Get in the zone: put your phone on silent."),
                      const Divider(height: 16, indent: 40),
                      _tipRow(Icons.airline_seat_recline_normal,
                          "Stand up and stretch during your breaks."),
                      const Divider(height: 16, indent: 40),
                      _tipRow(Icons.schedule,
                          "4 focus sessions = ~100 XP every day."),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _modeButton(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: active ? AppColors.primaryGradient : null,
            borderRadius: BorderRadius.circular(AppSpacing.radiusM - 4),
            boxShadow: [
              if (active)
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? Colors.white : Colors.grey,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _tipRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}