// ignore_for_file: deprecated_member_use, unused_field
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/language_models.dart';
import '../../providers/flashcard_provider.dart';
import '../../widgets/glass_card.dart';
import '../../../core/theme/app_theme.dart';

import '../../widgets/custom_button.dart';

class FlashcardScreen extends StatefulWidget {
  final List<WordModel> words;
  final String title;

  const FlashcardScreen({super.key, required this.words, required this.title});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _flipController;
  late Animation<double> _frontAnimation;
  late Animation<double> _backAnimation;
  bool _showFront = true;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _frontAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: const Interval(0, 0.5)),
    );
    _backAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: const Interval(0.5, 1.0)),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FlashcardProvider>().loadCards(widget.words);
    });
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _flip() {
    if (_flipController.isAnimating) return;
    _showFront = !_showFront;
    if (_flipController.value == 0) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
    context.read<FlashcardProvider>().flip();
  }

  void _resetFlip() {
    _showFront = true;
    _flipController.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FlashcardProvider>(
      builder: (context, vm, _) {
        if (vm.sessionComplete) return _buildSessionComplete(context, vm);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close_rounded, color: AppColors.textPrimary),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(widget.title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    '${vm.currentIndex + 1}/${vm.cards.length}',
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: vm.progress,
                    backgroundColor: AppColors.surfaceLight,
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                    minHeight: 6,
                  ),
                ),
              ),
              // Stats row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _statBadge('${vm.knownCount}', 'Known', AppColors.accentGreen, Icons.check_rounded),
                    _statBadge('${vm.remainingCount}', 'Remaining', AppColors.primary, Icons.layers_rounded),
                    _statBadge('${vm.unknownCount}', 'Review', AppColors.accent, Icons.refresh_rounded),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Flip hint
              const Text(
                'Tap card to flip',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 16),
              // Flashcard
              Expanded(
                child: GestureDetector(
                  onTap: _flip,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _buildFlipCard(vm),
                  ),
                ),
              ),
              _buildActionButtons(context, vm),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFlipCard(FlashcardProvider vm) {
    if (vm.currentCard == null) return const SizedBox();
    final card = vm.currentCard!;

    return AnimatedBuilder(
      animation: _flipController,
      builder: (context, child) {
        final isFront = _flipController.value < 0.5;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY((_flipController.value) * 3.14159),
          child: isFront ? _buildFrontFace(card) : _buildBackFace(card),
        );
      },
    );
  }

  Widget _buildFrontFace(WordModel card) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surface, AppColors.surfaceAccent],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.15),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              card.languageCode.toUpperCase(),
              style: const TextStyle(
                color: AppColors.primaryLight,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            card.word,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 52,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.volume_up_rounded, color: AppColors.primaryLight, size: 18),
                const SizedBox(width: 8),
                Text(
                  card.pronunciation,
                  style: const TextStyle(
                    color: AppColors.primaryLight,
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.touch_app_rounded, color: AppColors.textMuted, size: 16),
              SizedBox(width: 6),
              Text('Tap to reveal', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBackFace(WordModel card) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..rotateY(3.14159),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E3A5F), AppColors.surface],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.accentGreen.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: AppColors.accentGreen.withOpacity(0.15),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Translation', style: TextStyle(color: AppColors.textMuted, fontSize: 13, letterSpacing: 1)),
            const SizedBox(height: 20),
            Text(
              card.translation,
              style: const TextStyle(
                color: AppColors.accentGreen,
                fontSize: 40,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const Divider(color: AppColors.surfaceLight),
                  const SizedBox(height: 16),
                  Text(
                    card.exampleSentence,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    card.exampleTranslation,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, FlashcardProvider vm) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  vm.markUnknown();
                  _resetFlip();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.accent.withOpacity(0.4)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.close_rounded, color: AppColors.accent),
                      SizedBox(width: 8),
                      Text('Review Again', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  vm.markKnown();
                  _resetFlip();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.accentGreen.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.accentGreen.withOpacity(0.4)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_rounded, color: AppColors.accentGreen),
                      SizedBox(width: 8),
                      Text('Got It!', style: TextStyle(color: AppColors.accentGreen, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionComplete(BuildContext context, FlashcardProvider vm) {
    final pct = vm.cards.isEmpty ? 0 : (vm.knownCount / vm.cards.length * 100).round();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🃏', style: TextStyle(fontSize: 72)),
              const SizedBox(height: 24),
              const Text('Session Complete!', style: TextStyle(color: AppColors.textPrimary, fontSize: 30, fontWeight: FontWeight.w800)),
              const SizedBox(height: 24),
              GlassCard(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _completionStat('${vm.knownCount}', 'Known', '✅'),
                        _completionStat('${vm.unknownCount}', 'Review', '🔄'),
                        _completionStat('$pct%', 'Score', '🎯'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              if (vm.unknownCount > 0)
                GradientButton(
                  text: 'Review Unknown Cards',
                  icon: Icons.refresh_rounded,
                  width: double.infinity,
                  onTap: vm.restart,
                  colors: [AppColors.accent, AppColors.accentPurple],
                ),
              const SizedBox(height: 12),
              GradientButton(
                text: 'Back to Lessons',
                icon: Icons.home_rounded,
                width: double.infinity,
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _completionStat(String value, String label, String emoji) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 28)),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800)),
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
      ],
    );
  }

  Widget _statBadge(String value, String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 15)),
              Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }
}