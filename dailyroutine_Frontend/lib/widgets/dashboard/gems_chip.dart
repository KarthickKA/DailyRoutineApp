import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../animated_counter.dart';

class GemsChip extends StatelessWidget {
  final int gems;
  final VoidCallback? onTap;

  const GemsChip({super.key, required this.gems, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.secondary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.secondary.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('\u{1F48E}', style: TextStyle(fontSize: 13)),
            const SizedBox(width: 4),
            AnimatedCounter(
              value: gems,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 12,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
