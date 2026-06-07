// lib/main.dart
import 'package:code_alpha_language_learner_app/presentation/providers/onboarding_proivider.dart';
import 'package:code_alpha_language_learner_app/presentation/views/onboarding/views/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/progress_repository.dart';
import 'presentation/providers/flashcard_provider.dart';
import 'presentation/providers/home_provider.dart';
import 'presentation/providers/lesson_provider.dart';

import 'presentation/providers/profile_provider.dart';
import 'presentation/providers/quiz_provider.dart';

import 'presentation/views/main_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.surface,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final progressRepo = ProgressRepository();
  await progressRepo.init();
  final onboardingDone = await progressRepo.isOnboardingDone();

  runApp(LinguaFlowApp(
    progressRepo: progressRepo,
    onboardingDone: onboardingDone,
  ));
}

class LinguaFlowApp extends StatelessWidget {
  final ProgressRepository progressRepo;
  final bool onboardingDone;

  const LinguaFlowApp({
    super.key,
    required this.progressRepo,
    required this.onboardingDone,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        /// Repository
        Provider<ProgressRepository>.value(
          value: progressRepo,
        ),

        /// Providers / ViewModels
        ChangeNotifierProvider(
          create: (context) => HomeProvider(
            context.read<ProgressRepository>(),
          ),
        ),

        ChangeNotifierProvider(
          create: (context) => LessonProvider(
            context.read<ProgressRepository>(),
          ),
        ),

        ChangeNotifierProvider(
          create: (context) => OnboardingProvider(
            context.read<ProgressRepository>(),
          ),
        ),

        ChangeNotifierProvider(
          create: (context) => FlashcardProvider(
            context.read<ProgressRepository>(),
          ),
        ),

        ChangeNotifierProvider(
          create: (context) => QuizProvider(
            context.read<ProgressRepository>(),
          ),
        ),

        ChangeNotifierProvider(
          create: (context) => ProfileProvider(
            context.read<ProgressRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'LinguaFlow',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: onboardingDone
            ? const MainShell()
            : const OnboardingScreen(),
      ),
    );
  }
}