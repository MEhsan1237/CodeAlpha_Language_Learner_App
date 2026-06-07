// lib/presentation/views/lesson/lesson_screen.dart
// ignore_for_file: deprecated_member_use

import 'package:code_alpha_language_learner_app/data/models/language_models.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/lesson_provider.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/custom_button.dart';
import '../quiz/quiz_screen.dart';
import '../../../core/theme/app_theme.dart';

import '../../../data/repositories/language_repository.dart';

class LessonScreen extends StatefulWidget {
  final LessonModel lesson;
  const LessonScreen({super.key, required this.lesson});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.elasticOut),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LessonProvider>().startLesson(widget.lesson as LessonModel);
      _animController.forward();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LessonProvider>(
      builder: (context, vm, _) {
        if (vm.isCompleted) return _buildCompletionScreen(context, vm);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.textPrimary,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              widget.lesson.title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    '${vm.currentWordIndex + 1}/${vm.currentLesson?.words.length ?? 0}',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              _buildProgressBar(vm),
              Expanded(
                child: vm.currentWord == null
                    ? const Center(child: CircularProgressIndicator())
                    : _buildWordCard(context, vm),
              ),
              _buildNavigation(context, vm),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProgressBar(LessonProvider vm) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: vm.progress,
          backgroundColor: AppColors.surfaceLight,
          valueColor: const AlwaysStoppedAnimation(AppColors.primary),
          minHeight: 8,
        ),
      ),
    );
  }

  Widget _buildWordCard(BuildContext context, LessonProvider vm) {
    final word = vm.currentWord!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ScaleTransition(
        scale: _scaleAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: Column(
            children: [
              const SizedBox(height: 16),
              // Word Hero Card
              Expanded(
                flex: 3,
                child: GlassCard(
                  padding: const EdgeInsets.all(28),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        /// CATEGORY BADGE
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            word.category.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.primaryLight,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        /// MAIN WORD
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            word.word,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 35,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),

                        const SizedBox(height: 15),

                        /// PRONUNCIATION
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            children: [
                              const Icon(
                                Icons.volume_up_rounded,
                                color: AppColors.primaryLight,
                                size: 18,
                              ),

                              Text(
                                '[${word.pronunciation}]',
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.primaryLight,
                                  fontSize: 16,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Divider(color: AppColors.surfaceLight),

                        const SizedBox(height: 16),

                        /// TRANSLATION
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            word.translation,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.accentGreen,
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Example sentence card
              Expanded(
                flex: 2,
                child: GlassCard(
                  padding: const EdgeInsets.all(20),
                  color: AppColors.surfaceAccent,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.format_quote_rounded,
                            color: AppColors.accentGold,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Example Sentence',
                            style: TextStyle(
                              color: AppColors.accentGold,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        word.exampleSentence,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        word.exampleTranslation,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavigation(BuildContext context, LessonProvider vm) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Row(
          children: [
            if (vm.currentWordIndex > 0)
              GestureDetector(
                onTap: () {
                  vm.previousWord();
                  _animController.reset();
                  _animController.forward();
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.surfaceLight),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: GradientButton(
                text: vm.isLastWord ? 'Complete Lesson 🎉' : 'Next Word',
                icon: vm.isLastWord ? null : Icons.arrow_forward_rounded,
                onTap: () {
                  vm.nextWord();
                  if (!vm.isCompleted) {
                    _animController.reset();
                    _animController.forward();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletionScreen(BuildContext context, LessonProvider vm) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🎉', style: TextStyle(fontSize: 72)),
              const SizedBox(height: 24),
              const Text(
                'Lesson Complete!',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'You\'ve learned all ${widget.lesson.words.length} words in this lesson',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              GlassCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _completionStat(
                      '${widget.lesson.words.length}',
                      'Words',
                      '📖',
                    ),
                    _completionStat('+${widget.lesson.xpReward}', 'XP', '⚡'),
                    _completionStat(
                      '${widget.lesson.difficulty}★',
                      'Level',
                      '🏆',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              GradientButton(
                text: 'Take Quiz',
                icon: Icons.quiz_rounded,
                width: double.infinity,
                onTap: () {
                  final questions = LanguageRepository.generateQuiz(
                    widget.lesson.words,
                  );
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizScreen(
                        questions: questions,
                        lessonTitle: widget.lesson.title,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Back to Lessons',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _completionStat(String value, String label, String emoji) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 28)),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}