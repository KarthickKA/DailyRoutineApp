class Habit {
  final int id;
  final String name;
  final String icon;
  final bool completedToday;
  final int totalCheckIns;
  final List<bool> week; // 7 days, oldest first, ends today

  Habit({
    required this.id,
    required this.name,
    this.icon = '⭐',
    this.completedToday = false,
    this.totalCheckIns = 0,
    this.week = const [false, false, false, false, false, false, false],
  });

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'],
      name: json['name'] ?? '',
      icon: json['icon'] ?? '⭐',
      completedToday: json['completedToday'] ?? false,
      totalCheckIns: json['totalCheckIns'] ?? 0,
      week: (json['week'] as List? ?? [])
          .map((e) => e == true)
          .toList(),
    );
  }
}
