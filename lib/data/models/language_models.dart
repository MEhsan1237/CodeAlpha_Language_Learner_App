// lib/data/models/language_model.dart

class Language {
  final String code;
  final String name;
  final String nativeName;
  final String flag;
  final String description;
  final int totalLessons;

  const Language({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.flag,
    required this.description,
    required this.totalLessons,
  });
}

class WordModel {
  final String id;
  final String word;
  final String translation;
  final String pronunciation;
  final String exampleSentence;
  final String exampleTranslation;
  final String category;
  final String languageCode;
  final String? imageUrl;
  final String difficulty; // beginner, intermediate, advanced
  bool isLearned;
  bool isFavorite;

  WordModel({
    required this.id,
    required this.word,
    required this.translation,
    required this.pronunciation,
    required this.exampleSentence,
    required this.exampleTranslation,
    required this.category,
    required this.languageCode,
    this.imageUrl,
    this.difficulty = 'beginner',
    this.isLearned = false,
    this.isFavorite = false,
  });

  WordModel copyWith({
    bool? isLearned,
    bool? isFavorite,
  }) {
    return WordModel(
      id: id,
      word: word,
      translation: translation,
      pronunciation: pronunciation,
      exampleSentence: exampleSentence,
      exampleTranslation: exampleTranslation,
      category: category,
      languageCode: languageCode,
      imageUrl: imageUrl,
      difficulty: difficulty,
      isLearned: isLearned ?? this.isLearned,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'word': word,
    'translation': translation,
    'isLearned': isLearned,
    'isFavorite': isFavorite,
  };
}

class LessonModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String languageCode;
  final int difficulty; // 1-5
  final List<WordModel> words;
  final int xpReward;
  final String duration; // e.g., "10 min"
  bool isCompleted;
  bool isLocked;

  LessonModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.languageCode,
    required this.difficulty,
    required this.words,
    required this.xpReward,
    required this.duration,
    this.isCompleted = false,
    this.isLocked = false,
  });
}

class QuizQuestion {
  final String id;
  final String question;
  final String correctAnswer;
  final List<String> options;
  final String type; // multiple_choice, fill_blank, true_false, listen
  final WordModel? relatedWord;

  const QuizQuestion({
    required this.id,
    required this.question,
    required this.correctAnswer,
    required this.options,
    required this.type,
    this.relatedWord,
  });
}

class QuizResult {
  final int totalQuestions;
  final int correctAnswers;
  final int xpEarned;
  final Duration timeTaken;
  final List<QuizQuestion> questions;
  final List<String> userAnswers;

  const QuizResult({
    required this.totalQuestions,
    required this.correctAnswers,
    required this.xpEarned,
    required this.timeTaken,
    required this.questions,
    required this.userAnswers,
  });

  double get accuracy => (correctAnswers / totalQuestions) * 100;
  bool get isPerfect => correctAnswers == totalQuestions;
}

class UserProgress {
  final String userId;
  int totalXp;
  int streakDays;
  int totalWordsLearned;
  int totalLessonsCompleted;
  int totalQuizzesTaken;
  DateTime lastActiveDate;
  Map<String, int> categoryProgress; // category -> words learned
  List<String> completedLessonIds;
  Map<String, List<int>> quizScores; // lessonId -> scores list

  UserProgress({
    required this.userId,
    this.totalXp = 0,
    this.streakDays = 0,
    this.totalWordsLearned = 0,
    this.totalLessonsCompleted = 0,
    this.totalQuizzesTaken = 0,
    DateTime? lastActiveDate,
    Map<String, int>? categoryProgress,
    List<String>? completedLessonIds,
    Map<String, List<int>>? quizScores,
  })  : lastActiveDate = lastActiveDate ?? DateTime.now(),
        categoryProgress = categoryProgress ?? {},
        completedLessonIds = completedLessonIds ?? [],
        quizScores = quizScores ?? {};

  String get level {
    if (totalXp < 500) return 'Beginner';
    if (totalXp < 1500) return 'Elementary';
    if (totalXp < 3000) return 'Intermediate';
    if (totalXp < 6000) return 'Upper-Intermediate';
    if (totalXp < 10000) return 'Advanced';
    return 'Master';
  }

  int get levelNumber {
    if (totalXp < 500) return 1;
    if (totalXp < 1500) return 2;
    if (totalXp < 3000) return 3;
    if (totalXp < 6000) return 4;
    if (totalXp < 10000) return 5;
    return 6;
  }

  double get levelProgress {
    final levels = [0, 500, 1500, 3000, 6000, 10000];
    final idx = levelNumber - 1;
    if (idx >= levels.length - 1) return 1.0;
    final start = levels[idx];
    final end = levels[idx + 1];
    return ((totalXp - start) / (end - start)).clamp(0.0, 1.0);
  }
}