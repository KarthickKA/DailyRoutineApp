import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../mascot/blaze.dart';
import 'gems_chip.dart';

class DashboardHeader extends StatelessWidget {
  final String firstName;
  final String avatarEmoji;
  final BlazeMood mascotMood;
  final int gems;
  final VoidCallback? onTapAvatar;
  final VoidCallback? onTapGems;

  const DashboardHeader({
    super.key,
    required this.firstName,
    this.avatarEmoji = '\u{1F600}',
    this.mascotMood = BlazeMood.idle,
    this.gems = 0,
    this.onTapAvatar,
    this.onTapGems,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(),
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.secondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$firstName! \u{1F44B}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                _today(),
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        BlazeMascot(mood: mascotMood, size: 48),
        const SizedBox(width: 6),
        GemsChip(gems: gems, onTap: onTapGems),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: onTapAvatar,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              child: Text(avatarEmoji, style: const TextStyle(fontSize: 16)),
            ),
          ),
        ),
      ],
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'GOOD MORNING';
    if (h < 17) return 'GOOD AFTERNOON';
    return 'GOOD EVENING';
  }

  String _today() {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }
}
