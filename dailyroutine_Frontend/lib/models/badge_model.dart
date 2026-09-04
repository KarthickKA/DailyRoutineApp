class AchievementBadge {
  final String icon;
  final String name;
  final String description;
  final bool unlocked;

  AchievementBadge({
    required this.icon,
    required this.name,
    required this.description,
    required this.unlocked,
  });

  factory AchievementBadge.fromJson(Map<String, dynamic> json) {
    return AchievementBadge(
      icon: json['icon'] ?? '🏅',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      unlocked: json['unlocked'] ?? false,
    );
  }
}
