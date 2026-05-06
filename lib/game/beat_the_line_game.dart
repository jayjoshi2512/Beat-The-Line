import 'dart:math';
import 'dart:ui';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/painting.dart' show TextPainter, TextSpan, TextStyle, FontWeight;

import 'components/ball_component.dart';
import 'components/line_component.dart';
import 'managers/collision_manager.dart';
import 'managers/difficulty_manager.dart';
import '../data/cosmetics_data.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';

typedef ScoreCallback = void Function(int score);
typedef GameOverCallback = void Function(int finalScore);
typedef VoidCb = void Function();
typedef TimerCallback = void Function(int seconds, double fraction);

class BeatTheLineGame extends FlameGame with TapCallbacks {
  BeatTheLineGame({
    this.onScoreChanged,
    this.onGameOver,
    this.onPulse,
    this.onRedFlash,
    this.onTimerTick,
    required this.equippedBallId,
    required this.equippedLineId,
    required this.equippedGlowId,
  });

  final ScoreCallback? onScoreChanged;
  final GameOverCallback? onGameOver;
  final VoidCb? onPulse;
  final VoidCb? onRedFlash;
  final TimerCallback? onTimerTick;
  final String equippedBallId;
  final String equippedLineId;
  final String equippedGlowId;

  BallComponent? _ball;
  LineComponent? _line;
  final CollisionManager _collisionManager = CollisionManager();
  final AudioService _audio = AudioService();
  final HapticService _haptic = HapticService();
  final Random _rng = Random();

  int _score = 0;
  bool _gameStarted = false;
  bool _isDead = false;
  bool _loaded = false;
  int _consecutiveCleanPasses = 0;
  bool _pendingReset = false;

  // Timer
  double _lineTimer = 20.0;
  double _lineTimerMax = 20.0;
  int _lastTimerSec = -1;

  // Zone state
  double _safeZoneFraction = 0.88;
  double _zoneBoundaryY = 0;
  bool _greenOnTop = true; // randomized per line

  // Pre-allocated paints
  final Paint _greenPaint = Paint()..color = const Color(0x0C22CC44);
  final Paint _redPaint = Paint()..color = const Color(0x12DD3333);
  final Paint _zoneDivider = Paint()
    ..color = const Color(0x20FFFFFF)
    ..strokeWidth = 1.5;
  final Paint _timerPaint = Paint();

  @override
  Color backgroundColor() => const Color(0xFF0A0A0F);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _audio.init();

    _ball = BallComponent();
    final ballSkin = findSkin(equippedBallId);
    _ball!.applySkin(ballSkin.primaryColor, ballSkin.secondaryColor, ballSkin.trailColor, ballSkin.hasGradient);
    add(_ball!);

    _line = LineComponent(
      gapFraction: DifficultyManager.getGapFraction(0),
      oscillationSpeed: DifficultyManager.getLineSpeed(0),
    );
    final lineSkin = findSkin(equippedLineId);
    final glowSkin = findSkin(equippedGlowId);
    _line!.applySkin(lineSkin.primaryColor, glowSkin.primaryColor);
    add(_line!);

    _loaded = true;
    _zoneBoundaryY = size.y * _safeZoneFraction;

