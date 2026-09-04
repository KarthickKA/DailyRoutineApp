import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../glass_card.dart';

class QuickLinks extends StatelessWidget {
  final VoidCallback? onLeaderboard;
  final VoidCallback? onStore;

  const QuickLinks({super.key, this.onLeaderboard, this.onStore});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _LinkCard(
            icon: Icons.emoji_events_outlined,
            title: 'Leaderboard',
            subtitle: 'Climb the league',
            color: AppColors.streakOrange,
            onTap: onLeaderboard,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _LinkCard(
            icon: Icons.storefront_outlined,
            title: 'Store',
            subtitle: 'Spend your gems',
            color: AppColors.secondary,
            onTap: onStore,
          ),
        ),
      ],
    );
  }
}

class _LinkCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;

  const _LinkCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      border: Border.all(color: color.withValues(alpha: 0.25)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 10,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios,
              size: 11, color: Theme.of(context).textTheme.bodySmall?.color),
        ],
      ),
    );
  }
}
