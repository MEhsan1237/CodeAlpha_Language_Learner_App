import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';

import '../../data/models/language_models.dart';
import '../../data/repositories/progress_repository.dart';

class LessonProvider extends ChangeNotifier {
  final ProgressRepository _progressRepo;

  LessonProvider(this._progressRepo);

  LessonModel? _currentLesson;
  int _currentWordIndex = 0;
  bool _isCompleted = false;
  Set<String> _learnedWordIds = {};

  LessonModel? get currentLesson => _currentLesson;
  int get currentWordIndex => _currentWordIndex;
  bool get isCompleted => _isCompleted;
  WordModel? get currentWord =>
      _currentLesson != null && _currentWordIndex < _currentLesson!.words.length
          ? _currentLesson!.words[_currentWordIndex]
          : null;
  double get progress =>
      _currentLesson != null ? (_currentWordIndex + 1) / _currentLesson!.words.length : 0;
  bool get isLastWord =>
      _currentLesson != null && _currentWordIndex >= _currentLesson!.words.length - 1;

  Future<void> startLesson(LessonModel lesson) async {
    _currentLesson = lesson;
    _currentWordIndex = 0;
    _isCompleted = false;
    _learnedWordIds = await _progressRepo.getLearnedWordIds();
    notifyListeners();
  }

  bool isWordLearned(String wordId) => _learnedWordIds.contains(wordId);

  Future<void> nextWord() async {
    if (_currentLesson == null) return;
    if (currentWord != null) {
      await _progressRepo.markWordLearned(
        currentWord!.id,
        language: currentWord!.languageCode,
      );
      _learnedWordIds.add(currentWord!.id);
    }
    if (_currentWordIndex < _currentLesson!.words.length - 1) {
      _currentWordIndex++;
    } else {
      await _completeLesson();
    }
    notifyListeners();
  }

  Future<void> previousWord() async {
    if (_currentWordIndex > 0) {
      _currentWordIndex--;
      notifyListeners();
    }
  }

  Future<void> _completeLesson() async {
    if (_currentLesson == null) return;
    _isCompleted = true;
    await _progressRepo.markLessonCompleted(_currentLesson!.id);
    await _progressRepo.addXp(AppConstants.xpPerLessonComplete);
  }

  void reset() {
    _currentLesson = null;
    _currentWordIndex = 0;
    _isCompleted = false;
    notifyListeners();
  }
}