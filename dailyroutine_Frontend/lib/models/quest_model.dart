class DailyQuest {
  final int id;
  final String type;
  final String title;
  final String description;
  final int target;
  final int progress;
  final int rewardXp;
  final int rewardGems;
  final bool claimed;

  const DailyQuest({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.target,
    required this.progress,
    required this.rewardXp,
    required this.rewardGems,
    required this.claimed,
  });

  bool get complete => progress >= target;

  double get fraction => target == 0 ? 0 : (progress / target).clamp(0.0, 1.0);

  factory DailyQuest.fromJson(Map<String, dynamic> json) => DailyQuest(
        id: json['id'] as int? ?? 0,
        type: json['type'] as String? ?? '',
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        target: json['target'] as int? ?? 0,
        progress: json['progress'] as int? ?? 0,
        rewardXp: json['rewardXp'] as int? ?? 0,
        rewardGems: json['rewardGems'] as int? ?? 0,
        claimed: json['claimed'] as bool? ?? false,
      );
}
