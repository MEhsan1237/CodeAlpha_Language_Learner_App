// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

import '../../../providers/onboarding_proivider.dart';
import '../../../widgets/custom_button.dart';

class IntroPage extends StatelessWidget {
  final int index;
  final int currentPage;
  final OnboardPageModel page;
  final Future<void> Function() onNext;
  final Future<void> Function() onSkip;
  final bool isLast;

  const IntroPage({super.key,
    required this.index,
    required this.currentPage,
    required this.page,
    required this.onNext,
    required this.onSkip,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const Spacer(),

            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: page.gradient),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: page.gradient.first.withOpacity(0.4),
                    blurRadius: 40,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  page.emoji,
                  style: const TextStyle(fontSize: 64),
                ),
              ),
            ),

            const SizedBox(height: 48),

            Text(
              page.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),

            const SizedBox(height: 16),

            Text(
              page.subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
                height: 1.6,
              ),
            ),

            const Spacer(),

            _DotsIndicator(current: currentPage),

            const SizedBox(height: 24),

            GradientButton(
              text: isLast ? 'Get Started' : 'Next',
              colors: page.gradient,
              width: double.infinity,
              onTap: onNext,
            ),

            if (!isLast)
              TextButton(
                onPressed: onSkip,
                child: const Text(
                  'Skip',
                  style: TextStyle(
                    color: AppColors.textMuted,
                  ),
                ),
              ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  final int current;

  const _DotsIndicator({
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        3,
            (i) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: i == current ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: i == current
                ? AppColors.primary
                : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}