// ignore_for_file: use_null_aware_elements

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class ProgressRing extends StatelessWidget {
  final double progress;
  final double size;
  final Color color;
  final Widget? child;
  final double strokeWidth;

  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 80,
    this.color = AppColors.primary,
    this.child,
    this.strokeWidth = 6,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: 1,
            strokeWidth: strokeWidth,
            color: AppColors.surfaceLight,
          ),
          CircularProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            strokeWidth: strokeWidth,
            color: color,
            strokeCap: StrokeCap.round,
          ),
          if (child != null) child!,
        ],
      ),
    );
  }
}