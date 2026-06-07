// lib/presentation/views/home/home_screen.dart
// ignore_for_file: unnecessary_underscores, use_build_context_synchronously, deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/language_models.dart';
import '../../providers/home_provider.dart';
import '../../widgets/header_section.dart';
import '../../widgets/stars_widgets.dart';

import '../../widgets/progress_ring.dart';
import '../../widgets/catagory_chip.dart';

import '../../widgets/glass_card.dart';
import '../../widgets/streak_widget.dart';
import '../lesson/lesson_screen.dart';
import '../../../core/theme/app_theme.dart';

import '../../../data/repositories/language_repository.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, vm, _) {
        if (vm.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        return Scaffold(
          body: RefreshIndicator(
            onRefresh: vm.refresh,
            color: AppColors.primary,
            child: CustomScrollView(
              slivers: [
                _buildAppBar(vm),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: 8),
                      _buildProgressBanner(vm),
                      const SizedBox(height: 24),
                      _buildDailyGoal(vm),
                      const SizedBox(height: 24),
                      _buildCategoryFilter(vm),
                      const SizedBox(height: 16),
                      _buildLessonList(vm),
                      const SizedBox(height: 100),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppBar(HomeProvider vm) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.background,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryDark, AppColors.background],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _greeting(),
                            style: TextStyle(
                              color: AppColors.textSecondary.withOpacity(0.9),
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            vm.userName,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          StreakWidget(
                            streak: vm.userProgress?.streakDays ?? 0,
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => _showLanguageSelector(context, vm),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.08),
                                ),
                              ),
                              child: Text(
                                vm.selectedLanguage?.flag ?? '🌍',
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBanner(HomeProvider vm) {
    final progress = vm.userProgress;
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          ProgressRing(
            progress: progress?.levelProgress ?? 0,
            size: 72,
            color: AppColors.primary,
            strokeWidth: 7,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${progress?.levelNumber ?? 1}',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  progress?.level ?? 'Beginner',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${progress?.totalXp ?? 0} XP earned',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress?.levelProgress ?? 0,
                    backgroundColor: AppColors.surfaceLight,
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            children: [
              _statPill(
                '${vm.completedLessonsCount}',
                'Lessons',
                AppColors.accentGreen,
              ),
              const SizedBox(height: 8),
              _statPill(
                '${progress?.totalXp ?? 0}',
                'XP',
                AppColors.accentGold,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statPill(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyGoal(HomeProvider vm) {
    final today = vm.todaysLessons;
    if (today.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: '📅 Today\'s Lessons'),
        const SizedBox(height: 12),
        SizedBox(
          height: 130,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: today.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) => _buildDailyCard(today[i]),
          ),
        ),
      ],
    );
  }

  Widget _buildDailyCard(LessonModel lesson) {
    final catColor = _categoryColor(lesson.category);
    return GestureDetector(
      onTap: () => _openLesson(context, lesson),
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [catColor.withOpacity(0.2), catColor.withOpacity(0.05)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: catColor.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: catColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _categoryIcon(lesson.category),
                    color: catColor,
                    size: 20,
                  ),
                ),
                XpBadge(xp: lesson.xpReward),
              ],
            ),
            const Spacer(),
            Text(
              lesson.title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              lesson.duration,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilter(HomeProvider vm) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: vm.categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) => CategoryChip(
          label: vm.categories[i],
          isSelected: vm.selectedCategoryIndex == i,
          color: AppColors.primary,
          onTap: () => vm.selectCategory(i),
        ),
      ),
    );
  }

  Widget _buildLessonList(HomeProvider vm) {
    final lessons = vm.filteredLessons;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: '📖 All Lessons',
          action: '${lessons.length} lessons',
        ),
        const SizedBox(height: 12),
        ...lessons.map(
              (lesson) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildLessonCard(lesson),
          ),
        ),
      ],
    );
  }

  Widget _buildLessonCard(LessonModel lesson) {
    final catColor = _categoryColor(lesson.category);
    return GlassCard(
      onTap: lesson.isLocked ? null : () => _openLesson(context, lesson),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: lesson.isCompleted
                  ? AppColors.accentGreen.withOpacity(0.15)
                  : catColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: lesson.isLocked
                ? const Icon(
              Icons.lock_rounded,
              color: AppColors.textMuted,
              size: 22,
            )
                : lesson.isCompleted
                ? const Icon(
              Icons.check_circle_rounded,
              color: AppColors.accentGreen,
              size: 26,
            )
                : Icon(
              _categoryIcon(lesson.category),
              color: catColor,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        lesson.title,
                        style: TextStyle(
                          color: lesson.isLocked
                              ? AppColors.textMuted
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (!lesson.isLocked) XpBadge(xp: lesson.xpReward),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  lesson.description,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    DifficultyStars(difficulty: lesson.difficulty),
                    const SizedBox(width: 4),
                    Text(
                      '• ${lesson.duration}',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: catColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        lesson.category,
                        style: TextStyle(
                          color: catColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!lesson.isLocked)
            Icon(
              Icons.chevron_right_rounded,
              color: lesson.isCompleted
                  ? AppColors.accentGreen
                  : AppColors.textMuted,
            ),
        ],
      ),
    );
  }

  void _openLesson(BuildContext context, LessonModel lesson) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LessonScreen(lesson: lesson)),
    ).then((_) => context.read<HomeProvider>().initialize());
  }

  void _showLanguageSelector(BuildContext context, HomeProvider vm) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.9,
            builder: (context, scrollController) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.textMuted,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Choose Language',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: LanguageRepository.supportedLanguages.length,
                        itemBuilder: (context, index) {
                          final lang =
                          LanguageRepository.supportedLanguages[index];

                          final isSelected =
                              vm.selectedLanguage?.code == lang.code;

                          return GestureDetector(
                            onTap: () {
                              vm.selectLanguage(lang);
                              Navigator.pop(context);
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary.withOpacity(0.15)
                                    : AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : Colors.transparent,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    lang.flag,
                                    style: const TextStyle(fontSize: 28),
                                  ),

                                  const SizedBox(width: 14),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          lang.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),

                                        const SizedBox(height: 2),

                                        Text(
                                          lang.nativeName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(width: 10),

                                  Flexible(
                                    child: Text(
                                      '${lang.totalLessons} lessons',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.end,
                                      style: const TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),

                                  if (isSelected) ...[
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: AppColors.primary,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _greeting() {
    final now = DateTime.now();

    final hour = now.hour;

    String greeting;

    // 6 AM → 11:59 AM
    if (hour >= 6 && hour < 12) {
      greeting = 'Good Morning';
    }
    // 12 PM → 5:59 PM
    else if (hour >= 12 && hour < 18) {
      greeting = 'Good Afternoon';
    }
    // 6 PM → 7:59 PM
    else if (hour >= 18 && hour < 20) {
      greeting = 'Good Evening';
    }
    // 8 PM → 5:59 AM
    else {
      greeting = 'Good Night';
    }

    return '$greeting ';
  }

  Color _categoryColor(String category) {
    switch (category) {
      case 'vocabulary':
        return AppColors.vocabColor;
      case 'grammar':
        return AppColors.grammarColor;
      case 'phrases':
        return AppColors.phraseColor;
      case 'pronunciation':
        return AppColors.pronunciationColor;
      case 'conversation':
        return AppColors.conversationColor;
      default:
        return AppColors.primary;
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'vocabulary':
        return Icons.menu_book_rounded;
      case 'grammar':
        return Icons.auto_fix_high_rounded;
      case 'phrases':
        return Icons.chat_bubble_outline_rounded;
      case 'pronunciation':
        return Icons.record_voice_over_rounded;
      case 'conversation':
        return Icons.people_outline_rounded;
      default:
        return Icons.school_rounded;
    }
  }
}