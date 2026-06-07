import 'package:flutter/foundation.dart';

import '../../data/models/language_models.dart';
import '../../data/repositories/progress_repository.dart';


enum QuizState { idle, active, answered, completed }

class QuizProvider extends ChangeNotifier {
  final ProgressRepository _progressRepo;

  QuizProvider(this._progressRepo);

  List<QuizQuestion> _questions = [];
  int _currentQuestionIndex = 0;
  String? _selectedAnswer;
  List<String> _userAnswers = [];
  QuizState _state = QuizState.idle;
  DateTime? _startTime;
  QuizResult? _result;
  int _timeLeft = 15;

  List<QuizQuestion> get questions => _questions;
  int get currentQuestionIndex => _currentQuestionIndex;
  String? get selectedAnswer => _selectedAnswer;
  QuizState get state => _state;
  QuizResult? get result => _result;
  int get timeLeft => _timeLeft;

  QuizQuestion? get currentQuestion =>
      _questions.isNotEmpty && _currentQuestionIndex < _questions.length
          ? _questions[_currentQuestionIndex]
          : null;

  double get progress =>
      _questions.isEmpty ? 0 : (_currentQuestionIndex + 1) / _questions.length;

  bool isCorrect(String answer) =>
      currentQuestion?.correctAnswer == answer;

  bool isSelected(String option) => _selectedAnswer == option;

  void loadQuiz(List<QuizQuestion> questions) {
    _questions = questions;
    _currentQuestionIndex = 0;
    _selectedAnswer = null;
    _userAnswers = [];
    _state = QuizState.active;
    _startTime = DateTime.now();
    _result = null;
    notifyListeners();
  }

  void selectAnswer(String answer) {
    if (_state != QuizState.active) return;
    _selectedAnswer = answer;
    _state = QuizState.answered;
    _userAnswers.add(answer);
    notifyListeners();
  }

  Future<void> nextQuestion() async {
    if (_currentQuestionIndex < _questions.length - 1) {
      _currentQuestionIndex++;
      _selectedAnswer = null;
      _state = QuizState.active;
      _timeLeft = 15;
    } else {
      await _completeQuiz();
    }
    notifyListeners();
  }

  Future<void> _completeQuiz() async {
    final correct = List.generate(_questions.length, (i) {
      return i < _userAnswers.length && _userAnswers[i] == _questions[i].correctAnswer;
    }).where((b) => b).length;

    final timeTaken = DateTime.now().difference(_startTime!);
    final xp = correct * 10 + (correct == _questions.length ? 50 : 0);

    await _progressRepo.addXp(xp);

    // Derive a lesson id from the first question's related word if available
    final lessonId = _questions.isNotEmpty &&
        _questions.first.relatedWord != null
        ? '${_questions.first.relatedWord!.languageCode}_quiz'
        : 'general_quiz';

    await _progressRepo.saveQuizScore(
      lessonId: lessonId,
      score: correct,
      total: _questions.length,
      xpEarned: xp,
      timeSeconds: timeTaken.inSeconds,
    );

    _result = QuizResult(
      totalQuestions: _questions.length,
      correctAnswers: correct,
      xpEarned: xp,
      timeTaken: timeTaken,
      questions: _questions,
      userAnswers: _userAnswers,
    );
    _state = QuizState.completed;
  }

  void reset() {
    _questions = [];
    _currentQuestionIndex = 0;
    _selectedAnswer = null;
    _userAnswers = [];
    _state = QuizState.idle;
    _result = null;
    notifyListeners();
  }
}