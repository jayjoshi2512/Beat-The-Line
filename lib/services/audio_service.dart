import 'package:flame_audio/flame_audio.dart';

/// Audio service with safe loading and playback
class AudioService {
  static final AudioService _instance = AudioService._();
  factory AudioService() => _instance;
  AudioService._();

  bool _initialized = false;
  bool enabled = true;

  Future<void> init() async {
    if (_initialized) return;
    try {
      await FlameAudio.audioCache.loadAll([
        'pass.wav',
        'death.wav',
        'new_best.wav',
        'combo.wav',
      ]);
      _initialized = true;
    } catch (e) {
      // Audio files might not exist — silently continue
      _initialized = false;
    }
  }

  void playPass() => _play('pass.wav');
  void playDeath() => _play('death.wav');
  void playNewBest() => _play('new_best.wav');
  void playCombo() => _play('combo.wav');

  void _play(String file) {
    if (!enabled || !_initialized) return;
    try {
      FlameAudio.play(file);
    } catch (_) {
      // Silently ignore audio errors
    }
  }
}
