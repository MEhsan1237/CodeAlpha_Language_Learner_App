import 'package:flutter/material.dart';


import '../../data/models/language_models.dart';
import '../../data/repositories/progress_repository.dart';

class FlashcardProvider extends ChangeNotifier {
  final ProgressRepository _progressRepo;

  FlashcardProvider(this._progressRepo);

  List<WordModel> _cards = [];
  int _currentIndex = 0;
  bool _isFlipped = false;
  Set<String> _knownCards = {};
  Set<String> _unknownCards = {};
  bool _sessionComplete = false;

  List<WordModel> get cards => _cards;
  int get currentIndex => _currentIndex;
  bool get isFlipped => _isFlipped;
  bool get sessionComplete => _sessionComplete;
  WordModel? get currentCard => _cards.isNotEmpty ? _cards[_currentIndex] : null;
  double get progress => _cards.isEmpty ? 0 : (_currentIndex + 1) / _cards.length;
  int get knownCount => _knownCards.length;
  int get unknownCount => _unknownCards.length;
  int get remainingCount => _cards.length - _currentIndex - 1;

  void loadCards(List<WordModel> words) {
    _cards = [...words]..shuffle();
    _currentIndex = 0;
    _isFlipped = false;
    _knownCards = {};
    _unknownCards = {};
    _sessionComplete = false;
    notifyListeners();
  }

  void flip() {
    _isFlipped = !_isFlipped;
    notifyListeners();
  }

  Future<void> markKnown() async {
    if (currentCard == null) return;
    _knownCards.add(currentCard!.id);
    await _progressRepo.markWordLearned(
      currentCard!.id,
      language: currentCard!.languageCode,
    );
    _advance();
  }

  void markUnknown() {
    if (currentCard == null) return;
    _unknownCards.add(currentCard!.id);
    _advance();
  }

  void _advance() {
    if (_currentIndex < _cards.length - 1) {
      _currentIndex++;
      _isFlipped = false;
    } else {
      _sessionComplete = true;
    }
    notifyListeners();
  }

  void restart() {
    _cards.shuffle();
    _currentIndex = 0;
    _isFlipped = false;
    _knownCards = {};
    _unknownCards = {};
    _sessionComplete = false;
    notifyListeners();
  }
}