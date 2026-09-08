import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'focusforge_api.dart';
import 'models.dart';

class FocusForgeState extends ChangeNotifier {
  FocusForgeState(this.api);

  final FocusForgeApi api;

  UserProfile? user;
  TodayDashboard? dashboard;
  List<Challenge> challenges = const [];
  bool loading = true;
  bool demoMode = false;
  String? error;

  bool get authenticated => user != null;

  Future<void> bootstrap() async {
    loading = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('focusforge_token');
    if (token == null) {
      loading = false;
      notifyListeners();
      return;
    }
    api.setToken(token);
    try {
      user = await api.me();
      dashboard = await api.today();
      challenges = await api.challenges();
      demoMode = false;
    } catch (_) {
      _loadDemo();
    }
    loading = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    await _withLoading(() async {
      final session = await api.login(email, password);
      user = session.user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('focusforge_token', session.accessToken);
      dashboard = await api.today();
      challenges = await api.challenges();
      demoMode = false;
    });
  }

  Future<void> register(
    String email,
    String password,
    String displayName,
  ) async {
    await _withLoading(() async {
      final session = await api.register(
        email,
        password,
        displayName,
        DateTime.now().timeZoneName,
      );
      user = session.user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('focusforge_token', session.accessToken);
      dashboard = await api.completeOnboarding(
        persona: 'professional',
        goals: const ['focus'],
        focusStyle: 'pomodoro',
        coachTone: 'gentle',
      );
      challenges = await api.challenges();
      demoMode = false;
    });
  }

  Future<void> useDemo() async {
    _loadDemo();
    loading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('focusforge_token');
    user = null;
    dashboard = null;
    demoMode = false;
    notifyListeners();
  }

  Future<void> createGoal(String title) async {
    if (title.trim().isEmpty) return;
    if (demoMode) {
      final current = dashboard!;
      final goal = Goal(
        id: _id(),
        title: title.trim(),
        category: 'focus',
        status: 'ACTIVE',
        progressPercent: 0,
        targetDate: DateTime.now()
            .add(const Duration(days: 30))
            .toIso8601String()
            .substring(0, 10),
      );
      dashboard = _copyDashboard(current, goals: [goal, ...current.goals]);
      notifyListeners();
      return;
    }
    await _withLoading(
      () async => dashboard = await api.createGoal(title.trim()),
    );
  }

  Future<void> createHabit(String title) async {
    if (title.trim().isEmpty) return;
    if (demoMode) {
      final current = dashboard!;
      final habit = Habit(
        id: _id(),
        title: title.trim(),
        category: 'routine',
        active: true,
        checkedInToday: false,
      );
      dashboard = _copyDashboard(current, habits: [habit, ...current.habits]);
      notifyListeners();
      return;
    }
    await _withLoading(
      () async => dashboard = await api.createHabit(title.trim()),
    );
  }

  Future<void> createTask(String title) async {
    if (title.trim().isEmpty) return;
    if (demoMode) {
      final current = dashboard!;
      final task = TaskItem(
        id: _id(),
        title: title.trim(),
        status: 'TODO',
        dueDate: current.date,
        estimatedMinutes: 25,
        source: 'MANUAL',
        priority: 2,
      );
      dashboard = _copyDashboard(current, tasks: [task, ...current.tasks]);
      notifyListeners();
      return;
    }
    await _withLoading(
      () async => dashboard = await api.createTask(title.trim()),
    );
  }

  Future<void> completeTask(TaskItem task) async {
    if (demoMode) {
      final current = dashboard!;
      final updated = current.tasks
          .map(
            (item) => item.id == task.id ? item.copyWith(status: 'DONE') : item,
          )
          .toList();
      dashboard = _copyDashboard(
        current,
        tasks: updated,
        gamification: Gamification(
          xp: current.gamification.xp + 50,
          level: ((current.gamification.xp + 50) ~/ 1000) + 1,
          currentStreak: current.gamification.currentStreak,
          bestStreak: current.gamification.bestStreak,
          streakFreezes: current.gamification.streakFreezes,
        ),
      );
      notifyListeners();
      return;
    }
    await _withLoading(() async => dashboard = await api.completeTask(task.id));
  }

  Future<void> checkinHabit(Habit habit) async {
    if (demoMode) {
      final current = dashboard!;
      final updated = current.habits
          .map(
            (item) => item.id == habit.id
                ? item.copyWith(checkedInToday: true)
                : item,
          )
          .toList();
      dashboard = _copyDashboard(current, habits: updated);
      notifyListeners();
      return;
    }
    await _withLoading(
      () async => dashboard = await api.checkinHabit(habit.id),
    );
  }

