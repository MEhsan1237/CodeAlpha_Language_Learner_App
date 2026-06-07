import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../providers/onboarding_proivider.dart';

import '../../../widgets/custom_button.dart';

class NamePage extends StatelessWidget {
  final OnboardingProvider vm;

  const NamePage({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),

            const Text(
              '👋',
              style: TextStyle(fontSize: 60),
            ),

            const SizedBox(height: 24),

            const Text(
              'What\'s your name?',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'We\'ll personalize your learning experience.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 32),

            TextField(
              controller: vm.nameController,
              onChanged: vm.updateName,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: 'Enter your name...',
                hintStyle: const TextStyle(
                  color: AppColors.textMuted,
                ),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.all(20),
              ),
            ),

            const Spacer(),

            GradientButton(
              text: 'Continue',
              width: double.infinity,
              onTap: vm.name.trim().isEmpty
                  ? null
                  : vm.nextPage,
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}