import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../data/score_repository.dart';
import '../providers/game_providers.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../widgets/coin_icon.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _lineController;
  int _streak = 0;

  @override
  void initState() {
    super.initState();
    final repo = ScoreRepository();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(highScoreProvider.notifier).state = repo.getHighScore();
      ref.read(coinsProvider.notifier).state = repo.getCoins();
      setState(() => _streak = repo.getStreak());
    });

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _lineController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    AudioService().init();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _lineController.dispose();
    super.dispose();
  }

  void _startGame() {
    HapticService().selectionClick();
    ref.read(gamePhaseProvider.notifier).state = GamePhase.playing;
    ref.read(currentScoreProvider.notifier).state = 0;
  }

  void _showSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141418),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _SettingsPanel(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final highScore = ref.watch(highScoreProvider);
    final coins = ref.watch(coinsProvider);
    final screenSize = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: _startGame,
      onVerticalDragEnd: (d) {
        if (d.velocity.pixelsPerSecond.dy < -200) _showSettings();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0A0F),
        body: Stack(
          children: [
            // Background demo line
            AnimatedBuilder(
              animation: _lineController,
              builder: (context, _) => CustomPaint(
                size: screenSize,
                painter: _DemoLinePainter(
                  progress: _lineController.value,
                  screenSize: screenSize,
                ),
              ),
            ),

            // Main content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Title
                  const Text(
                    'BEAT THE LINE',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 4.0,
                      height: 1.1,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .slideY(begin: -0.3, end: 0, duration: 600.ms),

                  const SizedBox(height: 20),

                  // Best score
                  Text(
                    'BEST: $highScore',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.7),
                      letterSpacing: 2.0,
                    ),
                  ).animate().fadeIn(delay: 150.ms, duration: 500.ms),

                  const SizedBox(height: 16),

                  // Coins & Streak row
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Coins chip
                      _StatChip(
                        icon: const CoinIcon(size: 18),
                        value: '$coins',
                        label: 'COINS',
                      ),
                      const SizedBox(width: 12),
                      // Streak chip
                      _StatChip(
                        icon: Text(
                          '🔥',
                          style: const TextStyle(fontSize: 16),
                        ),
                        value: '$_streak',
                        label: 'STREAK',
                      ),
                    ],
                  ).animate().fadeIn(delay: 250.ms, duration: 500.ms),

                  const SizedBox(height: 48),

                  // TAP TO PLAY — pulsing
                  FadeTransition(
                    opacity: Tween<double>(begin: 0.4, end: 1.0)
                        .animate(_pulseController),
                    child: const Text(
                      'TAP TO PLAY',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        letterSpacing: 3.0,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Shop button
                  GestureDetector(
                    onTap: () {
                      HapticService().selectionClick();
                      ref.read(gamePhaseProvider.notifier).state = GamePhase.shop;
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFB800).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFFFB800).withValues(alpha: 0.4)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.storefront_rounded, color: Color(0xFFFFB800), size: 20),
                          SizedBox(width: 8),
                          Text(
                            'SHOP',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFFFB800),
                              letterSpacing: 2.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(delay: 400.ms, duration: 500.ms),
                ],
              ),
            ),

            // Swipe-up hint
            Positioned(
              bottom: 24,
              left: 0,
              right: 0,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.keyboard_arrow_up_rounded,
                        color: Colors.white.withValues(alpha: 0.2), size: 24),
                    Text(
                      'SETTINGS',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.white.withValues(alpha: 0.2),
                        letterSpacing: 2.0,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 1000.ms, duration: 800.ms),
            ),
          ],
        ),
      ),
    );
  }
}

/// Coin/streak stat chip for home screen
class _StatChip extends StatelessWidget {
  final Widget icon;
  final String value;
  final String label;
  const _StatChip({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 7),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  color: Colors.white.withValues(alpha: 0.4),
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Demo line painter for background
class _DemoLinePainter extends CustomPainter {
  final double progress;
  final Size screenSize;
  _DemoLinePainter({required this.progress, required this.screenSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..style = PaintingStyle.fill;
    final glowPaint = Paint()
      ..color = const Color(0xFF4488FF).withValues(alpha: 0.06)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);

    final y = size.height * 0.55 + sin(progress * 2 * pi) * size.height * 0.2;
    const lineH = 3.0;
    final gapW = size.width * 0.35;
    final gapStart = size.width * 0.325;
    final gapEnd = gapStart + gapW;

    canvas.drawRect(Rect.fromLTWH(0, y - lineH / 2, gapStart, lineH), paint);
    canvas.drawRect(Rect.fromLTWH(gapEnd, y - lineH / 2, size.width - gapEnd, lineH), paint);
    canvas.drawCircle(Offset(gapStart, y), 4, glowPaint);
    canvas.drawCircle(Offset(gapEnd, y), 4, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _DemoLinePainter old) => old.progress != progress;
}

// Settings panel
class _SettingsPanel extends ConsumerWidget {
  const _SettingsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final soundEnabled = ref.watch(soundEnabledProvider);
    final hapticsEnabled = ref.watch(hapticsEnabledProvider);
    final coins = ref.watch(coinsProvider);
    final streak = ScoreRepository().getStreak();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('SETTINGS',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                  color: Colors.white, letterSpacing: 3.0)),
          const SizedBox(height: 24),
          _SettingRow(
            label: 'Sound',
            value: soundEnabled,
            onChanged: (v) {
              ref.read(soundEnabledProvider.notifier).state = v;
              AudioService().enabled = v;
            },
          ),
          const SizedBox(height: 16),
          _SettingRow(
            label: 'Haptic Feedback',
            value: hapticsEnabled,
            onChanged: (v) {
              ref.read(hapticsEnabledProvider.notifier).state = v;
              HapticService().enabled = v;
            },
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _InfoChip(icon: const CoinIcon(size: 16), label: 'COINS', value: '$coins'),
              const SizedBox(width: 12),
              _InfoChip(
                icon: const Text('🔥', style: TextStyle(fontSize: 14)),
                label: 'STREAK',
                value: '$streak days',
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.label, required this.value, required this.onChanged});
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.8))),
        GestureDetector(
          onTap: () => onChanged(!value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 52, height: 30,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: value ? const Color(0xFF4488FF) : Colors.white.withValues(alpha: 0.15),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: Container(
                  width: 24, height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 2))],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label, required this.value});
  final Widget icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.4), letterSpacing: 1.5)),
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }
}