    if (_pendingReset) {
      _pendingReset = false;
      _applyReset();
    }
  }

  @override
  void render(Canvas canvas) {
    // 1. Draw zone backgrounds
    if (_safeZoneFraction < 1.0) {
      final greenY = _greenOnTop ? 0.0 : _zoneBoundaryY;
      final greenH = _greenOnTop ? _zoneBoundaryY : (size.y - _zoneBoundaryY);
      final redY = _greenOnTop ? _zoneBoundaryY : 0.0;
      final redH = _greenOnTop ? (size.y - _zoneBoundaryY) : _zoneBoundaryY;

      canvas.drawRect(Rect.fromLTWH(0, greenY, size.x, greenH), _greenPaint);
      canvas.drawRect(Rect.fromLTWH(0, redY, size.x, redH), _redPaint);
      canvas.drawLine(
        Offset(0, _zoneBoundaryY),
        Offset(size.x, _zoneBoundaryY),
        _zoneDivider,
      );
    }

    // 2. Draw big background timer number
    if (_gameStarted && !_isDead) {
      final secs = _lineTimer.ceil().clamp(0, 99);
      final frac = (_lineTimer / _lineTimerMax).clamp(0.0, 1.0);

      // Color: green > 60%, orange 30-60%, red < 30%
      Color timerColor;
      if (frac > 0.6) {
        timerColor = const Color(0xFF44DD66);
      } else if (frac > 0.3) {
        timerColor = const Color(0xFFFFAA22);
      } else {
        timerColor = const Color(0xFFFF4444);
      }

      _timerPaint.color = timerColor.withValues(alpha: 0.06);

      final tp = TextPainter(
        text: TextSpan(
          text: '$secs',
          style: TextStyle(
            fontSize: size.y * 0.45,
            fontWeight: FontWeight.w900,
            color: timerColor.withValues(alpha: 0.06),
            height: 1.0,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset((size.x - tp.width) / 2, (size.y - tp.height) / 2),
      );
    }

    // 3. Render game components on top
    super.render(canvas);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_isDead || !_loaded) return;
    if (!_gameStarted) _gameStarted = true;
    if (!_ball!.isFalling) {
      _ball!.dropFrom(event.localPosition.x);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!_loaded || !_gameStarted || _isDead) return;

    final ball = _ball!;
    final line = _line!;

    // Update zone
    _safeZoneFraction = DifficultyManager.getSafeZoneFraction(_score);
    _zoneBoundaryY = _greenOnTop
        ? size.y * _safeZoneFraction
        : size.y * (1.0 - _safeZoneFraction);

    // Countdown timer
    _lineTimer -= dt;
    final sec = _lineTimer.ceil().clamp(0, 99);
    if (sec != _lastTimerSec) {
      _lastTimerSec = sec;
      onTimerTick?.call(sec, (_lineTimer / _lineTimerMax).clamp(0.0, 1.0));
    }
    if (_lineTimer <= 0) {
      _onHit();
      return;
    }

    // Collision
    final result = _collisionManager.checkCollision(
      ballCenterX: ball.centerX,
      ballCenterY: ball.centerY,
      ballPrevY: ball.prevY,
      isBallFalling: ball.isFalling,
      lineCurrentY: line.currentY,
      gapStartX: line.gapStartX,
      gapEndX: line.gapEndX,
      ballRadius: ball.radius,
    );

    switch (result) {
      case CollisionResult.pass:
        if (_isLineInSafeZone(line.currentY)) {
          _onPass();
        } else {
          _onHit(); // passed through gap but in red zone
        }
        break;
      case CollisionResult.hit:
        _onHit();
        break;
      case CollisionResult.none:
        break;
    }

    if (ball.centerY > size.y + 50) {
      _resetBallForNextLine();
    }
  }

  bool _isLineInSafeZone(double lineY) {
    if (_greenOnTop) {
      return lineY <= size.y * _safeZoneFraction;
    } else {
      return lineY >= size.y * (1.0 - _safeZoneFraction);
    }
  }

  void _onPass() {
    _score++;
    _audio.playPass();
    _haptic.lightImpact();

    final maxR = DifficultyManager.getMaxBallRadius(_score, size.x);
    _ball!.growRadius(0.8, maxR);

    // Combo
    final gc = (_line!.gapStartX + _line!.gapEndX) / 2;
    final dist = (_ball!.centerX - gc).abs();
    final gw = _line!.gapEndX - _line!.gapStartX;
    if (dist < gw * 0.2) {
      _consecutiveCleanPasses++;
      if (_consecutiveCleanPasses >= 5 && _consecutiveCleanPasses % 5 == 0) {
        _audio.playCombo();
      }
    } else {
      _consecutiveCleanPasses = 0;
    }

    onScoreChanged?.call(_score);
    onPulse?.call();

    // Randomize zone placement for next line
    _greenOnTop = _rng.nextBool();

    // Reconfigure line
    final drift = DifficultyManager.getDriftAmplitude(_score, size.x);
    _line!.reconfigure(
      newGapFraction: DifficultyManager.getGapFraction(_score),
      newSpeed: DifficultyManager.getLineSpeed(_score),
      driftAmplitude: drift,
    );
    _ball!.capRadius(DifficultyManager.getMaxBallRadius(_score, size.x));
    _collisionManager.onNewLine();

    // Reset timer
    _lineTimerMax = DifficultyManager.getLineTimerDuration(_score);
    _lineTimer = _lineTimerMax;
    _lastTimerSec = -1;
    onTimerTick?.call(_lineTimer.ceil(), 1.0);

    _resetBallForNextLine();
  }

  void _resetBallForNextLine() {
    _ball!.reset();
  }

  void _onHit() {
    _isDead = true;
    _audio.playDeath();
    _haptic.heavyImpact();
    _ball!.playSplat();
    onRedFlash?.call();
    pauseEngine();
    Future.delayed(const Duration(milliseconds: 300), () {
      onGameOver?.call(_score);
    });
  }

  void _applyReset() {
    _ball!.resetFull();
    _collisionManager.reset();
    _line!.reconfigure(
      newGapFraction: DifficultyManager.getGapFraction(0),
      newSpeed: DifficultyManager.getLineSpeed(0),
      driftAmplitude: 0,
    );
  }

  void resetGame() {
    _score = 0;
    _gameStarted = false;
    _isDead = false;
    _consecutiveCleanPasses = 0;
    _safeZoneFraction = 0.88;
    _greenOnTop = _rng.nextBool();
    _lineTimerMax = DifficultyManager.getLineTimerDuration(0);
    _lineTimer = _lineTimerMax;
    _lastTimerSec = -1;

    if (_loaded) {
      _zoneBoundaryY = _greenOnTop
          ? size.y * _safeZoneFraction
          : size.y * (1.0 - _safeZoneFraction);
      _applyReset();
      resumeEngine();
    } else {
      _pendingReset = true;
    }
  }

  void startNewGame() => resetGame();
}
