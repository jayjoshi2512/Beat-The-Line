import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/score_repository.dart';
import '../game/beat_the_line_game.dart';
import '../providers/game_providers.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../widgets/coin_icon.dart';
import 'game_over_screen.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  late BeatTheLineGame _game;
  bool _showGameOver = false;
  bool _showRedFlash = false;
  bool _showPulse = false;
  bool _isNewBest = false;
  int _finalScore = 0;
  int _displayScore = 0;
  int _scoreAnimKey = 0;

  @override
  void initState() {
    super.initState();
    _game = BeatTheLineGame(
      onScoreChanged: _onScoreChanged,
      onGameOver: _onGameOver,
      onPulse: _onPulse,
      onRedFlash: _onRedFlash,
      onTimerTick: _onTimerTick,
      equippedBallId: ref.read(equippedBallProvider),
      equippedLineId: ref.read(equippedLineProvider),
      equippedGlowId: ref.read(equippedGlowProvider),
    );
    _game.startNewGame();
  }

  void _onScoreChanged(int score) {
    if (!mounted) return;
    setState(() {
      _displayScore = score;
      _scoreAnimKey++;
    });
    ref.read(currentScoreProvider.notifier).state = score;
    ref.read(coinsProvider.notifier).state++;
  }

  // Timer ticks are rendered in Flame background — just ignore in Flutter
  void _onTimerTick(int seconds, double fraction) {}

  void _onGameOver(int finalScore) async {
    if (!mounted) return;
    _finalScore = finalScore;
    final repo = ScoreRepository();
    _isNewBest = await repo.saveScore(finalScore);

    if (_isNewBest) {
      AudioService().playNewBest();
      HapticService().newBestFeedback();
      ref.read(highScoreProvider.notifier).state = finalScore;
    }

    await repo.setCoins(ref.read(coinsProvider));
    ref.read(gamePhaseProvider.notifier).state = GamePhase.dead;
    if (mounted) setState(() => _showGameOver = true);
  }

  void _onPulse() {
    if (!mounted) return;
    setState(() => _showPulse = true);
    Future.delayed(const Duration(milliseconds: 80), () {
      if (mounted) setState(() => _showPulse = false);
    });
  }

  void _onRedFlash() {
    if (!mounted) return;
    setState(() => _showRedFlash = true);
    Future.delayed(const Duration(milliseconds: 33), () {
      if (mounted) setState(() => _showRedFlash = false);
    });
  }

  void _playAgain() {
    setState(() {
      _showGameOver = false;
      _showRedFlash = false;
      _showPulse = false;
      _displayScore = 0;
      _scoreAnimKey = 0;
    });
    ref.read(currentScoreProvider.notifier).state = 0;
    ref.read(gamePhaseProvider.notifier).state = GamePhase.playing;
    _game.startNewGame();
  }

  void _goHome() {
    ref.read(gamePhaseProvider.notifier).state = GamePhase.home;
  }

  @override
  Widget build(BuildContext context) {
    final highScore = ref.watch(highScoreProvider);
    final coins = ref.watch(coinsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: Stack(
        children: [
          GameWidget(game: _game),

          // HUD — just best, coins, and score (timer is in Flame bg)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left: best + coins
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BEST $highScore',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.5),
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const CoinIcon(size: 15),
                          const SizedBox(width: 4),
                          Text(
                            '$coins',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFFFB800),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Right: score
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 150),
                    transitionBuilder: (child, anim) => ScaleTransition(
                      scale: Tween<double>(begin: 1.4, end: 1.0).animate(
                        CurvedAnimation(parent: anim, curve: Curves.easeOut),
                      ),
                      child: child,
                    ),
                    child: Text(
                      '$_displayScore',
                      key: ValueKey<int>(_scoreAnimKey),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_showPulse)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(color: Colors.white.withValues(alpha: 0.05)),
              ),
            ),

          if (_showRedFlash)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(color: const Color(0xFFFF0000).withValues(alpha: 0.3)),
              ),
            ),

          if (_showGameOver)
            GameOverScreen(
              score: _finalScore,
              bestScore: highScore,
              isNewBest: _isNewBest,
              onPlayAgain: _playAgain,
              onHome: _goHome,
            ),

          if (!_showGameOver && _displayScore == 0)
            Positioned(
              bottom: 120,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'TAP TO DROP',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.4),
                    letterSpacing: 2.0,
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .fadeIn(duration: 800.ms)
                    .then()
                    .fadeOut(duration: 800.ms),
              ),
            ),
        ],
      ),
    );
  }
}
