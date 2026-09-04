import 'package:flutter/material.dart';

import '../helpers/snackbar_helper.dart';
import '../models/task_model.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_counter.dart';
import '../widgets/celebration.dart';
import '../widgets/empty_state.dart';
import '../widgets/entrance.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_fab.dart';
import '../widgets/gradient_pill.dart';
import '../widgets/reflection_dialog.dart';
import 'add_edit_task_sheet.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  List<Task> tasks = [];
  bool isLoading = true;
  String filter = 'All';

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  Future<void> loadTasks() async {
    final data = await ApiService.fetchTasks();
    if (!mounted) return;
    setState(() {
      tasks = data;
      isLoading = false;
    });
  }

  // ─── ACTIONS ──────────────────────────────────────────────

  void openAddTask() async {
    final newTask = await showAddEditTaskSheet(context);
    if (newTask != null) {
      setState(() => tasks.insert(0, newTask));
    }
  }

  void openEditTask(Task task) async {
    final updated = await showAddEditTaskSheet(context, task: task);
    if (updated != null) {
      setState(() {
        final i = tasks.indexWhere((t) => t.id == task.id);
        if (i != -1) tasks[i] = updated;
      });
    }
  }

  void onCompleteTask(Task task) async {
    final note = await _askCompletionNote();
    if (note == null || !mounted) return;

    final success = await ApiService.completeTask(task.id);
    if (!mounted) return;

    if (success) {
      setState(() {
        final i = tasks.indexWhere((t) => t.id == task.id);
        if (i != -1) {
          tasks[i] = tasks[i].copyWith(completed: true, completionNote: note);
        }
      });
      showCelebration(
        context,
        title: "Task done! 🎉",
        subtitle: "+10 XP • +2 💎",
      );
    } else {
      showAppSnackBar(context, "Failed to complete task");
    }
  }

  Future<String?> _askCompletionNote() {
    return ReflectionDialog.show(
      context,
      message:
          "One honest line turns a checkmark into a real win — and a memory you'll look back on while chasing your goals. This is only for you.",
      hint: "e.g. Finished the report, went for that run",
    );
  }

  void confirmDelete(Task task) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Task"),
        content: Text('Delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await ApiService.deleteTask(task.id);
              if (success && mounted) {
                setState(() => tasks.removeWhere((t) => t.id == task.id));
                showAppSnackBar(context, "Task deleted");
              } else if (mounted) {
                showAppSnackBar(context, "Failed to delete task");
              }
            },
            child: const Text("Delete", style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  // ─── BUILD ────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final filtered = filter == 'All'
        ? tasks
        : tasks.where((t) => t.category == filter).toList();
    final done = filtered.where((t) => t.completed).length;
    final pending = filtered.length - done;

    return Scaffold(
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: GradientFab(
          heroTag: 'tasks_fab',
          onPressed: openAddTask,
          icon: Icons.add,
          label: "Add Task",
        ),
      ),
      body: isLoading
          ? ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: const [
                SkeletonTile(height: 30, radius: 8),
                SizedBox(height: 12),
                SkeletonTile(height: 30, radius: 8),
                SizedBox(height: 16),
                SkeletonTile(height: 84),
                SizedBox(height: 8),
                SkeletonTile(height: 84),
                SizedBox(height: 8),
                SkeletonTile(height: 84),
              ],
            )
          : RefreshIndicator(
              onRefresh: loadTasks,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                children: [
                  Entrance(
                    offset: 0.04,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Expanded(
                          child: Text(
                            "My Tasks",
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.6,
                            ),
                          ),
                        ),
                        GradientPill.tonal(
                          label: "$done / ${filtered.length}",
                          icon: Icons.check_circle_outline,
                          color: AppColors.success,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Entrance(
                    delay: const Duration(milliseconds: 80),
                    offset: 0.04,
                    child: Text(
                      "Earn 10 XP + 2 💎 for every task you complete",
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodySmall?.color,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Entrance(
                    delay: const Duration(milliseconds: 140),
                    offset: 0.04,
                    child: _progressHero(done: done, pending: pending),
                  ),
                  const SizedBox(height: 16),
                  Entrance(
                    delay: const Duration(milliseconds: 200),
                    offset: 0.04,
                    child: _filterChips(),
                  ),
                  const SizedBox(height: 14),
                  if (filtered.isEmpty)
                    EmptyState(
                      emoji: "📝",
                      title: filter == 'All'
                          ? "No tasks yet"
                          : "No tasks in $filter",
                      message: filter == 'All'
                          ? "Add a task and earn your first 10 XP."
                          : "Try another category or add a new task.",
                      actionLabel: "Add a task",
                      onAction: openAddTask,
                    )
                  else
                    ...filtered.map((t) => _taskTile(t)),
                ],
              ),
            ),
    );
  }

  Widget _progressHero({required int done, required int pending}) {
    final total = done + pending;
    final frac = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    return GlassCard(
      padding: const EdgeInsets.all(16),
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.18)),
      child: Row(
        children: [
          ProgressRing(
            progress: frac,
            size: 60,
            strokeWidth: 7,
            label: total == 0 ? "0%" : "${(frac * 100).round()}%",
            gradient: AppColors.successGradient,
            foreground: AppColors.success,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Today's momentum",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  total == 0
                      ? "Add a task to start the streak."
                      : "$done done • $pending still ahead",
                  style: TextStyle(
                    fontSize: 12,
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

  Widget _filterChips() {
    final chips = ['All', ...TaskCategory.all];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final c = chips[i];
          final selected = filter == c;
          return ChoiceChip(
            avatar: c == 'All'
                ? null
                : Icon(
                    TaskCategory.icons[c] ?? Icons.apps,
                    size: 14,
                    color: selected
                        ? Colors.white
: TaskCategory.color[c],
                  ),
            label: Text(c),
            selected: selected,
            onSelected: (_) => setState(() => filter = c),
            selectedColor: TaskCategory.color[c],
            labelStyle: TextStyle(
              color: selected ? Colors.white : null,
              fontWeight: FontWeight.w700,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            showCheckmark: false,
          );
        },
      ),
    );
  }

  Widget _taskTile(Task task) {
    final catColor = TaskCategory.color[task.category];
    final prioColor = TaskPriority.color[task.priority];

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        onTap: task.completed ? null : () => openEditTask(task),
        padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
        border: task.completed
            ? Border.all(color: AppColors.success.withValues(alpha: 0.35))
            : Border.all(
                color: catColor?.withValues(alpha: 0.18) ?? Colors.transparent,
              ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: task.completed ? null : () => onCompleteTask(task),
              child: AnimatedContainer(
                duration: AppSpacing.fast,
                width: 36,
                height: 36,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: task.completed
                      ? AppColors.success
                      : Colors.transparent,
                  border: Border.all(
                    color: task.completed
                        ? AppColors.success
                        : Colors.grey.shade400,
                    width: 2,
                  ),
                  shape: BoxShape.circle,
                ),
                child: task.completed
                    ? const Icon(Icons.check, color: Colors.white, size: 20)
                    : null,
              ),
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
                          task.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            decoration: task.completed
                                ? TextDecoration.lineThrough
                                : null,
                            color: task.completed ? Colors.grey : null,
                            letterSpacing: -0.1,
                          ),
                        ),
                      ),
                      if (!task.completed)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              color: Theme.of(context).colorScheme.primary,
                              onPressed: () => openEditTask(task),
                              visualDensity: VisualDensity.compact,
                            ),
                            IconButton(
                              icon:
                                  const Icon(Icons.delete_outline, size: 18),
                              color: AppColors.danger,
                              onPressed: () => confirmDelete(task),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                    ],
                  ),
                  if (task.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      task.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.35,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  if (task.completed && (task.completionNote ?? '').isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("✓",
                              style: TextStyle(
                                color: AppColors.success,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              )),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              task.completionNote ?? '',
                              style: const TextStyle(
                                color: AppColors.success,
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _chip(
                        catColor ?? Colors.grey,
                        TaskCategory.icons[task.category] ?? Icons.apps,
                        task.category ?? 'Task',
                      ),
                      _chip(
                        prioColor ?? Colors.grey,
                        TaskPriority.icons[task.priority] ?? Icons.flag,
                        task.priority ?? 'Normal',
                      ),
                      if (task.completed)
                        const GradientPill(
                          label: "DONE",
                          emoji: "✅",
                          background: Color(0x3322C55E),
                          foreground: AppColors.success,
                        )
                      else
                        const GradientPill(
                          label: "+10 XP",
                          icon: Icons.bolt,
                          background: Color(0x1A6366F1),
                          foreground: AppColors.primary,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(Color color, IconData icon, String label) {
    return GradientPill.tonal(
      label: label,
      icon: icon,
      color: color,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }
}