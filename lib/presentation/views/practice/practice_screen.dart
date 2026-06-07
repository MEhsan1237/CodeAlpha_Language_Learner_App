// lib/presentation/views/practice/practice_screen.dart
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/language_models.dart';
import '../../providers/home_provider.dart';
import '../../widgets/header_section.dart';
import '../../widgets/stars_widgets.dart';

import '../../widgets/glass_card.dart';
import '../flashcard/flashcard_screen.dart';
import '../quiz/quiz_screen.dart';
import '../../../core/theme/app_theme.dart';

import '../../../data/repositories/language_repository.dart';
import '../../../core/constants/app_constants.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, vm, _) {
        final lang = vm.selectedLanguage;
        final lessons = vm.lessons;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: AppColors.background,
                pinned: true,
                expandedHeight: 100,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  title: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Practice', style: TextStyle(color: AppColors.textPrimary, fontSize: 26, fontWeight: FontWeight.w800)),
                      if (lang != null)
                        Text(
                          '${lang.flag} ${lang.name}',
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                        ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildModeSection(context, vm, lessons),
                    const SizedBox(height: 24),
                    _buildCategoryPractice(context, vm),
                    const SizedBox(height: 24),
                    _buildQuizHistory(vm),
                    const SizedBox(height: 100),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModeSection(BuildContext context, HomeProvider vm, List<LessonModel> lessons) {
    final allWords = lessons.expand((l) => l.words).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: '⚡ Quick Practice'),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _modeTile(
                context,
                emoji: '🃏',
                title: 'Flashcards',
                desc: 'All words',
                color: AppColors.primary,
                onTap: allWords.isNotEmpty
                    ? () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FlashcardScreen(
                      words: allWords,
                      title: '${vm.selectedLanguage?.name ?? ''} Flashcards',
                    ),
                  ),
                )
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _modeTile(
                context,
                emoji: '🧠',
                title: 'Quick Quiz',
                desc: '10 questions',
                color: AppColors.accentPurple,
                onTap: allWords.length >= 4
                    ? () {
                  final q = LanguageRepository.generateQuiz(allWords, count: 10);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizScreen(
                        questions: q,
                        lessonTitle: 'Quick Quiz',
                      ),
                    ),
                  );
                }
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _modeTile(
                context,
                emoji: '🔄',
                title: 'Reverse Quiz',
                desc: 'Translation → Word',
                color: AppColors.phraseColor,
                onTap: allWords.length >= 4
                    ? () {
                  final q = LanguageRepository.generateReverseQuiz(allWords, count: 10);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizScreen(
                        questions: q,
                        lessonTitle: 'Reverse Quiz',
                      ),
                    ),
                  );
                }
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _modeTile(
                context,
                emoji: '⭐',
                title: 'Hard Words',
                desc: 'Review weak areas',
                color: AppColors.accentGold,
                onTap: allWords.length >= 4
                    ? () {
                  final shuffled = [...allWords]..shuffle();
                  final hard = shuffled.take(8).toList();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FlashcardScreen(
                        words: hard,
                        title: 'Hard Words',
                      ),
                    ),
                  );
                }
                    : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _modeTile(
      BuildContext context, {
        required String emoji,
        required String title,
        required String desc,
        required Color color,
        VoidCallback? onTap,
      }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color.withOpacity(0.18), color.withOpacity(0.06)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 30)),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14)),
            Text(desc, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryPractice(BuildContext context, HomeProvider vm) {
    final categories = [
      {'label': 'Vocabulary', 'cat': CategoryType.vocabulary, 'emoji': '📖', 'color': AppColors.vocabColor},
      {'label': 'Grammar', 'cat': CategoryType.grammar, 'emoji': '✏️', 'color': AppColors.grammarColor},
      {'label': 'Phrases', 'cat': CategoryType.phrases, 'emoji': '💬', 'color': AppColors.phraseColor},
      {'label': 'Pronunciation', 'cat': CategoryType.pronunciation, 'emoji': '🎤', 'color': AppColors.pronunciationColor},
      {'label': 'Conversation', 'cat': CategoryType.conversation, 'emoji': '🗣️', 'color': AppColors.conversationColor},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: '📂 Practice by Category'),
        const SizedBox(height: 12),
        ...categories.map((cat) {
          final words = LanguageRepository.getWordsForCategory(
            vm.selectedLanguage?.code ?? 'es',
            cat['cat'] as String,
          );
          if (words.isEmpty) return const SizedBox();
          final color = cat['color'] as Color;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FlashcardScreen(
                    words: words,
                    title: '${cat['label']} Flashcards',
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(cat['emoji'] as String, style: const TextStyle(fontSize: 22)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(cat['label'] as String, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                        Text('${words.length} words', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Practice',
                      style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildQuizHistory(HomeProvider vm) {
    final completed = vm.userProgress?.completedLessonIds ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: '📋 Completed Lessons', action: '${completed.length} done'),
        const SizedBox(height: 12),
        if (completed.isEmpty)
          GlassCard(
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text('🎯', style: TextStyle(fontSize: 40)),
                    SizedBox(height: 10),
                    Text('No lessons completed yet', style: TextStyle(color: AppColors.textMuted)),
                    Text('Start learning to track progress!', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  ],
                ),
              ),
            ),
          )
        else
          ...completed.take(5).map((id) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: AppColors.accentGreen, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(id.replaceAll('_', ' ').toUpperCase(), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ),
                  const XpBadge(xp: 50),
                ],
              ),
            ),
          )),
      ],
    );
  }
}