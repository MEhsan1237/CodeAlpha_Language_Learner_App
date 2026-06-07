// lib/core/constants/app_constants.dart

class AppConstants {
  static const appName = 'LinguaFlow';
  static const appVersion = '1.0.0';

  // SQLite database name (managed by DatabaseHelper)
  static const dbName = 'lingua_flow.db';

  // SharedPreferences keys — only for flags needed before the DB warms up
  static const selectedLanguageKey = 'selected_language'; // also mirrored in SQLite settings
  static const userNameKey = 'user_name';
  static const onboardingDoneKey = 'onboarding_done';

  // Quiz settings
  static const quizTimePerQuestion = 15; // seconds
  static const questionsPerQuiz = 10;
  static const flashcardsPerSession = 8;

  // XP rewards
  static const xpPerCorrectAnswer = 10;
  static const xpPerLessonComplete = 50;
  static const xpPerPerfectQuiz = 100;
  static const xpPerStreak = 25;
}

class LanguageCode {
  static const spanish = 'es';
  static const french = 'fr';
  static const japanese = 'ja';
  static const german = 'de';
  static const mandarin = 'zh';
  static const arabic = 'ar';
  static const portuguese = 'pt';
  static const korean = 'ko';
  static const italian = 'it';
  static const hindi = 'hi';
}

class CategoryType {
  static const vocabulary = 'vocabulary';
  static const grammar = 'grammar';
  static const phrases = 'phrases';
  static const pronunciation = 'pronunciation';
  static const conversation = 'conversation';
}