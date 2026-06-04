import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/api_service.dart';
import 'add_edit_task_sheet.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  List<Task> tasks          = [];
  Map<String, dynamic>? dailyChallenge;
  int currentStreak         = 0;
  int longestStreak         = 0;
  bool isLoading            = true;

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

    setState(() {
      tasks          = results[0] as List<Task>;
      dailyChallenge = results[1] as Map<String, dynamic>?;
      final streak   = results[2] as Map<String, dynamic>?;
      currentStreak  = streak?['currentStreak'] ?? 0;
      longestStreak  = streak?['longestStreak']  ?? 0;
      isLoading      = false;
    });
  }

  // ─── TASK ACTIONS ─────────────────────────────────────────

  void openAddTask() async {
    final newTask = await showAddEditTaskSheet(context);
    if (newTask != null) {
      setState(() => tasks.insert(0, newTask));
    }
  }

  void openEditTask(Task task, int index) async {
    final updated = await showAddEditTaskSheet(context, task: task);
    if (updated != null) {
      setState(() => tasks[index] = updated);
    }
  }

  void onCompleteTask(int taskId, int index) async {
    final success = await ApiService.completeTask(taskId);
    if (success) {
      setState(() => tasks[index] = tasks[index].copyWith(completed: true));
    }
  }

  void onDeleteTask(int taskId, int index) async {
    // Optimistic removal
    final removed = tasks[index];
    setState(() => tasks.removeAt(index));

    final success = await ApiService.deleteTask(taskId);
    if (!success) {
      // Restore if failed
      setState(() => tasks.insert(index, removed));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to delete task")),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Task deleted"),
            action: SnackBarAction(
              label: "Undo",
              onPressed: () async {
                final restored = await ApiService.createTask(
                    removed.title, removed.description);
                if (restored != null) {
                  setState(() => tasks.insert(index, restored));
                }
              },
            ),
          ),
        );
      }
    }
  }

  void confirmDelete(int taskId, int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Task"),
        content: Text('Delete "${tasks[index].title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onDeleteTask(taskId, index);
            },
            child: const Text("Delete",
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // ─── DAILY CHALLENGE ──────────────────────────────────────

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
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  // ─── BUILD ────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),

      appBar: AppBar(
        title: const Text("Daily Routine",
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
            tooltip: "Profile",
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: openAddTask,
        icon: const Icon(Icons.add),
        label: const Text("Add Task"),
        backgroundColor: Colors.indigo,
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: loadAll,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              _streakCard(),
              const SizedBox(height: 24),

              _dailyChallengeSection(),
              const SizedBox(height: 28),

              _tasksSection(),
            ],
          ),
        ),
      ),
    );
  }

  // ─── WIDGETS ──────────────────────────────────────────────

  Widget _streakCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFFAB40)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Text("🔥", style: TextStyle(fontSize: 40)),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("$currentStreak Day Streak",
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              Text("Best: $longestStreak days",
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dailyChallengeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Today's Challenge",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        if (dailyChallenge == null)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text("No challenge today."),
            ),
          )
        else
          _buildChallengeCard(),
      ],
    );
  }

  Widget _buildChallengeCard() {
    final isCompleted = dailyChallenge!['completed'] == true;
    final challengeData =
    dailyChallenge!['challenge'] as Map<String, dynamic>?;
    final title       = challengeData?['title']       ?? 'Challenge';
    final description = challengeData?['description'] ?? '';
    final difficulty  = challengeData?['difficulty']  ?? '';
    final xpReward    = challengeData?['xpReward']    ?? 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCompleted ? Colors.green.shade50 : Colors.blue.shade50,
        border: Border.all(
          color: isCompleted ? Colors.green.shade300 : Colors.blue.shade200,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _difficultyColor(difficulty),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(difficulty,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 11)),
              ),
            ],
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(description,
                style: TextStyle(color: Colors.grey.shade700)),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("⭐ +$xpReward XP",
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              ElevatedButton(
                onPressed: isCompleted ? null : completeDailyChallenge,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  isCompleted ? Colors.green : Colors.blue,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(isCompleted ? "Done ✅" : "Complete",
                    style: const TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tasksSection() {
    final pending   = tasks.where((t) => !t.completed).toList();
    final completed = tasks.where((t) => t.completed).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("My Tasks",
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            Text(
              "${completed.length}/${tasks.length} done",
              style: TextStyle(
                  color: Colors.grey.shade600, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 10),

        if (tasks.isEmpty)
          Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.checklist,
                        size: 40, color: Colors.grey.shade400),
                    const SizedBox(height: 8),
                    const Text("No tasks yet. Tap + to add one!"),
                  ],
                ),
              ),
            ),
          )
        else ...[
          // Pending tasks first
          ...pending.asMap().entries.map((e) =>
              _taskTile(e.value, tasks.indexOf(e.value))),

          // Completed tasks
          if (completed.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text("Completed (${completed.length})",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...completed.asMap().entries.map((e) =>
                _taskTile(e.value, tasks.indexOf(e.value))),
          ],
        ],
      ],
    );
  }

  Widget _taskTile(Task task, int index) {
    return Dismissible(
      key: Key('task_${task.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 8),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        confirmDelete(task.id, index);
        return false; // we handle deletion manually
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          onTap: task.completed ? null : () => openEditTask(task, index),
          leading: IconButton(
            icon: Icon(
              task.completed
                  ? Icons.check_circle
                  : Icons.circle_outlined,
              color: task.completed ? Colors.green : Colors.grey,
            ),
            onPressed: task.completed
                ? null
                : () => onCompleteTask(task.id, index),
          ),
          title: Text(
            task.title,
            style: TextStyle(
              decoration:
              task.completed ? TextDecoration.lineThrough : null,
              color: task.completed ? Colors.grey : Colors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: task.description.isNotEmpty
              ? Text(task.description,
              style: TextStyle(color: Colors.grey.shade500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis)
              : null,
          trailing: task.completed
              ? null
              : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined,
                    size: 20, color: Colors.indigo),
                onPressed: () => openEditTask(task, index),
                tooltip: "Edit",
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    size: 20, color: Colors.red),
                onPressed: () => confirmDelete(task.id, index),
                tooltip: "Delete",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _difficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':   return Colors.green;
      case 'medium': return Colors.orange;
      case 'hard':   return Colors.red;
      default:       return Colors.grey;
    }
  }
}
