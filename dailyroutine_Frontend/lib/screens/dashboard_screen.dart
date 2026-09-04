import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'add_edit_task_sheet.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.onNavigateToProfile,
    this.onNavigateToAnalytics,
    this.onNavigateToLeaderboard,
    this.onNavigateToStore,
  });
  final VoidCallback? onNavigateToProfile;
  final VoidCallback? onNavigateToAnalytics;
  final VoidCallback? onNavigateToLeaderboard;
  final VoidCallback? onNavigateToStore;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Task> tasks = [];
  Map<String, dynamic>? dailyChallenge;
  int currentStreak = 0;
  int longestStreak = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadAll();
  }

  Future<void> loadAll() async {
    setState(() => isLoading = true);
    final results = await Future.wait([
      ApiService.fetchTasks(),
      ApiService.getDailyTask(),
      ApiService.getStreak(),
    ]);
    if (!mounted) return;
    setState(() {
      tasks = results[0] as List<Task>;
      dailyChallenge = results[1] as Map<String, dynamic>?;
      final streak = results[2] as Map<String, dynamic>?;
      currentStreak = streak?['currentStreak'] ?? 0;
      longestStreak = streak?['longestStreak'] ?? 0;
      isLoading = false;
    });
  }

  // ─── ACTIONS ──────────────────────────────────────────
  void openAddTask() async {
    final newTask = await showAddEditTaskSheet(context);
    if (newTask != null) setState(() => tasks.insert(0, newTask));
  }

  void openEditTask(Task task, int index) async {
    final updated = await showAddEditTaskSheet(context, task: task);
    if (updated != null) setState(() => tasks[index] = updated);
  }

  void onCompleteTask(int taskId, int index) async {
    final success = await ApiService.completeTask(taskId);
    if (success) setState(() => tasks[index] = tasks[index].copyWith(completed: true));
  }

  void onDeleteTask(int taskId, int index) async {
    final removed = tasks[index];
    setState(() => tasks.removeAt(index));
    final success = await ApiService.deleteTask(taskId);
    if (!success) {
      setState(() => tasks.insert(index, removed));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to delete task")),
        );
      }
    }
  }

  void confirmDelete(int taskId, int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Delete Task"),
        content: Text('Delete "${tasks[index].title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onDeleteTask(taskId, index);
            },
            child: const Text("Delete", style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  Future<void> completeDailyChallenge() async {
    if (dailyChallenge == null || dailyChallenge!['completed'] == true) return;
    final result = await ApiService.completeDailyTask(dailyChallenge!['id']);
    if (result != null) {
      setState(() {
        dailyChallenge!['completed'] = true;
        currentStreak = result['currentStreak'] ?? currentStreak + 1;
        longestStreak = result['longestStreak'] ?? longestStreak;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("🔥 Streak: $currentStreak days!"),
            backgroundColor: AppColors.streakOrange,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  // ─── BUILD ────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final pending = tasks.where((t) => !t.completed).toList();
    final completed = tasks.where((t) => t.completed).toList();
    final completionPct = tasks.isEmpty ? 0.0 : completed.length / tasks.length;

    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        onPressed: openAddTask,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadAll,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // ── Header ──
                  SliverToBoxAdapter(
                    child: _DashboardHeader(
                      currentStreak: currentStreak,
                      completionPct: completionPct,
                      doneCount: completed.length,
                      taskCount: tasks.length,
                    ),
                  ),

                  // ── Daily challenge ──
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      child: _ChallengeSection(
                        data: dailyChallenge,
                        onComplete: completeDailyChallenge,
                      ),
                    ),
                  ),

                  // ── Tasks header ──
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Tasks',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF1A1A2E),
                            ),
                          ),
                          if (tasks.isNotEmpty)
                            Text(
                              '${completed.length}/${tasks.length}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade400,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // ── Task list ──
                  if (tasks.isEmpty)
                    SliverToBoxAdapter(child: _EmptyState())
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (index < pending.length) {
                              return _TaskTile(
                                task: pending[index],
                                onTap: () => openEditTask(pending[index], tasks.indexOf(pending[index])),
                                onComplete: () => onCompleteTask(pending[index].id, tasks.indexOf(pending[index])),
                                onDelete: () => confirmDelete(pending[index].id, tasks.indexOf(pending[index])),
                              );
                            }
                            final ci = index - pending.length;
                            final task = completed[ci];
                            return _TaskTile(
                              task: task,
                              onTap: null,
                              onComplete: null,
                              onDelete: () => confirmDelete(task.id, tasks.indexOf(task)),
                            );
                          },
                          childCount: pending.length + completed.length,
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

// ─── HEADER ───────────────────────────────────────────────
class _DashboardHeader extends StatelessWidget {

  final int currentStreak;
  final double completionPct;
  final int doneCount;
  final int taskCount;
  const _DashboardHeader({
    required this.currentStreak,
    required this.completionPct,
    required this.doneCount,
    required this.taskCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 12, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Greeting row ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _greeting(),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey.shade400),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Daily Routine',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1A1A2E),
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
              // ── Streak badge ──
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Text(
                      '$currentStreak',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.streakOrange,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ── Stats row ──
          Row(
            children: [
              _StatCard(
                label: 'Done',
                value: '$doneCount',
                color: AppColors.success,
                icon: Icons.check_circle_outline_rounded,
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: 'Total',
                value: '$taskCount',
                color: AppColors.primary,
                icon: Icons.list_alt_rounded,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Progress',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade400,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: completionPct,
                          minHeight: 6,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${(completionPct * 100).toInt()}% complete',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning ☀️';
    if (h < 17) return 'Good afternoon 👋';
    return 'Good evening 🌙';
  }
}

// ─── STAT CARD ────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── CHALLENGE SECTION ────────────────────────────────────
class _ChallengeSection extends StatelessWidget {
  final Map<String, dynamic>? data;
  final VoidCallback onComplete;
  const _ChallengeSection({required this.data, required this.onComplete});

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.bolt_rounded, size: 20, color: AppColors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No challenge today',
                    style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey.shade600, fontSize: 14),
                  ),
                  Text(
                    'Come back tomorrow!',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final isCompleted = data!['completed'] == true;
    final challenge = data!['challenge'] as Map<String, dynamic>?;
    final title = challenge?['title'] ?? 'Challenge';
    final desc = challenge?['description'] ?? '';
    final difficulty = challenge?['difficulty'] ?? '';
    final xp = challenge?['xpReward'] ?? 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isCompleted ? const Color(0xFFF0FDF4) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted ? AppColors.success.withValues(alpha: 0.2) : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _diffColor(difficulty).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  difficulty.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: _diffColor(difficulty),
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '⭐ +$xp XP',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          if (desc.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(desc, style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: isCompleted ? null : onComplete,
              style: ElevatedButton.styleFrom(
                backgroundColor: isCompleted ? AppColors.success : AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.success.withValues(alpha: 0.1),
                disabledForegroundColor: AppColors.success,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: Text(
                isCompleted ? '✅ Completed' : 'Complete',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _diffColor(String d) {
    switch (d.toLowerCase()) {
      case 'easy': return AppColors.success;
      case 'medium': return AppColors.warning;
      case 'hard': return AppColors.danger;
      default: return Colors.grey;
    }
  }
}

// ─── TASK TILE ────────────────────────────────────────────
class _TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onComplete;
  final VoidCallback onDelete;

  const _TaskTile({
    required this.task,
    this.onTap,
    this.onComplete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final catColor = TaskCategory.color[task.category] ?? AppColors.primary;

    return Dismissible(
      key: Key('task_${task.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.danger.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 22),
      ),
      confirmDismiss: (_) async {
        onDelete();
        return false;
      },
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: task.completed ? AppColors.success.withValues(alpha: 0.15) : Colors.grey.shade100),
          ),
          child: Row(
            children: [
              // ── Check circle ──
              GestureDetector(
                onTap: onComplete,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: task.completed ? AppColors.success : Colors.transparent,
                    shape: BoxShape.circle,
                    border: task.completed ? null : Border.all(color: catColor.withValues(alpha: 0.4), width: 2),
                  ),
                  child: Icon(
                    task.completed ? Icons.check_rounded : Icons.add_rounded,
                    size: 18,
                    color: task.completed ? Colors.white : catColor.withValues(alpha: 0.6),
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // ── Content ──
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        decoration: task.completed ? TextDecoration.lineThrough : null,
                        color: task.completed ? Colors.grey.shade400 : const Color(0xFF1A1A2E),
                      ),
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        task.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                      ),
                    ],
                  ],
                ),
              ),

              // ── Actions ──
              if (!task.completed && onComplete != null) ...[
                Icon(Icons.chevron_right_rounded, color: Colors.grey.shade300, size: 22),
              ] else if (task.completed)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── EMPTY STATE ──────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.add_task_rounded, size: 28, color: Colors.grey.shade300),
          ),
          const SizedBox(height: 16),
          Text(
            'No tasks yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap + to add your first task',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }
}
