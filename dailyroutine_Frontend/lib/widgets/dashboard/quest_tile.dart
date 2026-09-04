import 'package:flutter/material.dart';

import '../../models/quest_model.dart';
import '../../theme/app_theme.dart';
import '../glass_card.dart';

class QuestTile extends StatelessWidget {
  final DailyQuest quest;
  final ValueChanged<DailyQuest>? onClaim;

  const QuestTile({super.key, required this.quest, this.onClaim});

  @override
  Widget build(BuildContext context) {
    final icon = switch (quest.type) {
      'HABITS' => '\u{1F331}',
      'XP' => '\u26A1',
      'CHALLENGE' => '\u{1F3C6}',
      _ => '\u{1F3AF}',
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        padding: const EdgeInsets.all(12),
        border: quest.complete
            ? Border.all(color: AppColors.success.withValues(alpha: 0.35))
            : null,
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: quest.complete
                    ? AppColors.successGradient
                    : AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(icon, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quest.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: quest.fraction),
                      duration: AppSpacing.medium,
                      curve: Curves.easeOutCubic,
                      builder: (_, v, _) => LinearProgressIndicator(
                        value: v,
                        minHeight: 5,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation(
                          quest.complete
                              ? AppColors.success
                              : AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${quest.progress}/${quest.target} \u2022 +${quest.rewardXp} XP +${quest.rewardGems} \u{1F48E}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (quest.complete && !quest.claimed)
              FilledButton(
                onPressed: () => onClaim?.call(quest),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Claim'),
              )
            else if (quest.claimed)
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle,
                    color: AppColors.success, size: 22),
              )
            else
              Text(
                '${quest.progress}/${quest.target}',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
