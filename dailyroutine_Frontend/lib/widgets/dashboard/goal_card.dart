import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../animated_counter.dart';
import '../glass_card.dart';
import '../gradient_pill.dart';

class GoalCard extends StatelessWidget {
  final int todayXp;
  final int goal;
  final VoidCallback? onPickGoal;

  const GoalCard({
    super.key,
    required this.todayXp,
    required this.goal,
    this.onPickGoal,
  });

  @override
  Widget build(BuildContext context) {
    final done = todayXp >= goal;
    final frac = (todayXp / goal).clamp(0.0, 1.0).toDouble();

    return GlassCard(
      onTap: onPickGoal,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          ProgressRing(
            progress: frac,
            size: 64,
            strokeWidth: 7,
            label: done ? '\u{1F3AF}' : '$todayXp',
            sublabel: done ? null : '/$goal',
            gradient: done
                ? AppColors.successGradient
                : AppColors.primaryGradient,
            foreground: done ? AppColors.success : AppColors.primary,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        done ? 'Daily goal reached!' : 'Daily XP goal',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    if (done)
                      const GradientPill(
                        label: 'DONE',
                        emoji: '\u{1F3AF}',
                        background: Color(0x3322C55E),
                        foreground: AppColors.success,
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  done
                      ? 'Awesome focus. Keep it rolling! \u{1F525}'
                      : '$todayXp / $goal XP today \u2014 you\u2019ve got this',
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodySmall?.color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onPickGoal,
            icon: const Icon(Icons.tune),
            tooltip: 'Change daily goal',
          ),
        ],
      ),
    );
  }
}
