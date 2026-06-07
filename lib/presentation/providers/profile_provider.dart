// lib/presentation/viewmodels/profile_viewmodel.dart
import 'package:flutter/material.dart';


import '../../data/models/language_models.dart';
import '../../data/repositories/progress_repository.dart';

class ProfileProvider extends ChangeNotifier {
  final ProgressRepository _progressRepo;

  ProfileProvider(this._progressRepo);

  UserProgress? _progress;
  String _userName = 'Learner';
  bool _isLoading = true;

  UserProgress? get progress => _progress;
  String get userName => _userName;
  bool get isLoading => _isLoading;

  Future<void> loadProfile() async {
    _isLoading = true;
    notifyListeners();
    _progress = await _progressRepo.loadProgress();
    _userName = await _progressRepo.getUserName();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateUserName(String name) async {
    await _progressRepo.saveUserName(name);
    _userName = name;
    notifyListeners();
  }

  List<Map<String, dynamic>> get achievements {
    final xp = _progress?.totalXp ?? 0;
    return [
      {'title': 'First Steps', 'desc': 'Complete your first lesson', 'icon': '🎯', 'unlocked': (_progress?.totalLessonsCompleted ?? 0) >= 1},
      {'title': 'Word Collector', 'desc': 'Learn 50 words', 'icon': '📚', 'unlocked': (_progress?.totalWordsLearned ?? 0) >= 50},
      {'title': 'On Fire', 'desc': 'Maintain a 7-day streak', 'icon': '🔥', 'unlocked': (_progress?.streakDays ?? 0) >= 7},
      {'title': 'XP Hunter', 'desc': 'Earn 500 XP', 'icon': '⚡', 'unlocked': xp >= 500},
      {'title': 'Quiz Master', 'desc': 'Score 100% on a quiz', 'icon': '🏆', 'unlocked': xp >= 200},
      {'title': 'Polyglot', 'desc': 'Reach level 5', 'icon': '🌍', 'unlocked': (_progress?.levelNumber ?? 1) >= 5},
    ];
  }
}