// lib/presentation/views/quiz/quiz_screen.dart
// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/language_models.dart';
import '../../providers/quiz_provider.dart';
import '../../widgets/glass_card.dart';
import '../../../core/theme/app_theme.dart';

import '../../widgets/custom_button.dart';

class QuizScreen extends StatefulWidget {
  final List<QuizQuestion> questions;
  final String lessonTitle;

  const QuizScreen({super.key, required this.questions, required this.lessonTitle});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  Timer? _timer;
  int _timeLeft = 15;
  late AnimationController _shakeController;
  late AnimationController _pulseController;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 500),
    );
    _pulseController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 200),
    );
    _shakeAnim = Tween<double>(begin: 0, end: 8).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuizProvider>().loadQuiz(widget.questions);
      _startTimer();
    });
  }

  void _startTimer() {
    _timer?.cancel();
    _timeLeft = 15;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() => _timeLeft--);
      if (_timeLeft <= 0) {
        t.cancel();
        final vm = context.read<QuizProvider>();
        if (vm.state == QuizState.active) {
          vm.selectAnswer('');
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shakeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QuizProvider>(
      builder: (context, vm, _) {
        if (vm.state == QuizState.completed && vm.result != null) {
          return _buildResultScreen(context, vm.result!);
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close_rounded, color: AppColors.textPrimary),
              onPressed: () {
                _timer?.cancel();
                Navigator.pop(context);
              },
            ),
            title: Text(
              widget.lessonTitle,
              style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ),
          body: Column(
            children: [
              _buildHeader(vm),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      _buildQuestion(vm),
                      const SizedBox(height: 24),
                      _buildOptions(vm),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              if (vm.state == QuizState.answered) _buildNextButton(context, vm),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(QuizProvider vm) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Question ${vm.currentQuestionIndex + 1}/${vm.questions.length}',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
              _buildTimer(),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: vm.progress,
              backgroundColor: AppColors.surfaceLight,
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimer() {
    final isLow = _timeLeft <= 5;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isLow ? AppColors.error.withOpacity(0.15) : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isLow ? AppColors.error.withOpacity(0.5) : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.timer_outlined, color: isLow ? AppColors.error : AppColors.textMuted, size: 16),
          const SizedBox(width: 4),
          Text(
            '$_timeLeft s',
            style: TextStyle(
              color: isLow ? AppColors.error : AppColors.textMuted,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestion(QuizProvider vm) {
    if (vm.currentQuestion == null) return const SizedBox();
    final q = vm.currentQuestion!;

    return AnimatedBuilder(
      animation: _shakeAnim,
      builder: (context, child) => Transform.translate(
        offset: Offset(_shakeAnim.value * ((_shakeAnim.value % 2 == 0) ? 1 : -1), 0),
        child: child,
      ),
      child: GlassCard(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            if (q.relatedWord != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  q.relatedWord!.category.toUpperCase(),
                  style: const TextStyle(color: AppColors.primaryLight, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.5),
                ),
              ),
            const SizedBox(height: 20),
            Text(
              q.question,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            if (q.relatedWord != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.volume_up_rounded, color: AppColors.primaryLight, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      '[${q.relatedWord!.pronunciation}]',
                      style: const TextStyle(color: AppColors.primaryLight, fontSize: 14, fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOptions(QuizProvider vm) {
    if (vm.currentQuestion == null) return const SizedBox();
    final options = vm.currentQuestion!.options;

    return Column(
      children: options.asMap().entries.map((entry) {
        final option = entry.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildOptionTile(vm, option, entry.key),
        );
      }).toList(),
    );
  }

  Widget _buildOptionTile(QuizProvider vm, String option, int index) {
    final letters = ['A', 'B', 'C', 'D'];
    final isSelected = vm.isSelected(option);
    final answered = vm.state == QuizState.answered;
    final isCorrect = vm.currentQuestion?.correctAnswer == option;

    Color borderColor = Colors.white.withOpacity(0.07);
    Color bgColor = AppColors.surface;
    Color textColor = AppColors.textPrimary;
    Color letterColor = AppColors.textMuted;
    Color letterBg = AppColors.surfaceLight;

    if (answered) {
      if (isCorrect) {
        borderColor = AppColors.accentGreen;
        bgColor = AppColors.accentGreen.withOpacity(0.12);
        textColor = AppColors.accentGreen;
        letterColor = Colors.white;
        letterBg = AppColors.accentGreen;
      } else if (isSelected && !isCorrect) {
        borderColor = AppColors.error;
        bgColor = AppColors.error.withOpacity(0.12);
        textColor = AppColors.error;
        letterColor = Colors.white;
        letterBg = AppColors.error;
      }
    } else if (isSelected) {
      borderColor = AppColors.primary;
      bgColor = AppColors.primary.withOpacity(0.12);
      textColor = AppColors.primaryLight;
      letterColor = Colors.white;
      letterBg = AppColors.primary;
    }

    return GestureDetector(
      onTap: () {
        if (vm.state != QuizState.active) return;
        vm.selectAnswer(option);
        _timer?.cancel();
        if (!vm.isCorrect(option)) {
          _shakeController.forward(from: 0);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: letterBg, borderRadius: BorderRadius.circular(8)),
              child: Center(
                child: answered && isCorrect
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                    : answered && isSelected && !isCorrect
                    ? const Icon(Icons.close_rounded, color: Colors.white, size: 18)
                    : Text(
                  letters[index % 4],
                  style: TextStyle(color: letterColor, fontWeight: FontWeight.w800, fontSize: 14),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                option,
                style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNextButton(BuildContext context, QuizProvider vm) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: GradientButton(
          text: vm.currentQuestionIndex < vm.questions.length - 1 ? 'Next Question' : 'See Results',
          icon: Icons.arrow_forward_rounded,
          width: double.infinity,
          onTap: () {
            vm.nextQuestion();
            if (vm.state == QuizState.active) {
              _startTimer();
            }
          },
        ),
      ),
    );
  }

  Widget _buildResultScreen(BuildContext context, QuizResult result) {
    final pct = result.accuracy;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Text(
                result.isPerfect ? '🏆' : pct >= 70 ? '🎉' : '📖',
                style: const TextStyle(fontSize: 72),
              ),
              const SizedBox(height: 16),
              Text(
                result.isPerfect ? 'Perfect Score!' : pct >= 70 ? 'Well Done!' : 'Keep Practicing!',
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 30, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                '${result.correctAnswers}/${result.totalQuestions} correct answers',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 16),
              ),
              const SizedBox(height: 32),
              GlassCard(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _resultStat('${pct.round()}%', 'Accuracy', pct >= 70 ? AppColors.accentGreen : AppColors.accent),
                        _resultStat('+${result.xpEarned}', 'XP Earned', AppColors.accentGold),
                        _resultStat(
                          '${result.timeTaken.inMinutes}:${(result.timeTaken.inSeconds % 60).toString().padLeft(2, '0')}',
                          'Time',
                          AppColors.primaryLight,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: result.accuracy / 100,
                        backgroundColor: AppColors.surfaceLight,
                        valueColor: AlwaysStoppedAnimation(
                          pct >= 70 ? AppColors.accentGreen : AppColors.accent,
                        ),
                        minHeight: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              GradientButton(
                text: 'Continue Learning',
                icon: Icons.home_rounded,
                width: double.infinity,
                onTap: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  context.read<QuizProvider>().loadQuiz(widget.questions);
                  _startTimer();
                },
                child: const Text('Try Again', style: TextStyle(color: AppColors.primaryLight, fontSize: 15)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultStat(String value, String label, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w800)),
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
      ],
    );
  }
}