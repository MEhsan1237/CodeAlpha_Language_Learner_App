import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../database/database_connections.dart';
import '../models/language_models.dart';

class ProgressRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;
  SharedPreferences? _prefs;
  bool _initialized = false;

  // ── Boot ────────────────────────────────────────────────────────────

  Future<void> init() async {
    if (_initialized) return;
    await Future.wait([
      _db.database,
      SharedPreferences.getInstance().then((p) => _prefs = p),
    ]);
    _initialized = true;
  }

  SharedPreferences get _p {
    assert(_initialized, 'ProgressRepository.init() must be called first');
    return _prefs!;
  }

  // ── Language selection  (SQLite settings table) ────────────────────

  Future<String?> getSelectedLanguage() async {
    await init();
    return _db.getSetting(AppConstants.selectedLanguageKey);
  }

  Future<void> saveSelectedLanguage(String langCode) async {
    await init();
    await _db.setSetting(AppConstants.selectedLanguageKey, langCode);
  }

  // ── User name  (SharedPreferences — tiny, needed at cold start) ────

  Future<String> getUserName() async {
    await init();
    return _p.getString(AppConstants.userNameKey) ?? 'Learner';
  }

  Future<void> saveUserName(String name) async {
    await init();
    await _p.setString(AppConstants.userNameKey, name);
  }

  // ── Full progress object ───────────────────────────────────────────

  Future<UserProgress> loadProgress() async {
    await init();
    final row = await _db.getProgress();
    final completedIds = await _db.getCompletedLessonIds();

    if (row == null) {
      return UserProgress(
        userId: 'local_user',
        completedLessonIds: completedIds,
      );
    }

    return UserProgress(
      userId: 'local_user',
      totalXp: (row['total_xp'] as int?) ?? 0,
      streakDays: (row['streak_days'] as int?) ?? 0,
      totalWordsLearned: (row['total_words_learned'] as int?) ?? 0,
      totalLessonsCompleted: (row['total_lessons_done'] as int?) ?? 0,
      totalQuizzesTaken: (row['total_quizzes_taken'] as int?) ?? 0,
      lastActiveDate: DateTime.parse(
          row['last_active_date'] as String? ??
              DateTime.now().toIso8601String()),
      completedLessonIds: completedIds,
    );
  }

  Future<void> saveProgress(UserProgress progress) async {
    await init();
    await _db.upsertProgress({
      'total_xp': progress.totalXp,
      'streak_days': progress.streakDays,
      'total_words_learned': progress.totalWordsLearned,
      'total_lessons_done': progress.totalLessonsCompleted,
      'total_quizzes_taken': progress.totalQuizzesTaken,
      'last_active_date': progress.lastActiveDate.toIso8601String(),
    });
  }

  // ── XP ─────────────────────────────────────────────────────────────

  Future<void> addXp(int xp) async {
    await init();
    await _db.incrementXp(xp);
  }

  // ── Lessons ────────────────────────────────────────────────────────

  Future<void> markLessonCompleted(String lessonId, {int xpEarned = 0}) async {
    await init();
    await _db.markLessonCompleted(lessonId, xpEarned: xpEarned);
  }

  Future<bool> isLessonCompleted(String lessonId) async {
    await init();
    return _db.isLessonCompleted(lessonId);
  }

  // ── Streak ─────────────────────────────────────────────────────────

  Future<void> updateStreak() async {
    await init();
    final row = await _db.getProgress();
    final now = DateTime.now();

    if (row != null) {
      final lastStr = row['last_active_date'] as String?;
      if (lastStr != null) {
        final last = DateTime.parse(lastStr);
        final lastDay = DateTime(last.year, last.month, last.day);
        final today   = DateTime(now.year,  now.month,  now.day);
        final diff    = today.difference(lastDay).inDays;

        if (diff == 1) {
          final current = (row['streak_days'] as int?) ?? 0;
          await _db.setStreak(current + 1);
        } else if (diff > 1) {
          await _db.setStreak(1);
        }
        // diff == 0: same day, don't touch streak
      } else {
        await _db.setStreak(1);
      }
    }

    await _db.setLastActiveDate(now.toIso8601String());
  }

  // ── Word progress ──────────────────────────────────────────────────

  Future<Set<String>> getLearnedWordIds() async {
    await init();
    return _db.getLearnedWordIds();
  }

  Future<void> markWordLearned(String wordId, {String language = 'unknown'}) async {
    await init();
    await _db.markWordLearned(wordId, language);
  }

  // ── Favorites ──────────────────────────────────────────────────────

  Future<Set<String>> getFavoriteWordIds() async {
    await init();
    return _db.getFavoriteWordIds();
  }

  Future<void> toggleFavoriteWord(String wordId, {String language = 'unknown'}) async {
    await init();
    await _db.toggleFavoriteWord(wordId, language);
  }

  // ── Quiz scores ────────────────────────────────────────────────────

  Future<void> saveQuizScore({
    required String lessonId,
    required int score,
    required int total,
    required int xpEarned,
    required int timeSeconds,
  }) async {
    await init();
    await _db.saveQuizScore(
      lessonId: lessonId,
      score: score,
      total: total,
      xpEarned: xpEarned,
      timeSeconds: timeSeconds,
    );
  }

  Future<List<Map<String, dynamic>>> getQuizScores(String lessonId) async {
    await init();
    return _db.getQuizScores(lessonId);
  }

  Future<List<Map<String, dynamic>>> getAllQuizScores() async {
    await init();
    return _db.getAllQuizScores();
  }

  // ── Onboarding  (SharedPreferences — needed before DB warms up) ────

  Future<bool> isOnboardingDone() async {
    await init();
    return _p.getBool(AppConstants.onboardingDoneKey) ?? false;
  }

  Future<void> setOnboardingDone() async {
    await init();
    await _p.setBool(AppConstants.onboardingDoneKey, true);
  }

  // ── Reset ──────────────────────────────────────────────────────────

  Future<void> resetAllData() async {
    await init();
    await _db.clearAllData();
    await _p.remove(AppConstants.userNameKey);
    await _p.remove(AppConstants.onboardingDoneKey);
  }
}