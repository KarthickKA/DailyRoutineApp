import 'dart:async';

import 'package:flutter/material.dart';

import 'src/app_state.dart';
import 'src/focusforge_api.dart';
import 'src/models.dart';

void main() {
  final state = FocusForgeState(FocusForgeApi())..bootstrap();
  runApp(FocusForgeApp(state: state));
}

class FocusForgeApp extends StatelessWidget {
  const FocusForgeApp({super.key, required this.state});

  final FocusForgeState state;

  @override
  Widget build(BuildContext context) {
    return FocusForgeScope(
      notifier: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'FocusForge',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2563EB),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF7F8FA),
          cardTheme: const CardThemeData(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
          ),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
          ),
        ),
        home: const AppGate(),
      ),
    );
  }
}

class FocusForgeScope extends InheritedNotifier<FocusForgeState> {
  const FocusForgeScope({
    super.key,
    required super.notifier,
    required super.child,
  });

  static FocusForgeState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<FocusForgeScope>();
    assert(scope != null, 'FocusForgeScope not found');
    return scope!.notifier!;
  }
}

class AppGate extends StatelessWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context) {
    final state = FocusForgeScope.of(context);
    if (state.loading && !state.authenticated) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!state.authenticated) {
      return const AuthScreen();
    }
    return const FocusForgeShell();
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final email = TextEditingController(text: 'demo@focusforge.app');
  final password = TextEditingController(text: 'FocusForge123!');
  final name = TextEditingController(text: 'FocusForge User');
  bool register = false;

  @override
  Widget build(BuildContext context) {
    final state = FocusForgeScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    size: 52,
                    color: Color(0xFF2563EB),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'FocusForge',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'AI-powered focus, habits, goals, journaling, learning, and progress analytics.',
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: Colors.black54),
                  ),
                  const SizedBox(height: 24),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Login'),
                        icon: Icon(Icons.login),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('Register'),
                        icon: Icon(Icons.person_add_alt),
                      ),
                    ],
                    selected: {register},
                    onSelectionChanged: (value) =>
                        setState(() => register = value.first),
                  ),
                  const SizedBox(height: 16),
                  if (register) ...[
                    TextField(
                      controller: name,
                      decoration: const InputDecoration(
                        labelText: 'Display name',
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: email,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: state.loading
                        ? null
                        : () {
                            if (register) {
                              state.register(
                                email.text,
                                password.text,
                                name.text,
                              );
                            } else {
                              state.login(email.text, password.text);
                            }
                          },
                    icon: const Icon(Icons.arrow_forward),
                    label: Text(
                      register ? 'Create account' : 'Enter workspace',
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: state.loading ? null : state.useDemo,
                    icon: const Icon(Icons.bolt),
                    label: const Text('Use demo mode'),
                  ),
                  if (state.error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      state.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FocusForgeShell extends StatefulWidget {
  const FocusForgeShell({super.key});

  @override
  State<FocusForgeShell> createState() => _FocusForgeShellState();
}

class _FocusForgeShellState extends State<FocusForgeShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = const [
      TodayScreen(),
      FocusScreen(),
      ProgressScreen(),
      CoachScreen(),
      ProfileScreen(),
    ];
    return Scaffold(
      body: SafeArea(child: pages[index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: 'Focus',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'Coach',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = FocusForgeScope.of(context);
    final dashboard = state.dashboard;
    if (dashboard == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: state.bootstrap,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Header(
            title: 'Today',
            subtitle:
                'Level ${dashboard.gamification.level} - ${dashboard.gamification.xp} XP',
          ),
          if (state.demoMode) const _ModeBanner(),
          _AiTaskCard(
            task: dashboard.aiTopTask,
            onGenerate: state.generateDailyTasks,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  icon: Icons.timer,
                  label: 'Focus',
                  value: '${dashboard.metrics['focusMinutesToday'] ?? 0}m',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetricTile(
                  icon: Icons.check_circle,
                  label: 'Tasks',
                  value: '${dashboard.metrics['tasksCompletedToday'] ?? 0}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetricTile(
                  icon: Icons.local_fire_department,
                  label: 'Habits',
                  value: '${dashboard.metrics['habitsCompletedToday'] ?? 0}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SectionTitle(
            title: 'Tasks',
            actionIcon: Icons.add_task,
            onAction: () => _promptText(context, 'New task', state.createTask),
          ),
          ...dashboard.tasks.map(
            (task) =>
                _TaskCard(task: task, onDone: () => state.completeTask(task)),
          ),
          const SizedBox(height: 16),
          _SectionTitle(
            title: 'Habits',
            actionIcon: Icons.add,
            onAction: () =>
                _promptText(context, 'New daily habit', state.createHabit),
          ),
          ...dashboard.habits.map(
            (habit) => _HabitTile(
              habit: habit,
              onTap: () => state.checkinHabit(habit),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiTaskCard extends StatelessWidget {
  const _AiTaskCard({required this.task, required this.onGenerate});

  final TaskItem? task;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome, color: Color(0xFF2563EB)),
                const SizedBox(width: 8),
                Text(
                  'AI top task',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Generate',
                  onPressed: onGenerate,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              task?.title ?? 'Generate a focus-ready task for today.',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (task?.description != null) ...[
              const SizedBox(height: 6),
              Text(
                task!.description!,
                style: const TextStyle(color: Colors.black54),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  Timer? timer;
  int selectedMinutes = 25;
  int remainingSeconds = 25 * 60;
  bool running = false;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _Header(
          title: 'Focus',
          subtitle: 'Protect one clean block of attention.',
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  '$minutes:$seconds',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(
                      value: 25,
                      label: Text('25'),
                      icon: Icon(Icons.timer),
                    ),
                    ButtonSegment(
                      value: 50,
                      label: Text('50'),
                      icon: Icon(Icons.hourglass_top),
                    ),
                    ButtonSegment(
                      value: 90,
                      label: Text('90'),
                      icon: Icon(Icons.bolt),
                    ),
                  ],
                  selected: {selectedMinutes},
                  onSelectionChanged: running
                      ? null
                      : (value) {
                          setState(() {
                            selectedMinutes = value.first;
                            remainingSeconds = selectedMinutes * 60;
                          });
                        },
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: running ? _pause : _start,
                        icon: Icon(running ? Icons.pause : Icons.play_arrow),
                        label: Text(running ? 'Pause' : 'Start'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip: 'Reset',
                      onPressed: _reset,
                      icon: const Icon(Icons.restart_alt),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const _FocusChecklist(),
      ],
    );
  }

  void _start() {
    setState(() => running = true);
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (remainingSeconds <= 1) {
        _pause();
        setState(() => remainingSeconds = 0);
        return;
      }
      setState(() => remainingSeconds--);
    });
  }

  void _pause() {
    timer?.cancel();
    setState(() => running = false);
  }

  void _reset() {
    timer?.cancel();
    setState(() {
      running = false;
      remainingSeconds = selectedMinutes * 60;
    });
  }
}

class _FocusChecklist extends StatelessWidget {
  const _FocusChecklist();

  @override
  Widget build(BuildContext context) {
    const items = ['One task selected', 'Notifications muted', 'Break planned'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Session setup',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ...items.map(
              (item) => CheckboxListTile(
                value: true,
                onChanged: (_) {},
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(item),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = FocusForgeScope.of(context);
    final dashboard = state.dashboard!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Header(
          title: 'Progress',
          subtitle:
              '${dashboard.metrics['weeklyFocusMinutes'] ?? 0} focus minutes this week',
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rewards',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: (dashboard.gamification.xp % 1000) / 1000,
                ),
                const SizedBox(height: 8),
                Text(
                  'Level ${dashboard.gamification.level} - ${dashboard.gamification.xp % 1000}/1000 XP',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const _SectionTitle(title: 'Goals'),
        ...dashboard.goals.map(
          (goal) => Card(
            child: ListTile(
              leading: const Icon(Icons.flag),
              title: Text(goal.title),
              subtitle: LinearProgressIndicator(
                value: goal.progressPercent / 100,
              ),
              trailing: Text('${goal.progressPercent.round()}%'),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const _SectionTitle(title: 'Challenges'),
        ...state.challenges.map(
          (challenge) => Card(
            child: ListTile(
              leading: const Icon(Icons.groups),
              title: Text(challenge.title),
              subtitle: Text(challenge.description),
              trailing: Text('+${challenge.rewardXp} XP'),
            ),
          ),
        ),
      ],
    );
  }
}

class CoachScreen extends StatefulWidget {
  const CoachScreen({super.key});

  @override
  State<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends State<CoachScreen> {
  final input = TextEditingController();
  final messages = <String>[
    'Coach: Your next best move is a goal-linked focus session before checking new inputs.',
  ];

  @override
  Widget build(BuildContext context) {
    final state = FocusForgeScope.of(context);
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: _Header(
            title: 'Coach',
            subtitle: 'Context-aware planning and recovery.',
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: messages.length,
            itemBuilder: (context, index) => Align(
              alignment: messages[index].startsWith('You:')
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: Card(
                color: messages[index].startsWith('You:')
                    ? const Color(0xFFEFF6FF)
                    : Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(messages[index]),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: input,
                  decoration: const InputDecoration(labelText: 'Message'),
                  onSubmitted: (_) => _send(state),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Send',
                onPressed: () => _send(state),
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _send(FocusForgeState state) async {
    final text = input.text.trim();
    if (text.isEmpty) return;
    setState(() {
      messages.add('You: $text');
      input.clear();
    });
    final reply = await state.coach(text);
    setState(() => messages.add('Coach: $reply'));
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = FocusForgeScope.of(context);
    final user = state.user!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Header(
          title: user.displayName,
          subtitle: '${user.persona} - ${user.coachTone} coach',
        ),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.email),
                title: Text(user.email),
                subtitle: Text(user.timezone),
              ),
              ListTile(
                leading: const Icon(Icons.workspace_premium),
                title: const Text('Free plan'),
                subtitle: const Text('Upgrade-ready billing integration'),
              ),
              SwitchListTile(
                value: true,
                onChanged: (_) {},
                secondary: const Icon(Icons.notifications_active),
                title: const Text('Daily plan notifications'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: state.logout,
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
        ),
      ],
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onDone});

  final TaskItem task;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          task.source == 'AI' ? Icons.auto_awesome : Icons.task_alt,
          color: task.isDone ? Colors.green : null,
        ),
        title: Text(
          task.title,
          style: task.isDone
              ? const TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: Colors.black45,
                )
              : null,
        ),
        subtitle: Text('${task.estimatedMinutes ?? 25} min - ${task.source}'),
        trailing: IconButton(
          tooltip: 'Complete',
          onPressed: task.isDone ? null : onDone,
          icon: const Icon(Icons.check_circle_outline),
        ),
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({required this.habit, required this.onTap});

  final Habit habit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          habit.checkedInToday
              ? Icons.check_circle
              : Icons.radio_button_unchecked,
          color: habit.checkedInToday ? Colors.green : null,
        ),
        title: Text(habit.title),
        subtitle: Text(habit.category ?? 'daily'),
        trailing: IconButton(
          tooltip: 'Check in',
          onPressed: habit.checkedInToday ? null : onTap,
          icon: const Icon(Icons.done),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(label, style: const TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.actionIcon, this.onAction});

  final String title;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const Spacer(),
        if (actionIcon != null)
          IconButton(
            tooltip: title,
            onPressed: onAction,
            icon: Icon(actionIcon),
          ),
      ],
    );
  }
}

class _ModeBanner extends StatelessWidget {
  const _ModeBanner();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFFFFBEB),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: const [
            Icon(Icons.offline_bolt, color: Color(0xFFD97706)),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Demo mode is active. Connect the Spring Boot API for live persistence.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _promptText(
  BuildContext context,
  String title,
  Future<void> Function(String value) submit,
) async {
  final controller = TextEditingController();
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(controller: controller, autofocus: true),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            final navigator = Navigator.of(context);
            await submit(controller.text);
            navigator.pop();
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}
