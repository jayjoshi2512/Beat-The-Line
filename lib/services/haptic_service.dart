import 'package:flutter/services.dart';

/// Haptic feedback service
class HapticService {
  static final HapticService _instance = HapticService._();
  factory HapticService() => _instance;
  HapticService._();

  bool enabled = true;

  void lightImpact() {
    if (!enabled) return;
    HapticFeedback.lightImpact();
  }

  void heavyImpact() {
    if (!enabled) return;
    HapticFeedback.heavyImpact();
  }

  void selectionClick() {
    if (!enabled) return;
    HapticFeedback.selectionClick();
  }

  /// Double pulse + long vibration for new best
  void newBestFeedback() {
    if (!enabled) return;
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 100), () {
      HapticFeedback.heavyImpact();
    });
    Future.delayed(const Duration(milliseconds: 250), () {
      HapticFeedback.vibrate();
    });
  }
}
