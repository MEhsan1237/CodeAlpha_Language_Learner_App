// lib/data/repositories/language_repository.dart

import '../language/arabic_data.dart';
import '../language/french_data.dart';
import '../language/german_data.dart';
import '../language/italian_data.dart';
import '../language/japanese_data.dart';
import '../language/korean_data.dart';
import '../language/mandarin_data.dart';
import '../language/spanish_data.dart';
import '../models/language_models.dart';

class LanguageRepository {
  static final List<Language> supportedLanguages = [
    const Language(
      code: 'es',
      name: 'Spanish',
      nativeName: 'Español',
      flag: '🇪🇸',
      description: 'The world\'s 2nd most spoken language natively',
      totalLessons: 30,
    ),
    const Language(
      code: 'fr',
      name: 'French',
      nativeName: 'Français',
      flag: '🇫🇷',
      description: 'The language of love, art and diplomacy',
      totalLessons: 20,
    ),
    const Language(
      code: 'ja',
      name: 'Japanese',
      nativeName: '日本語',
      flag: '🇯🇵',
      description: 'A fascinating language with 3 writing systems',
      totalLessons: 18,
    ),
    const Language(
      code: 'de',
      name: 'German',
      nativeName: 'Deutsch',
      flag: '🇩🇪',
      description: 'The most spoken native language in Europe',
      totalLessons: 18,
    ),
    const Language(
      code: 'zh',
      name: 'Mandarin',
      nativeName: '普通话',
      flag: '🇨🇳',
      description: 'The most spoken language in the world',
      totalLessons: 16,
    ),
    const Language(
      code: 'ar',
      name: 'Arabic',
      nativeName: 'العربية',
      flag: '🇸🇦',
      description: 'An ancient language with rich history',
      totalLessons: 15,
    ),
    const Language(
      code: 'ko',
      name: 'Korean',
      nativeName: '한국어',
      flag: '🇰🇷',
      description: 'A logical and elegant language system',
      totalLessons: 16,
    ),
    const Language(
      code: 'it',
      name: 'Italian',
      nativeName: 'Italiano',
      flag: '🇮🇹',
      description: 'The language of art, music and cuisine',
      totalLessons: 18,
    ),
  ];

  static List<LessonModel> getLessonsForLanguage(String langCode) {
    switch (langCode) {
      case 'es': return spanishLessons;
      case 'fr': return frenchLessons;
      case 'ja': return japaneseLessons;
      case 'de': return germanLessons;
      case 'zh': return mandarinLessons;
      case 'ar': return arabicLessons;
      case 'ko': return koreanLessons;
      case 'it': return italianLessons;
      default: return spanishLessons;
    }
  }

  static List<WordModel> getWordsForCategory(String langCode, String category) {
    final lessons = getLessonsForLanguage(langCode);
    return lessons
        .where((l) => l.category == category)
        .expand((l) => l.words)
        .toList();
  }









  // ── QUIZ GENERATION ───────────────────────────────────────────────────
  static List<QuizQuestion> generateQuiz(List<WordModel> words, {int count = 10}) {
    final List<QuizQuestion> questions = [];
    final shuffled = [...words]..shuffle();
    final selected = shuffled.take(count.clamp(0, words.length)).toList();

    for (int i = 0; i < selected.length; i++) {
      final word = selected[i];
      final wrongOptions = words
          .where((w) => w.id != word.id)
          .toList()
        ..shuffle();
      final distractors = wrongOptions.take(3).map((w) => w.translation).toList();
      final options = [...distractors, word.translation]..shuffle();

      questions.add(QuizQuestion(
        id: 'q_$i',
        question: 'What is the meaning of "${word.word}"?',
        correctAnswer: word.translation,
        options: options,
        type: 'multiple_choice',
        relatedWord: word,
      ));
    }
    return questions;
  }

  static List<QuizQuestion> generateReverseQuiz(List<WordModel> words, {int count = 10}) {
    final List<QuizQuestion> questions = [];
    final shuffled = [...words]..shuffle();
    final selected = shuffled.take(count.clamp(0, words.length)).toList();

    for (int i = 0; i < selected.length; i++) {
      final word = selected[i];
      final wrongOptions = words
          .where((w) => w.id != word.id)
          .toList()
        ..shuffle();
      final distractors = wrongOptions.take(3).map((w) => w.word).toList();
      final options = [...distractors, word.word]..shuffle();

      questions.add(QuizQuestion(
        id: 'qr_$i',
        question: 'How do you say "${word.translation}"?',
        correctAnswer: word.word,
        options: options,
        type: 'multiple_choice',
        relatedWord: word,
      ));
    }
    return questions;
  }
}