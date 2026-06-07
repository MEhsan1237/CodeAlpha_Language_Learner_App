
import 'package:flutter/foundation.dart';


import '../../data/models/language_models.dart';
import '../../data/repositories/language_repository.dart';
import '../../data/repositories/progress_repository.dart';


class HomeProvider extends ChangeNotifier {
  final ProgressRepository _progressRepo;

  HomeProvider(this._progressRepo);

  Language? _selectedLanguage;
  UserProgress? _userProgress;
  List<LessonModel> _lessons = [];
  bool _isLoading = true;
  String _userName = 'Learner';
  int _selectedCategoryIndex = 0;

  Language? get selectedLanguage => _selectedLanguage;
  UserProgress? get userProgress => _userProgress;
  List<LessonModel> get lessons => _lessons;
  bool get isLoading => _isLoading;
  String get userName => _userName;
  int get selectedCategoryIndex => _selectedCategoryIndex;

  List<String> get categories => [
    'All', 'Vocabulary', 'Grammar', 'Phrases', 'Pronunciation', 'Conversation'
  ];

  List<LessonModel> get filteredLessons {
    if (_selectedCategoryIndex == 0) return _lessons;
    final cat = categories[_selectedCategoryIndex].toLowerCase();
    return _lessons.where((l) => l.category == cat).toList();
  }

  int get completedLessonsCount =>
      _userProgress?.completedLessonIds.length ?? 0;

  double get overallProgress {
    if (_lessons.isEmpty) return 0;
    return completedLessonsCount / _lessons.length;
  }

  List<LessonModel> get todaysLessons {
    final incomplete = _lessons.where((l) => !l.isCompleted).toList();
    return incomplete.take(3).toList();
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    await _progressRepo.init();
    final langCode = await _progressRepo.getSelectedLanguage() ?? 'es';
    _userName = await _progressRepo.getUserName();
    _userProgress = (await _progressRepo.loadProgress()) as UserProgress?;

    _selectedLanguage = LanguageRepository.supportedLanguages
        .firstWhere((l) => l.code == langCode, orElse: () => LanguageRepository.supportedLanguages.first);

    _loadLessons(langCode);
    await _progressRepo.updateStreak();
    _userProgress = (await _progressRepo.loadProgress()) as UserProgress?;

    _isLoading = false;
    notifyListeners();
  }

  void _loadLessons(String langCode) {
    _lessons = LanguageRepository.getLessonsForLanguage(langCode);
    final completedIds = _userProgress?.completedLessonIds ?? [];
    for (int i = 0; i < _lessons.length; i++) {
      _lessons[i].isCompleted = completedIds.contains(_lessons[i].id);
      // Lock lessons beyond the first few until previous ones are done
      if (i > 2 && !_lessons[i - 1].isCompleted) {
        _lessons[i].isLocked = true;
      }
    }
  }

  Future<void> selectLanguage(Language language) async {
    await _progressRepo.saveSelectedLanguage(language.code);
    _selectedLanguage = language;
    _loadLessons(language.code);
    notifyListeners();
  }

  void selectCategory(int index) {
    _selectedCategoryIndex = index;
    notifyListeners();
  }

  Future<void> refresh() async {
    await initialize();
  }
}