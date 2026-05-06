import 'package:hive_flutter/hive_flutter.dart';

class ScoreRepository {
  static final ScoreRepository _instance = ScoreRepository._();
  factory ScoreRepository() => _instance;
  ScoreRepository._();

  Box get _box => Hive.box('scores');

  /// Save a game result. Returns true if it's a new best.
  /// Does NOT touch coins — coins are tracked live via provider.
  Future<bool> saveScore(int score) async {
    final currentBest = getHighScore();
    final isNewBest = score > currentBest;
    if (isNewBest) await _box.put('highScore', score);

    final gamesPlayed = _box.get('totalGamesPlayed', defaultValue: 0) as int;
    await _box.put('totalGamesPlayed', gamesPlayed + 1);

    final totalPoints = _box.get('totalPointsEarned', defaultValue: 0) as int;
    await _box.put('totalPointsEarned', totalPoints + score);

    await _updateStreak();
    return isNewBest;
  }

  int getHighScore() => _box.get('highScore', defaultValue: 0) as int;
  int getCoins() => _box.get('coins', defaultValue: 0) as int;
  int getStreak() => _box.get('streakCount', defaultValue: 0) as int;

  /// Persist coins from the live provider value
  Future<void> setCoins(int coins) async {
    await _box.put('coins', coins);
  }

  Future<void> _updateStreak() async {
    final now = DateTime.now();
    final todayStr = '${now.year}-${now.month}-${now.day}';
    final lastPlayedStr = _box.get('streakLastPlayed', defaultValue: '') as String;
    if (lastPlayedStr == todayStr) return;

    final yesterday = now.subtract(const Duration(days: 1));
    final yesterdayStr = '${yesterday.year}-${yesterday.month}-${yesterday.day}';

    if (lastPlayedStr == yesterdayStr) {
      final streak = _box.get('streakCount', defaultValue: 0) as int;
      await _box.put('streakCount', streak + 1);
    } else {
      await _box.put('streakCount', 1);
    }
    await _box.put('streakLastPlayed', todayStr);
  }
}
