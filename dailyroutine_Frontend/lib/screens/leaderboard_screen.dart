import 'package:flutter/material.dart';

import '../models/leaderboard_model.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_pill.dart';
import '../widgets/section_header.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => LeaderboardScreenState();
}

class LeaderboardScreenState extends State<LeaderboardScreen> {
  LeaderboardData? data;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final result = await ApiService.getLeaderboard();
    if (!mounted) return;
    setState(() {
      data = result;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : data == null
              ? const Center(child: Text("Failed to load leaderboard"))
              : RefreshIndicator(
                  onRefresh: load,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Leaderboard",
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.6,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Compete weekly. Climb the leagues.",
                              style: TextStyle(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.color,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 18),
                            _tierBanner(data!),
                            const SizedBox(height: 18),
                            _rankCard(data!),
                            const SizedBox(height: 18),
                            const SectionHeader(
                              title: "This week's standings",
                              icon: Icons.emoji_events_outlined,
                              iconColor: AppColors.streakOrange,
                            ),
                            const SizedBox(height: 10),
                            _entryList(data!),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
    );
  }

  // ─── TIER BANNER ──────────────────────────────────────────

  Widget _tierBanner(LeaderboardData d) {
    final meta = _tierMeta(d.tier);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: meta.gradient),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
        boxShadow: [
          BoxShadow(
            color: meta.gradient.first.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.25),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(meta.emoji, style: const TextStyle(fontSize: 32)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meta.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Rank #${d.rank} • ${d.weeklyXp} XP this week",
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              "LEAGUE",
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── RANK CARD ────────────────────────────────────────────

  Widget _rankCard(LeaderboardData d) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(d.avatar, style: const TextStyle(fontSize: 32)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  d.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "${d.totalXp} lifetime XP • 💎 ${d.gems}",
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodySmall?.color,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "#${d.rank}",
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                "${d.weeklyXp} XP",
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── ENTRIES ──────────────────────────────────────────────

  Widget _entryList(LeaderboardData d) {
    final mine = d.rank;
    if (d.entries.isEmpty) {
      return const EmptyState(
        emoji: "🏁",
        title: "No activity yet",
        message: "Earn XP this week to land on the leaderboard.",
      );
    }
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final e in d.entries) _entryTile(e, isMe: e.rank == mine),
        ],
      ),
    );
  }

  Widget _entryTile(LeaderboardEntry e, {required bool isMe}) {
    final podium = <Color>[
      const Color(0xFFD4AF37),
      const Color(0xFFB0B7C3),
      const Color(0xFFC77B4A)
    ];
    return Container(
      decoration: BoxDecoration(
        color: isMe
            ? AppColors.primary.withValues(alpha: 0.08)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusM),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: e.rank <= 3
                ? Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          podium[e.rank - 1],
                          podium[e.rank - 1].withValues(alpha: 0.6),
                        ],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: podium[e.rank - 1].withValues(alpha: 0.5),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      "${e.rank}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  )
                : Text(
                    "${e.rank}",
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodySmall?.color,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Text(e.avatar, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isMe ? "${e.name} (you)" : e.name,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: isMe ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
          GradientPill.tonal(
            label: "${e.weeklyXp} XP",
            icon: Icons.bolt,
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }

  // ─── TIER METADATA ────────────────────────────────────────

  ({String label, String emoji, List<Color> gradient}) _tierMeta(String tier) {
    switch (tier) {
      case 'SILVER':
        return (
          label: 'Silver League',
          emoji: '🥈',
          gradient: const [Color(0xFF9BA4B5), Color(0xFF6B7280)]
        );
      case 'GOLD':
        return (
          label: 'Gold League',
          emoji: '🥇',
          gradient: const [Color(0xFFFCD34D), Color(0xFFF59E0B)]
        );
      case 'SAPPHIRE':
        return (
          label: 'Sapphire League',
          emoji: '💙',
          gradient: const [Color(0xFF60A5FA), Color(0xFF3B82F6)]
        );
      case 'RUBY':
        return (
          label: 'Ruby League',
          emoji: '🔴',
          gradient: const [Color(0xFFF87171), Color(0xFFEF4444)]
        );
      case 'EMERALD':
        return (
          label: 'Emerald League',
          emoji: '💚',
          gradient: const [Color(0xFF34D399), Color(0xFF10B981)]
        );
      case 'DIAMOND':
        return (
          label: 'Diamond League',
          emoji: '💎',
          gradient: const [Color(0xFFA5F3FC), Color(0xFF2DD4BF)]
        );
      default:
        return (
          label: 'Bronze League',
          emoji: '🥉',
          gradient: const [Color(0xFFD6A57E), Color(0xFFB3773E)]
        );
    }
  }
}