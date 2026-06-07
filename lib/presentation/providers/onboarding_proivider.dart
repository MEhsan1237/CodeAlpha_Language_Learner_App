// lib/presentation/viewmodels/onboarding_viewmodel.dart

import 'package:flutter/material.dart';


import '../../data/models/language_models.dart';
import '../../data/repositories/progress_repository.dart';

class OnboardingProvider extends ChangeNotifier {
  final ProgressRepository progressRepository;

  OnboardingProvider(this.progressRepository);

  final PageController pageController = PageController();
  final TextEditingController nameController = TextEditingController();

  int _page = 0;
  int get page => _page;

  String _name = '';
  String get name => _name;

  Language? _selectedLanguage;
  Language? get selectedLanguage => _selectedLanguage;

  final List<OnboardPageModel> pages = const [
    OnboardPageModel(
      emoji: '🌍',
      title: 'Learn Any Language',
      subtitle:
      'Master new languages with smart lessons, flashcards and quizzes — all in one place.',
      gradient: [Color(0xFF6C63FF), Color(0xFF9C6BFF)],
    ),
    OnboardPageModel(
      emoji: '🃏',
      title: 'Flashcard Magic',
      subtitle:
      'Flip cards to reveal translations, pronunciations, and example sentences.',
      gradient: [Color(0xFF00BFA6), Color(0xFF6C63FF)],
    ),
    OnboardPageModel(
      emoji: '🏆',
      title: 'Track Your Progress',
      subtitle:
      'Earn XP, maintain streaks, unlock achievements and level up your skills.',
      gradient: [Color(0xFFFFC107), Color(0xFFFF6B6B)],
    ),
  ];

  void updateName(String value) {
    _name = value;
    notifyListeners();
  }

  void selectLanguage(Language language) {
    _selectedLanguage = language;
    notifyListeners();
  }

  Future<void> nextPage() async {
    await pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );

    _page++;
    notifyListeners();
  }

  Future<void> skipToLanguagePage() async {
    await pageController.animateToPage(
      pages.length,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );

    _page = pages.length;
    notifyListeners();
  }

  Future<void> finish() async {
    if (_selectedLanguage == null) return;

    await progressRepository.saveUserName(
      _name.trim().isEmpty ? 'Learner' : _name.trim(),
    );

    await progressRepository.saveSelectedLanguage(
      _selectedLanguage!.code,
    );

    await progressRepository.setOnboardingDone();
  }

  @override
  void dispose() {
    pageController.dispose();
    nameController.dispose();
    super.dispose();
  }
}

class OnboardPageModel {
  final String emoji;
  final String title;
  final String subtitle;
  final List<Color> gradient;

  const OnboardPageModel({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.gradient,
  });
}