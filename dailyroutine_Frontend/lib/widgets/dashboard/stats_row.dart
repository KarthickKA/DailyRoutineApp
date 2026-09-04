import 'package:flutter/material.dart';

import '../../models/task_model.dart';
import '../../theme/app_theme.dart';
import '../stat_card.dart';

class StatsRow extends StatelessWidget {
  final List<Task> tasks;

  const StatsRow({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final total = tasks.length;
    final done = tasks.where((t) => t.completed).length;
    final pending = total - done;

    return Row(
      children: [
        Expanded(
          child: StatCard(
            icon: Icons.list_alt,
            animatedValue: total,
            label: 'Tasks',
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatCard(
            icon: Icons.check_circle,
            animatedValue: done,
            label: 'Done',
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatCard(
            icon: Icons.pending_actions,
            animatedValue: pending,
            label: 'Pending',
            color: Colors.redAccent,
          ),
        ),
      ],
    );
  }
}
