import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

const List<String> _quotes = [
  "Small steps every day lead to big results.",
  "Discipline is choosing between what you want now and what you want most.",
  "You don't have to be great to start, but you have to start to be great.",
  "The secret of getting ahead is getting started.",
  "Success is the sum of small efforts repeated day in and day out.",
  "It's not that I'm so smart, it's that I stay with problems longer.",
  "Push yourself, because no one else is going to do it for you.",
  "Great things are done by a series of small things brought together.",
  "Motivation gets you going, but habit keeps you growing.",
  "Your future is created by what you do today, not tomorrow.",
  "Do something today that your future self will thank you for.",
  "The only bad workout is the one that didn't happen.",
  "One day or day one. You decide.",
  "Fall in love with the process, not the outcome.",
  "Consistency is what transforms average into excellence.",
];

class QuoteBanner extends StatefulWidget {
  const QuoteBanner({super.key});

  @override
  State<QuoteBanner> createState() => _QuoteBannerState();
}

class _QuoteBannerState extends State<QuoteBanner> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = _dayOfYear % _quotes.length;
  }

  int get _dayOfYear {
    final now = DateTime.now();
    final start = DateTime(now.year, 1, 1);
    return now.difference(start).inDays;
  }

  void _next() {
    setState(() => _index = (_index + 1) % _quotes.length);
  }

  @override
  Widget build(BuildContext context) {
    final quote = _quotes[_index];

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _next,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -10,
                top: -10,
                child: Text(
                  "“",
                  style: TextStyle(
                    fontSize: 110,
                    color: Colors.white.withValues(alpha: 0.12),
                    height: 1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.format_quote,
                            color: Colors.white, size: 16),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Quote of the day",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, animation) {
                      final slide = Tween<Offset>(
                        begin: const Offset(0.02, 0.1),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                      );
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(position: slide, child: child),
                      );
                    },
                    child: Text(
                      '"$quote"',
                      key: ValueKey(_index),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        height: 1.45,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(width: 24, height: 1.5,
                          color: Colors.white.withValues(alpha: 0.55)),
                      const SizedBox(width: 8),
                      Text(
                        "— DailyRoutine  •  tap for another",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}