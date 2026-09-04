import 'package:flutter/material.dart';

import '../helpers/snackbar_helper.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/celebration.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_pill.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => StoreScreenState();
}

class StoreScreenState extends State<StoreScreen> {
  int gems = 0;
  int streakFreezes = 0;
  bool isLoading = true;
  bool buying = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final profile = await ApiService.getProfile();
    if (!mounted) return;
    setState(() {
      gems = profile?['gems'] ?? 0;
      streakFreezes = profile?['streakFreezes'] ?? 0;
      isLoading = false;
    });
  }

  Future<void> buyFreeze() async {
    setState(() => buying = true);
    final result = await ApiService.buyStreakFreeze();
    if (!mounted) return;
    setState(() {
      buying = false;
      gems = result?['gems'] ?? gems;
      streakFreezes = result?['streakFreezes'] ?? streakFreezes;
    });
    final ok = result?['success'] == true;
    showAppSnackBar(
      context,
      ok
          ? "Streak freeze bought! 🔒 Keep your streak safe."
          : "Not enough gems yet — earn more by completing tasks!",
      backgroundColor: ok ? AppColors.success : Colors.redAccent,
    );
    if (ok) {
      showCelebration(context,
          title: "Streak freeze acquired!",
          subtitle: "You're safe from losing your streak today.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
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
                          "Rewards Store",
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Spend your gems on power-ups",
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
                        _gemsHeader(),
                        const SizedBox(height: 18),
                        _freezeItem(),
                        const SizedBox(height: 14),
                        _comingSoon(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _gemsHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.25),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text('💎', style: TextStyle(fontSize: 36)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$gems",
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.6,
                  ),
                ),
                const Text(
                  "Gems in your wallet",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          GradientPill(
            label: "$streakFreezes freezes",
            emoji: "🔒",
            background: Colors.white.withValues(alpha: 0.22),
            foreground: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _freezeItem() {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      border: Border.all(color: AppColors.streakOrange.withValues(alpha: 0.3)),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: AppColors.sunsetGradient,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.streakOrange.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Text('🔒', style: TextStyle(fontSize: 28)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Streak Freeze",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Miss a day and your streak stays alive. Auto-applied.",
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodySmall?.color,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: buying ? null : buyFreeze,
            icon: const Text('💎', style: TextStyle(fontSize: 16)),
            label: Text(
              buying ? "..." : "20",
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.streakOrange,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 48),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _comingSoon() {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      border: Border.all(
        color: Theme.of(context).dividerTheme.color ?? Colors.black12,
      ),
      child: Column(
        children: [
          const Text('🔮', style: TextStyle(fontSize: 32)),
          const SizedBox(height: 8),
          const Text(
            "More power-ups coming soon",
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 15,
              letterSpacing: -0.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "XP boosts • Double XP weekends • New avatars",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
          ),
        ],
      ),
    );
  }
}