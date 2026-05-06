enum CollisionResult { none, pass, hit }

/// Pure Dart collision detection — accounts for ball radius
class CollisionManager {
  bool _hasCheckedCurrentLine = false;

  void reset() => _hasCheckedCurrentLine = false;
  void onNewLine() => _hasCheckedCurrentLine = false;

  CollisionResult checkCollision({
    required double ballCenterX,
    required double ballCenterY,
    required double ballPrevY,
    required bool isBallFalling,
    required double lineCurrentY,
    required double gapStartX,
    required double gapEndX,
    required double ballRadius,
  }) {
    if (!isBallFalling) return CollisionResult.none;
    if (_hasCheckedCurrentLine) return CollisionResult.none;

    final lineTop = lineCurrentY - 10;
    final lineBottom = lineCurrentY + 10;

    if (ballCenterY >= lineTop && ballPrevY < lineBottom) {
      _hasCheckedCurrentLine = true;

      // Ball must fit: left edge >= gapStart, right edge <= gapEnd
      final ballLeft = ballCenterX - ballRadius;
      final ballRight = ballCenterX + ballRadius;

      if (ballLeft >= gapStartX && ballRight <= gapEndX) {
        return CollisionResult.pass;
      } else {
        return CollisionResult.hit;
      }
    }
    return CollisionResult.none;
  }
}
