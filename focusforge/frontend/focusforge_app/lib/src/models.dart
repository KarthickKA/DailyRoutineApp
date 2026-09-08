class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.displayName,
    required this.timezone,
    required this.persona,
    required this.coachTone,
  });

  final String id;
  final String email;
  final String displayName;
  final String timezone;
  final String persona;
  final String coachTone;

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['id']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    displayName: json['displayName']?.toString() ?? 'FocusForger',
    timezone: json['timezone']?.toString() ?? 'UTC',
    persona: json['persona']?.toString() ?? 'professional',
    coachTone: json['coachTone']?.toString() ?? 'gentle',
  );
}

class AuthSession {
  const AuthSession({required this.accessToken, required this.user});

  final String accessToken;
  final UserProfile user;

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
    accessToken: json['accessToken']?.toString() ?? '',
    user: UserProfile.fromJson(asMap(json['user'])),
  );
}

class Goal {
  const Goal({
    required this.id,
    required this.title,
    required this.category,
    required this.status,
    required this.progressPercent,
    this.description,
    this.targetDate,
  });

  final String id;
  final String title;
  final String? description;
  final String? category;
  final String status;
  final double progressPercent;
  final String? targetDate;

  factory Goal.fromJson(Map<String, dynamic> json) => Goal(
    id: json['id']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    description: json['description']?.toString(),
    category: json['category']?.toString(),
    status: json['status']?.toString() ?? 'ACTIVE',
    progressPercent: (json['progressPercent'] as num?)?.toDouble() ?? 0,
    targetDate: json['targetDate']?.toString(),
  );
}

class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.category,
    required this.active,
    required this.checkedInToday,
    this.goalId,
    this.reminderTime,
  });

  final String id;
  final String title;
  final String? category;
  final bool active;
  final bool checkedInToday;
  final String? goalId;
  final String? reminderTime;

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
    id: json['id']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    category: json['category']?.toString(),
    active: json['active'] != false,
    checkedInToday: json['checkedInToday'] == true,
    goalId: json['goalId']?.toString(),
    reminderTime: json['reminderTime']?.toString(),
  );

  Habit copyWith({bool? checkedInToday}) => Habit(
    id: id,
    title: title,
    category: category,
    active: active,
    checkedInToday: checkedInToday ?? this.checkedInToday,
    goalId: goalId,
    reminderTime: reminderTime,
  );
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.status,
    required this.source,
    required this.priority,
    this.description,
    this.dueDate,
    this.estimatedMinutes,
    this.goalId,
  });

  final String id;
  final String title;
  final String? description;
  final String status;
  final String? dueDate;
  final int? estimatedMinutes;
  final String source;
  final int priority;
  final String? goalId;

  bool get isDone => status == 'DONE';

  factory TaskItem.fromJson(Map<String, dynamic> json) => TaskItem(
    id: json['id']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    description: json['description']?.toString(),
    status: json['status']?.toString() ?? 'TODO',
    dueDate: json['dueDate']?.toString(),
    estimatedMinutes: json['estimatedMinutes'] as int?,
    source: json['source']?.toString() ?? 'MANUAL',
    priority: json['priority'] as int? ?? 3,
    goalId: json['goalId']?.toString(),
  );

  TaskItem copyWith({String? status}) => TaskItem(
    id: id,
    title: title,
    description: description,
    status: status ?? this.status,
    dueDate: dueDate,
    estimatedMinutes: estimatedMinutes,
    source: source,
    priority: priority,
    goalId: goalId,
  );
}

class Gamification {
  const Gamification({
    required this.xp,
    required this.level,
    required this.currentStreak,
    required this.bestStreak,
    required this.streakFreezes,
  });

  final int xp;
  final int level;
  final int currentStreak;
  final int bestStreak;
  final int streakFreezes;

  factory Gamification.fromJson(Map<String, dynamic> json) => Gamification(
    xp: json['xp'] as int? ?? 0,
    level: json['level'] as int? ?? 1,
    currentStreak: json['currentStreak'] as int? ?? 0,
    bestStreak: json['bestStreak'] as int? ?? 0,
    streakFreezes: json['streakFreezes'] as int? ?? 0,
  );
}

class TodayDashboard {
  const TodayDashboard({
    required this.date,
    required this.habits,
    required this.goals,
    required this.tasks,
    required this.metrics,
    required this.gamification,
    this.aiTopTask,
  });

  final String date;
  final TaskItem? aiTopTask;
  final List<Habit> habits;
  final List<Goal> goals;
  final List<TaskItem> tasks;
  final Map<String, dynamic> metrics;
  final Gamification gamification;

  factory TodayDashboard.fromJson(Map<String, dynamic> json) => TodayDashboard(
    date: json['date']?.toString() ?? '',
    aiTopTask: json['aiTopTask'] == null
        ? null
        : TaskItem.fromJson(asMap(json['aiTopTask'])),
    habits: asList(
      json['habits'],
    ).map((item) => Habit.fromJson(asMap(item))).toList(),
    goals: asList(
      json['goals'],
    ).map((item) => Goal.fromJson(asMap(item))).toList(),
    tasks: asList(
      json['tasks'],
    ).map((item) => TaskItem.fromJson(asMap(item))).toList(),
    metrics: asMap(json['metrics']),
    gamification: Gamification.fromJson(asMap(json['gamification'])),
  );
}

class Challenge {
  const Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.rewardXp,
  });

  final String id;
  final String title;
  final String description;
  final String? category;
  final int rewardXp;

  factory Challenge.fromJson(Map<String, dynamic> json) => Challenge(
    id: json['id']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    description: json['description']?.toString() ?? '',
    category: json['category']?.toString(),
    rewardXp: json['rewardXp'] as int? ?? 0,
  );
}

Map<String, dynamic> asMap(Object? value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map((key, val) => MapEntry(key.toString(), val));
  }
  return <String, dynamic>{};
}

List<dynamic> asList(Object? value) => value is List ? value : <dynamic>[];
