class LeaderboardEntry {
  final int rank;
  final String name;
  final String avatar;
  final int weeklyXp;

  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.avatar,
    required this.weeklyXp,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      LeaderboardEntry(
        rank: json['rank'] as int? ?? 0,
        name: json['name'] as String? ?? 'Unknown',
        avatar: json['avatar'] as String? ?? '🙂',
        weeklyXp: json['weeklyXp'] as int? ?? 0,
      );
}

class LeaderboardData {
  final String name;
  final String avatar;
  final int weeklyXp;
  final int rank;
  final String tier;
  final int totalXp;
  final int gems;
  final List<LeaderboardEntry> entries;

  const LeaderboardData({
    required this.name,
    required this.avatar,
    required this.weeklyXp,
    required this.rank,
    required this.tier,
    required this.totalXp,
    required this.gems,
    required this.entries,
  });

  factory LeaderboardData.fromJson(Map<String, dynamic> json) {
    final me = json['me'] as Map<String, dynamic>? ?? {};
    final rawEntries = json['entries'] as List? ?? [];
    return LeaderboardData(
      name: me['name'] as String? ?? 'You',
      avatar: me['avatar'] as String? ?? '🙂',
      weeklyXp: me['weeklyXp'] as int? ?? 0,
      rank: me['rank'] as int? ?? 0,
      tier: me['tier'] as String? ?? 'BRONZE',
      totalXp: me['totalXp'] as int? ?? 0,
      gems: me['gems'] as int? ?? 0,
      entries: rawEntries
          .map((e) => LeaderboardEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
