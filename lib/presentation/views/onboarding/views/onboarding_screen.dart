// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../providers/home_provider.dart';

import '../../../providers/onboarding_proivider.dart';
import '../../main_shell.dart';
import '../widgets/intro_page.dart';
import '../widgets/language_page.dart';
import '../widgets/name_page.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<OnboardingProvider>(
      builder: (context, vm, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: PageView(
            controller: vm.pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              ...vm.pages.asMap().entries.map(
                    (e) => IntroPage(
                  index: e.key,
                  currentPage: vm.page,
                  page: e.value,
                  onNext: vm.nextPage,
                  onSkip: vm.skipToLanguagePage,
                  isLast: e.key == vm.pages.length - 1,
                ),
              ),

              NamePage(vm: vm),

              LanguagePage(
                vm: vm,
                onFinish: () async {
                  await vm.finish();

                  await context.read<HomeProvider>().initialize();

                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const MainShell()),
                        (_) => false,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}