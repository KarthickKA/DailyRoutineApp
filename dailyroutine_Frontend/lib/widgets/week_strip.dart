import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 7-day strip used by habits + analytics. `data` is a list of 7 booleans
/// (oldest → today). Optional progress values (0..1) render partial fills.
class WeekStrip extends StatelessWidget {
  final List<bool> data;
  final List<double>? progress; // 0..1 per day, partial fill
  final List<String>? labels; // 7 short labels, optional
  final Color color;
  final double size;
  final bool highlightToday;

  const WeekStrip({
    super.key,
    required this.data,
    this.progress,
    this.labels,
    this.color = AppColors.success,
    this.size = 18,
    this.highlightToday = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final useLabels = labels ?? defaultLabels;
    final todayIdx = DateTime.now().weekday - 1;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(7, (i) {
        final done = data.length == 7 && data[i];
        final partial = (progress?.elementAt(i) ?? 0).clamp(0.0, 1.0);
        final isToday = highlightToday && i == todayIdx;
        return Padding(
          padding: const EdgeInsets.only(right: 5),
          child: Column(
            children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: done
                      ? color
                      : (partial > 0
                          ? color.withValues(alpha: 0.2 + 0.5 * partial)
                          : (isDark ? Colors.white12 : Colors.grey.shade200)),
                  shape: BoxShape.circle,
                  border: isToday && !done
                      ? Border.all(color: color, width: 1.6)
                      : null,
                ),
                alignment: Alignment.center,
                child: done
                    ? Icon(Icons.check, size: size * 0.6, color: Colors.white)
                    : null,
              ),
              const SizedBox(height: 3),
              Text(
                useLabels[i],
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                  color: isToday
                      ? color
                      : Colors.grey.shade500,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}