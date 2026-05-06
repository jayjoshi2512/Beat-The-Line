import 'dart:ui';

import 'package:flame/components.dart';

import '../beat_the_line_game.dart';

class BallComponent extends PositionComponent with HasGameReference<BeatTheLineGame> {
  static const double initialRadius = 5.0;
  static const int maxTrailLength = 8;
  static const double gravity = 980.0;

  double _radius = initialRadius;
  double _velocityY = 0;
  bool _falling = false;
  double _prevY = 0;

  // Skin colors (set by game)
  Color ballColor = const Color(0xFFFFFFFF);
  Color? ballSecondaryColor;
  Color trailColor = const Color(0x4DFFFFFF);
  bool useGradient = false;

  final List<Vector2> _trail = [];
  final Paint _ballPaint = Paint();
  final Paint _trailPaint = Paint();

  bool get isFalling => _falling;
  double get centerX => position.x;
  double get centerY => position.y;
  double get prevY => _prevY;
  double get radius => _radius;

  double _squishScaleX = 1.0;
  double _squishScaleY = 1.0;
  double _squishTimer = -1;

  @override
  void onMount() {
    super.onMount();
    resetFull();
  }

  void applySkin(Color primary, Color? secondary, Color trail, bool gradient) {
    ballColor = primary;
    ballSecondaryColor = secondary;
    trailColor = trail;
    useGradient = gradient;
  }

  void growRadius(double amount, double maxRadius) {
    _radius = (_radius + amount).clamp(initialRadius, maxRadius);
  }

  void capRadius(double maxRadius) {
    if (_radius > maxRadius) _radius = maxRadius;
  }

  void dropFrom(double tapX) {
    final screenWidth = game.size.x;
    position.x = tapX.clamp(_radius, screenWidth - _radius);
    position.y = 40;
    _velocityY = 0;
    _falling = true;
    _prevY = position.y;
    _trail.clear();
  }

  void reset() {
    final screenWidth = game.size.x;
    position = Vector2(screenWidth / 2, 40);
    _velocityY = 0;
    _falling = false;
    _prevY = position.y;
    _trail.clear();
    _squishScaleX = 1.0;
    _squishScaleY = 1.0;
    _squishTimer = -1;
  }

  void resetFull() {
    _radius = initialRadius;
    reset();
  }

  void playSplat() {
    _squishTimer = 0;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_squishTimer >= 0) {
      _squishTimer += dt;
      final t = (_squishTimer / 0.08).clamp(0.0, 1.0);
      _squishScaleX = 1.0 + 0.5 * t;
      _squishScaleY = 1.0 - 0.5 * t;
      if (_squishTimer > 0.08) _squishTimer = -1;
      return;
    }

    if (!_falling) return;

    _prevY = position.y;
    _velocityY += gravity * dt;
    position.y += _velocityY * dt;

    _trail.add(position.clone());
    if (_trail.length > maxTrailLength) _trail.removeAt(0);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Trail
    for (int i = 0; i < _trail.length; i++) {
      final frac = i / _trail.length;
      final opacity = frac * 0.4;
      _trailPaint.color = trailColor.withValues(alpha: opacity);
      final trailPos = _trail[i];
      final tr = _radius * (0.5 + 0.5 * frac);
      canvas.drawCircle(
        Offset(trailPos.x - position.x, trailPos.y - position.y),
        tr,
        _trailPaint,
      );
    }

    // Ball
    canvas.save();
    canvas.scale(_squishScaleX, _squishScaleY);
    if (useGradient && ballSecondaryColor != null) {
      _ballPaint.shader = Gradient.radial(
        const Offset(-0.3, -0.3),
        _radius * 2,
        [ballColor, ballSecondaryColor!],
        [0.0, 1.0],
        TileMode.clamp,
      );
    } else {
      _ballPaint.shader = null;
      _ballPaint.color = ballColor;
    }
    canvas.drawCircle(Offset.zero, _radius, _ballPaint);
    canvas.restore();
  }
}
