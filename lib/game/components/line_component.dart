import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../beat_the_line_game.dart';

class LineComponent extends PositionComponent with HasGameReference<BeatTheLineGame> {
  LineComponent({
    required this.gapFraction,
    required this.oscillationSpeed,
  });

  double gapFraction;
  double oscillationSpeed;

  late double _gapStartLocal; // gap start in local coords
  late double _gapEndLocal;   // gap end in local coords
  late double _centerY;
  late double _amplitude;
  double _elapsed = 0;
  double _driftElapsed = 0; // never resets — smooth continuous drift
  double _opacity = 1.0;

  double _driftAmplitude = 0.0;
  final double _driftSpeed = 1.3;

  Color lineColor = const Color(0xFFFFFFFF);
  Color glowColor = const Color(0xFF4488FF);

  final Paint _linePaint = Paint()..style = PaintingStyle.fill;
  final Paint _glowPaint = Paint()
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);

  void applySkin(Color newLineColor, Color newGlowColor) {
    lineColor = newLineColor;
    glowColor = newGlowColor;
  }

  /// Screen-space gap bounds (used by collision detection)
  double get gapStartX => (_gapStartLocal + position.x).clamp(0.0, game.size.x);
  double get gapEndX => (_gapEndLocal + position.x).clamp(0.0, game.size.x);
  double get currentY => position.y;
  double get opacity => _opacity;
  set opacity(double v) => _opacity = v.clamp(0.0, 1.0);

  @override
  void onMount() {
    super.onMount();
    _centerY = game.size.y * 0.50;
    _amplitude = game.size.y * 0.35;
    _randomizeGap(game.size.x);
    position.y = _centerY;
  }

  void _randomizeGap(double screenWidth) {
    final gapWidth = screenWidth * gapFraction;
    final rng = Random();
    final minX = screenWidth * 0.12;
    final maxX = screenWidth * 0.88 - gapWidth;
    _gapStartLocal = minX + rng.nextDouble() * (maxX - minX);
    _gapEndLocal = _gapStartLocal + gapWidth;
  }

  void reconfigure({
    required double newGapFraction,
    required double newSpeed,
    double driftAmplitude = 0.0,
  }) {
    gapFraction = newGapFraction;
    oscillationSpeed = newSpeed;
    _driftAmplitude = driftAmplitude;
    _randomizeGap(game.size.x);
    _elapsed = 0;
    // _driftElapsed is NOT reset — keeps drift smooth across lines
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    _driftElapsed += dt;

    // Vertical bounce (sine easing)
    position.y = _centerY + sin(_elapsed * oscillationSpeed) * _amplitude;

    // Horizontal drift — moves the ENTIRE line left/right
    if (_driftAmplitude > 0) {
      position.x = sin(_driftElapsed * _driftSpeed) * _driftAmplitude;
    } else {
      position.x = 0;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final sw = game.size.x;
    const h = 3.0;
    final overshoot = _driftAmplitude + 30; // extra coverage

    _linePaint.color = lineColor.withValues(alpha: _opacity);

    // Local coords: canvas origin is at (position.x, position.y) on screen
    // Screen left edge = local x = -position.x
    // Screen right edge = local x = sw - position.x
    final localLeft = -position.x - overshoot;
    final localRight = sw - position.x + overshoot;

    // Left segment: left edge → gap start
    canvas.drawRect(
      Rect.fromLTWH(localLeft, -h / 2, _gapStartLocal - localLeft, h),
      _linePaint,
    );

    // Right segment: gap end → right edge
    canvas.drawRect(
      Rect.fromLTWH(_gapEndLocal, -h / 2, localRight - _gapEndLocal, h),
      _linePaint,
    );

    // Gap glow
    if (_opacity > 0.5) {
      _glowPaint.color = glowColor.withValues(alpha: _opacity * 0.5);
      canvas.drawRect(
        Rect.fromLTWH(_gapStartLocal - 2, -h, 5, h * 2),
        _glowPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(_gapEndLocal - 2, -h, 5, h * 2),
        _glowPaint,
      );
    }
  }
}