  Future<void> generateDailyTasks() async {
    if (demoMode) {
      final current = dashboard!;
      final generated = current.goals.take(3).map((goal) {
        return TaskItem(
          id: _id(),
          title: 'Move forward on ${goal.title}',
          description: 'One visible action connected to your goal.',
          status: 'TODO',
          dueDate: current.date,
          estimatedMinutes: 25,
          source: 'AI',
          priority: 1,
          goalId: goal.id,
        );
      }).toList();
      dashboard = _copyDashboard(
        current,
        tasks: [...generated, ...current.tasks],
        aiTopTask: generated.isEmpty ? current.aiTopTask : generated.first,
      );
      notifyListeners();
      return;
    }
    await _withLoading(() async {
      await api.generateDailyTasks(75);
      dashboard = await api.today();
    });
  }

  Future<String> coach(String message) async {
    if (demoMode) {
      if (message.toLowerCase().contains('stuck')) {
        return 'Shrink the task until it takes five minutes. The win is restarting motion.';
      }
      return 'Pick one goal-linked task, run a 25-minute focus block, and end with a two-line reflection.';
    }
    return api.coach(message);
  }

  Future<void> _withLoading(Future<void> Function() action) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await action();
    } catch (exception) {
      error = exception.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void _loadDemo() {
    demoMode = true;
    user = const UserProfile(
      id: 'demo',
      email: 'demo@focusforge.app',
      displayName: 'Demo Founder',
      timezone: 'Asia/Calcutta',
      persona: 'entrepreneur',
      coachTone: 'direct',
    );
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final goals = [
      Goal(
        id: 'g1',
        title: 'Launch FocusForge MVP',
        category: 'business',
        status: 'ACTIVE',
        progressPercent: 42,
        targetDate: today,
      ),
      Goal(
        id: 'g2',
        title: 'Master cloud architecture',
        category: 'learning',
        status: 'ACTIVE',
        progressPercent: 28,
        targetDate: today,
      ),
    ];
    final tasks = [
      TaskItem(
        id: 't1',
        title: 'Design the onboarding success metric',
        description: 'Define activation and tracking events.',
        status: 'TODO',
        dueDate: today,
        estimatedMinutes: 30,
        source: 'AI',
        priority: 1,
        goalId: 'g1',
      ),
      TaskItem(
        id: 't2',
        title: 'Complete one deep work block',
        status: 'TODO',
        dueDate: today,
        estimatedMinutes: 25,
        source: 'MANUAL',
        priority: 2,
        goalId: 'g1',
      ),
      TaskItem(
        id: 't3',
        title: 'Review Kubernetes autoscaling notes',
        status: 'TODO',
        dueDate: today,
        estimatedMinutes: 35,
        source: 'AI',
        priority: 3,
        goalId: 'g2',
      ),
    ];
    dashboard = TodayDashboard(
      date: today,
      aiTopTask: tasks.first,
      habits: const [
        Habit(
          id: 'h1',
          title: 'Plan tomorrow',
          category: 'planning',
          active: true,
          checkedInToday: false,
          reminderTime: '21:00',
        ),
        Habit(
          id: 'h2',
          title: 'Journal reflection',
          category: 'journal',
          active: true,
          checkedInToday: true,
        ),
        Habit(
          id: 'h3',
          title: 'One focused session',
          category: 'focus',
          active: true,
          checkedInToday: false,
        ),
      ],
      goals: goals,
      tasks: tasks,
      metrics: const {
        'habitsCompletedToday': 1,
        'tasksCompletedToday': 0,
        'focusMinutesToday': 50,
        'weeklyFocusMinutes': 275,
      },
      gamification: const Gamification(
        xp: 1680,
        level: 2,
        currentStreak: 5,
        bestStreak: 12,
        streakFreezes: 1,
      ),
    );
    challenges = const [
      Challenge(
        id: 'c1',
        title: '21-Day Deep Work Sprint',
        description: 'Complete one focused session daily.',
        category: 'FOCUS',
        rewardXp: 1200,
      ),
      Challenge(
        id: 'c2',
        title: 'Build a Learning Streak',
        description: 'Log one learning session daily.',
        category: 'LEARNING',
        rewardXp: 800,
      ),
    ];
  }

  TodayDashboard _copyDashboard(
    TodayDashboard current, {
    TaskItem? aiTopTask,
    List<Habit>? habits,
    List<Goal>? goals,
    List<TaskItem>? tasks,
    Gamification? gamification,
  }) {
    return TodayDashboard(
      date: current.date,
      aiTopTask: aiTopTask ?? current.aiTopTask,
      habits: habits ?? current.habits,
      goals: goals ?? current.goals,
      tasks: tasks ?? current.tasks,
      metrics: current.metrics,
      gamification: gamification ?? current.gamification,
    );
  }

  String _id() => DateTime.now().microsecondsSinceEpoch.toString();
}
