import 'package:flutter/material.dart';

import '../helpers/snackbar_helper.dart';
import '../models/habit_model.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_counter.dart';
import '../widgets/celebration.dart';
import '../widgets/empty_state.dart';
import '../widgets/entrance.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_fab.dart';
import '../widgets/gradient_pill.dart';
import '../widgets/week_strip.dart';

const _habitIcons = [
  '💧', '🏃', '📖', '🧘', '😴', '🥗', '🏋️', '✍️', '🌅', '🚭',
  '💊', '🎸', '🧹', '☀️', '🌙', '🧠', '🙏', '☕', '🦷', '📵',
];

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  List<Habit> habits = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadHabits();
  }

  Future<void> loadHabits() async {
    final data = await ApiService.getHabits();
    if (!mounted) return;
    setState(() {
      habits = data as List<Habit>;
      isLoading = false;
    });
  }

  Future<void> openAddHabit() async {
    final result = await showModalBottomSheet<_HabitDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _AddHabitSheet(),
    );

    if (result != null) {
      final habit = await ApiService.createHabit(result.name, result.icon);
      if (habit != null && mounted) {
        setState(() => habits.insert(0, Habit.fromJson(habit)));
      }
    }
  }

  Future<void> toggleCheckIn(Habit habit) async {
    final result = await ApiService.checkInHabit(habit.id);
    if (result != null && mounted) {
      setState(() {
        final i = habits.indexWhere((h) => h.id == habit.id);
        if (i != -1) {
          habits[i] = Habit.fromJson(result);
        }
      });
      if (result['checkedIn'] == true) {
        showCelebration(
          context,
          title: "Habit checked! 💪",
          subtitle: "+5 XP • +1 💎",
        );
      }
    }
  }

  Future<void> confirmDelete(Habit habit) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Habit"),
        content: Text('Stop tracking "${habit.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete", style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok == true) {
      final success = await ApiService.deleteHabit(habit.id);
      if (success != null && mounted) {
        setState(() => habits.removeWhere((h) => h.id == habit.id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final checkedToday = habits.where((h) => h.completedToday).length;
    final totalHabits = habits.length;

    return Scaffold(
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: GradientFab(
          heroTag: 'habits_fab',
          onPressed: openAddHabit,
          icon: Icons.add,
          label: "New Habit",
        ),
      ),
      body: isLoading
          ? ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: const [
                SizedBox(height: 40),
                Center(child: CircularProgressIndicator()),
                SizedBox(height: 24),
                SkeletonTile(height: 90),
                SizedBox(height: 10),
                SkeletonTile(height: 90),
                SizedBox(height: 10),
                SkeletonTile(height: 90),
              ],
            )
          : RefreshIndicator(
              onRefresh: loadHabits,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                children: [
                  Entrance(
                    offset: 0.04,
                    child: const Text(
                      "Habit Tracker",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Entrance(
                    delay: const Duration(milliseconds: 80),
                    offset: 0.04,
                    child: Text(
                      "$checkedToday/$totalHabits habits checked today • +5 XP each",
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodySmall?.color,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Entrance(
                    delay: const Duration(milliseconds: 140),
                    offset: 0.04,
                    child: _progressHero(checkedToday, totalHabits),
                  ),
                  const SizedBox(height: 18),
                  if (habits.isEmpty)
                    EmptyState(
                      emoji: "🌱",
                      title: "Build lasting habits",
                      message:
                          "One tiny habit, done every day, becomes who you are. Tap + to plant your first one.",
                      actionLabel: "Add a habit",
                      onAction: openAddHabit,
                    )
                  else
                    ...habits.map((h) => _habitCard(h)),
                ],
              ),
            ),
    );
  }

  Widget _progressHero(int done, int total) {
    final frac = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    return GlassCard(
      padding: const EdgeInsets.all(18),
      border: Border.all(color: AppColors.success.withValues(alpha: 0.25)),
      child: Row(
        children: [
          ProgressRing(
            progress: frac,
            size: 64,
            strokeWidth: 7,
            label: total == 0 ? "0" : "$done/$total",
            gradient: AppColors.successGradient,
            foreground: AppColors.success,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Today's check-ins",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  done == 0
                      ? "Tap a habit to check it in."
                      : done == total
                          ? "Beautiful — every habit done today. 🎉"
                          : "${total - done} to go. Tiny wins compound.",
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _habitCard(Habit habit) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        border: Border.all(
          color: habit.completedToday
              ? AppColors.success.withValues(alpha: 0.4)
              : Colors.black.withValues(alpha: 0.04),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: habit.completedToday
                    ? AppColors.success.withValues(alpha: 0.18)
                    : AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(habit.icon, style: const TextStyle(fontSize: 26)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          habit.name,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      if (habit.completedToday)
                        const GradientPill(
                          label: "DONE",
                          emoji: "✓",
                          background: Color(0x3322C55E),
                          foreground: AppColors.success,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      WeekStrip(
                        data: habit.week,
                        color: habit.completedToday
                            ? AppColors.success
                            : AppColors.primary,
                        size: 18,
                      ),
                      IconButton(
                        tooltip: "Delete habit",
                        onPressed: () => confirmDelete(habit),
                        icon: Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () => toggleCheckIn(habit),
              child: AnimatedContainer(
                duration: AppSpacing.fast,
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: habit.completedToday
                      ? AppColors.success
                      : Colors.transparent,
                  border: Border.all(
                    color: habit.completedToday
                        ? AppColors.success
                        : Colors.grey.shade400,
                    width: 2,
                  ),
                  shape: BoxShape.circle,
                ),
                child: habit.completedToday
                    ? const Icon(Icons.check,
                        color: Colors.white, size: 22)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitDraft {
  final String name;
  final String icon;
  _HabitDraft(this.name, this.icon);
}

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet();

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final nameController = TextEditingController();
  String selectedIcon = _habitIcons.first;

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: AppColors.successGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.favorite,
                    color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              const Text(
                "New Habit",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "Pick something tiny. Small, daily, repeat.",
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).textTheme.bodySmall?.color,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: "Habit name (e.g. Drink water)",
              prefixIcon: Icon(Icons.flag_outlined, size: 20),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            "Pick an icon",
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _habitIcons.map((icon) {
              final selected = selectedIcon == icon;
              return GestureDetector(
                onTap: () => setState(() => selectedIcon = icon),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey.shade300,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Text(icon, style: const TextStyle(fontSize: 22)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isEmpty) {
                  showAppSnackBar(context, "Enter a habit name");
                  return;
                }
                Navigator.pop(context, _HabitDraft(name, selectedIcon));
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text("Create Habit"),
            ),
          ),
        ],
      ),
    );
  }
}