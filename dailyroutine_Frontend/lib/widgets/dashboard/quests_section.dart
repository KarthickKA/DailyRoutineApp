import 'package:flutter/material.dart';

import '../../models/quest_model.dart';
import '../gradient_pill.dart';
import '../section_header.dart';
import 'quest_tile.dart';

class QuestsSection extends StatelessWidget {
  final List<DailyQuest> quests;
  final ValueChanged<DailyQuest>? onClaim;

  const QuestsSection({super.key, required this.quests, this.onClaim});

  @override
  Widget build(BuildContext context) {
    if (quests.isEmpty) return const SizedBox.shrink();
    final toClaim = quests.where((q) => q.complete && !q.claimed).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Daily Quests',
          subtitle: 'Fresh each morning. Tap claim when you finish one.',
          icon: Icons.flag_outlined,
          trailing: toClaim > 0
              ? GradientPill.tonal(
                  label: '$toClaim to claim',
                  emoji: '\u{1F381}',
                  color: const Color(0xFF22C55E),
                )
              : null,
        ),
        const SizedBox(height: 12),
        for (final q in quests)
          QuestTile(quest: q, onClaim: onClaim),
      ],
    );
  }
}
