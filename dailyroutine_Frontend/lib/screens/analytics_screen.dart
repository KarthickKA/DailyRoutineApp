import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_pill.dart';
import '../widgets/section_header.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  Map<String, dynamic>? data;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final result = await ApiService.getWeeklyAnalytics();
    if (!mounted) return;
    setState(() {
      data = result;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Analytics",
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Your last 7 days at a glance",
                          style: TextStyle(
                            color: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.color,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _summaryRow(),
                        const SizedBox(height: 20),
                        _chart(),
                        const SizedBox(height: 24),
                        const SectionHeader(
                          title: "Activity breakdown",
                          icon: Icons.insights_outlined,
                        ),
                        const SizedBox(height: 12),
                        _legend(),
                        const SizedBox(height: 16),
                        _weeklyTable(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  List<dynamic> get _days => (data?['days'] as List? ?? []);

  Widget _summaryRow() {
    final tasksDone = data?['totalTasksDone'] ?? 0;
    final checkIns = data?['totalCheckIns'] ?? 0;
    final best = _bestDay();

    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            Icons.task_alt,
            "$tasksDone",
            "Tasks done",
            AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            Icons.favorite,
            "$checkIns",
            "Habit check-ins",
            AppColors.success,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            Icons.emoji_events,
            best.$1,
            best.$2,
            AppColors.streakOrange,
          ),
        ),
      ],
    );
  }

  (String, String) _bestDay() {
    if (_days.isEmpty) return ('-', 'Best day');
    dynamic best = _days.first;
    for (final d in _days) {
      final score = (d['tasks'] ?? 0) + (d['habits'] ?? 0);
      final bestScore = (best['tasks'] ?? 0) + (best['habits'] ?? 0);
      if (score > bestScore) best = d;
    }
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final date = DateTime.parse(best['date']);
    return (labels[date.weekday - 1], 'Best day');
  }

  Widget _summaryCard(
      IconData icon, String value, String label, Color color) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      border: Border.all(color: color.withValues(alpha: 0.2)),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodySmall?.color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chart() {
    final maxVal = _maxValue();
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "This week",
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 16,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Tasks & habit check-ins per day",
            style: TextStyle(
              color: Theme.of(context).textTheme.bodySmall?.color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (i) {
                final day = i < _days.length ? _days[i] : null;
                final tasks = (day?['tasks'] ?? 0) as int;
                final habits = (day?['habits'] ?? 0) as int;
                final total = tasks + habits;
                final tasksFrac = maxVal == 0 ? 0.0 : (tasks / maxVal);
                final habitsFrac = maxVal == 0 ? 0.0 : (habits / maxVal);
                final totalFrac = maxVal == 0 ? 0.0 : (total / maxVal);

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (total > 0)
                          Text(
                            "$total",
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        const SizedBox(height: 4),
                        Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            // Habits bar (back)
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: habitsFrac),
                              duration: AppSpacing.slow,
                              curve: Curves.easeOutCubic,
                              builder: (_, v, _) => Container(
                                width: double.infinity,
                                height: 150 * v,
                                decoration: BoxDecoration(
                                  color: AppColors.success
                                      .withValues(alpha: 0.85),
                                  borderRadius: const BorderRadius.vertical(
                                    bottom: Radius.circular(6),
                                  ),
                                ),
                              ),
                            ),
                            // Tasks bar (front, stacked)
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: tasksFrac),
                              duration: AppSpacing.slow,
                              curve: Curves.easeOutCubic,
                              builder: (_, v, _) => Container(
                                width: double.infinity,
                                height: 150 * v,
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(
                                      totalFrac > 0 ? 6 : 0),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          labels[i],
                          style: TextStyle(
                            color: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.color,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  int _maxValue() {
    var max = 0;
    for (final d in _days) {
      final v = ((d['tasks'] ?? 0) as int) + ((d['habits'] ?? 0) as int);
      if (v > max) max = v;
    }
    return max;
  }

  Widget _legend() {
    return Row(
      children: [
        _legendItem(AppColors.primary, "Tasks completed"),
        const SizedBox(width: 20),
        _legendItem(AppColors.success, "Habit check-ins"),
      ],
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _weeklyTable() {
    const dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: List.generate(7, (i) {
          final day = i < _days.length ? _days[i] : null;
          final tasks = (day?['tasks'] ?? 0) as int;
          final habits = (day?['habits'] ?? 0) as int;
          final isToday = day != null && _isToday(day['date']);
          final total = tasks + habits;

          return Container(
            decoration: BoxDecoration(
              color: isToday
                  ? AppColors.primary.withValues(alpha: 0.06)
                  : Colors.transparent,
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: isToday ? AppColors.primaryGradient : null,
                      color: isToday
                          ? null
                          : Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      (day?['date'] as String? ?? '').split('-').last,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: isToday
                            ? Colors.white
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  title: Text(
                    isToday ? "Today" : dayLabels[i],
                    style: TextStyle(
                      fontWeight: isToday ? FontWeight.w900 : FontWeight.w700,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GradientPill.tonal(
                        label: "$tasks",
                        icon: Icons.task_alt,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      GradientPill.tonal(
                        label: "$habits",
                        icon: Icons.favorite,
                        color: AppColors.success,
                      ),
                      if (isToday && total > 0) ...[
                        const SizedBox(width: 8),
                        const GradientPill(
                          label: "TODAY",
                          emoji: "📍",
                          background: Color(0x1A6366F1),
                          foreground: AppColors.primary,
                        ),
                      ],
                    ],
                  ),
                ),
                if (i != 6) const Divider(height: 1, indent: 60),
              ],
            ),
          );
        }),
      ),
    );
  }

  bool _isToday(dynamic date) {
    if (date == null) return false;
    final d = DateTime.parse(date.toString());
    final now = DateTime.now();
    return d.year == now.year &&
        d.month == now.month &&
        d.day == now.day;
  }
}