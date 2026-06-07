// lib/data/database/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static const _dbName = 'lingua_flow.db';
  static const _dbVersion = 1;

  // ── Table names ────────────────────────────────────────────────────
  static const tSettings = 'settings';
  static const tProgress = 'user_progress';
  static const tCompletedLessons = 'completed_lessons';
  static const tLearnedWords = 'learned_words';
  static const tFavoriteWords = 'favorite_words';
  static const tQuizScores = 'quiz_scores';
  static const tWordHistory = 'word_history';

  // Singleton
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    final path = join(dir, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: (db) async => await db.execute('PRAGMA foreign_keys = ON'),
    );
  }

  // ── Schema creation ────────────────────────────────────────────────
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tSettings (
        key   TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tProgress (
        id                    TEXT PRIMARY KEY,
        total_xp              INTEGER NOT NULL DEFAULT 0,
        streak_days           INTEGER NOT NULL DEFAULT 0,
        total_words_learned   INTEGER NOT NULL DEFAULT 0,
        total_lessons_done    INTEGER NOT NULL DEFAULT 0,
        total_quizzes_taken   INTEGER NOT NULL DEFAULT 0,
        last_active_date      TEXT    NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tCompletedLessons (
        lesson_id    TEXT    NOT NULL,
        completed_at TEXT    NOT NULL,
        xp_earned    INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (lesson_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE $tLearnedWords (
        word_id     TEXT NOT NULL,
        language    TEXT NOT NULL,
        learned_at  TEXT NOT NULL,
        review_count INTEGER NOT NULL DEFAULT 1,
        PRIMARY KEY (word_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE $tFavoriteWords (
        word_id      TEXT NOT NULL,
        language     TEXT NOT NULL,
        favorited_at TEXT NOT NULL,
        PRIMARY KEY (word_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE $tQuizScores (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        lesson_id    TEXT    NOT NULL,
        score        INTEGER NOT NULL,
        total        INTEGER NOT NULL,
        xp_earned    INTEGER NOT NULL DEFAULT 0,
        time_seconds INTEGER NOT NULL DEFAULT 0,
        taken_at     TEXT    NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tWordHistory (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        word_id     TEXT NOT NULL,
        action      TEXT NOT NULL,
        created_at  TEXT NOT NULL
      )
    ''');

    // Indexes for common queries
    await db.execute('CREATE INDEX idx_completed_lessons ON $tCompletedLessons(lesson_id)');
    await db.execute('CREATE INDEX idx_learned_words_lang ON $tLearnedWords(language)');
    await db.execute('CREATE INDEX idx_quiz_scores_lesson ON $tQuizScores(lesson_id)');

    // Insert default progress row
    await db.insert(tProgress, {
      'id': 'local_user',
      'total_xp': 0,
      'streak_days': 0,
      'total_words_learned': 0,
      'total_lessons_done': 0,
      'total_quizzes_taken': 0,
      'last_active_date': DateTime.now().toIso8601String(),
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future migrations go here
  }

  // ── Generic helpers ────────────────────────────────────────────────

  /// Read a single setting value; returns null if not found.
  Future<String?> getSetting(String key) async {
    final db = await database;
    final rows = await db.query(tSettings,
        columns: ['value'], where: 'key = ?', whereArgs: [key], limit: 1);
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  /// Upsert a single setting value.
  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      tSettings,
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ── Progress ───────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> getProgress() async {
    final db = await database;
    final rows = await db.query(tProgress,
        where: 'id = ?', whereArgs: ['local_user'], limit: 1);
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> upsertProgress(Map<String, dynamic> data) async {
    final db = await database;
    data['id'] = 'local_user';
    await db.insert(tProgress, data,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> incrementXp(int xp) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE $tProgress SET total_xp = total_xp + ? WHERE id = ?',
      [xp, 'local_user'],
    );
  }

  Future<void> setStreak(int streak) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE $tProgress SET streak_days = ? WHERE id = ?',
      [streak, 'local_user'],
    );
  }

  Future<void> setLastActiveDate(String iso) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE $tProgress SET last_active_date = ? WHERE id = ?',
      [iso, 'local_user'],
    );
  }

  // ── Completed lessons ──────────────────────────────────────────────

  Future<List<String>> getCompletedLessonIds() async {
    final db = await database;
    final rows = await db.query(tCompletedLessons, columns: ['lesson_id']);
    return rows.map((r) => r['lesson_id'] as String).toList();
  }

  Future<bool> isLessonCompleted(String lessonId) async {
    final db = await database;
    final rows = await db.query(tCompletedLessons,
        where: 'lesson_id = ?', whereArgs: [lessonId], limit: 1);
    return rows.isNotEmpty;
  }

  Future<void> markLessonCompleted(String lessonId, {int xpEarned = 0}) async {
    final db = await database;
    await db.insert(
      tCompletedLessons,
      {
        'lesson_id': lessonId,
        'completed_at': DateTime.now().toIso8601String(),
        'xp_earned': xpEarned,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore, // idempotent
    );
    // Keep total_lessons_done in sync
    await db.rawUpdate(
      'UPDATE $tProgress SET total_lessons_done = (SELECT COUNT(*) FROM $tCompletedLessons) WHERE id = ?',
      ['local_user'],
    );
  }

  // ── Learned words ──────────────────────────────────────────────────

  Future<Set<String>> getLearnedWordIds() async {
    final db = await database;
    final rows = await db.query(tLearnedWords, columns: ['word_id']);
    return rows.map((r) => r['word_id'] as String).toSet();
  }

  Future<void> markWordLearned(String wordId, String language) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();

    final existing = await db.query(tLearnedWords,
        where: 'word_id = ?', whereArgs: [wordId], limit: 1);

    if (existing.isEmpty) {
      await db.insert(tLearnedWords, {
        'word_id': wordId,
        'language': language,
        'learned_at': now,
        'review_count': 1,
      });
      // Increment total_words_learned
      await db.rawUpdate(
        'UPDATE $tProgress SET total_words_learned = total_words_learned + 1 WHERE id = ?',
        ['local_user'],
      );
    } else {
      // Word seen again — increment review count
      await db.rawUpdate(
        'UPDATE $tLearnedWords SET review_count = review_count + 1 WHERE word_id = ?',
        [wordId],
      );
    }

    // Log history
    await db.insert(tWordHistory, {
      'word_id': wordId,
      'action': 'learned',
      'created_at': now,
    });
  }

  // ── Favorites ──────────────────────────────────────────────────────

  Future<Set<String>> getFavoriteWordIds() async {
    final db = await database;
    final rows = await db.query(tFavoriteWords, columns: ['word_id']);
    return rows.map((r) => r['word_id'] as String).toSet();
  }

  Future<void> toggleFavoriteWord(String wordId, String language) async {
    final db = await database;
    final existing = await db.query(tFavoriteWords,
        where: 'word_id = ?', whereArgs: [wordId], limit: 1);

    if (existing.isEmpty) {
      await db.insert(tFavoriteWords, {
        'word_id': wordId,
        'language': language,
        'favorited_at': DateTime.now().toIso8601String(),
      });
    } else {
      await db.delete(tFavoriteWords,
          where: 'word_id = ?', whereArgs: [wordId]);
    }
  }

  // ── Quiz scores ────────────────────────────────────────────────────

  Future<void> saveQuizScore({
    required String lessonId,
    required int score,
    required int total,
    required int xpEarned,
    required int timeSeconds,
  }) async {
    final db = await database;
    await db.insert(tQuizScores, {
      'lesson_id': lessonId,
      'score': score,
      'total': total,
      'xp_earned': xpEarned,
      'time_seconds': timeSeconds,
      'taken_at': DateTime.now().toIso8601String(),
    });
    await db.rawUpdate(
      'UPDATE $tProgress SET total_quizzes_taken = total_quizzes_taken + 1 WHERE id = ?',
      ['local_user'],
    );
  }

  Future<List<Map<String, dynamic>>> getQuizScores(String lessonId) async {
    final db = await database;
    return db.query(tQuizScores,
        where: 'lesson_id = ?',
        whereArgs: [lessonId],
        orderBy: 'taken_at DESC');
  }

  Future<List<Map<String, dynamic>>> getAllQuizScores() async {
    final db = await database;
    return db.query(tQuizScores, orderBy: 'taken_at DESC');
  }

  // ── Utilities ──────────────────────────────────────────────────────

  /// Completely wipe all user data (useful for reset/debug).
  Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(tSettings);
      await txn.delete(tCompletedLessons);
      await txn.delete(tLearnedWords);
      await txn.delete(tFavoriteWords);
      await txn.delete(tQuizScores);
      await txn.delete(tWordHistory);
      await txn.rawUpdate('''
        UPDATE $tProgress SET
          total_xp = 0,
          streak_days = 0,
          total_words_learned = 0,
          total_lessons_done = 0,
          total_quizzes_taken = 0,
          last_active_date = ?
        WHERE id = ?
      ''', [DateTime.now().toIso8601String(), 'local_user']);
    });
  }

  Future<void> close() async {
    final db = _db;
    if (db != null) {
      await db.close();
      _db = null;
    }
  }
}