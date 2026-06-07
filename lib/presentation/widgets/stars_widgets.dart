// lib/presentation/widgets/common_widgets.dart
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';


class XpBadge extends StatelessWidget {
  final int xp;
  final double size;

  const XpBadge({super.key, required this.xp, this.size = 14});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accentGold.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accentGold.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bolt, color: AppColors.accentGold, size: size + 2),
          const SizedBox(width: 3),
          Text(
            '+$xp XP',
            style: TextStyle(
              color: AppColors.accentGold,
              fontSize: size,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class DifficultyStars extends StatelessWidget {
  final int difficulty;
  final int max;

  const DifficultyStars({super.key, required this.difficulty, this.max = 5});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        max,
            (i) => Icon(
          i < difficulty ? Icons.star_rounded : Icons.star_outline_rounded,
          color: i < difficulty ? AppColors.accentGold : AppColors.textMuted,
          size: 14,
        ),
      ),
    );
  }
}