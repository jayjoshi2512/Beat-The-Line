class DifficultyManager {
  static double getGapFraction(int score) {
    if (score <= 10) return 0.35;
    if (score <= 25) return 0.28;
    if (score <= 50) return 0.20;
    if (score <= 75) return 0.14;
    if (score <= 100) return 0.10;
    return 0.08;
  }

  static double getLineSpeed(int score) {
    if (score <= 5) return 2.0;
    if (score <= 15) return 2.8;
    if (score <= 30) return 3.8;
    if (score <= 50) return 5.0;
    return 6.5;
  }

  static double getDriftAmplitude(int score, double screenWidth) {
    if (score < 10) return 0.0;
    if (score >= 40) return screenWidth * 0.22;
    final t = (score - 10) / 30.0;
    return screenWidth * 0.22 * t;
  }

  static double getMaxBallRadius(int score, double screenWidth) {
    final gapWidth = screenWidth * getGapFraction(score);
    final fromGap = (gapWidth / 2) * 0.88;
    return fromGap.clamp(5.0, 16.0);
  }

  /// Safe zone fraction — starts from score 0.
  /// Green portion: 88% at score 0, shrinks to 40% at score 60+.
  static double getSafeZoneFraction(int score) {
    if (score >= 60) return 0.40;
    final t = score / 60.0;
    return 0.88 - (0.48 * t); // 0.88 → 0.40
  }

  /// Timer duration in seconds for each line.
  /// Starts at 20s, decreases to 15s at score 40+.
  static double getLineTimerDuration(int score) {
    if (score <= 5) return 20.0;
    if (score >= 40) return 15.0;
    final t = (score - 5) / 35.0;
    return 20.0 - (5.0 * t); // 20 → 15
  }
}
