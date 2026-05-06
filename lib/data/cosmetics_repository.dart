import 'package:hive_flutter/hive_flutter.dart';

class CosmeticsRepository {
  static final CosmeticsRepository _instance = CosmeticsRepository._();
  factory CosmeticsRepository() => _instance;
  CosmeticsRepository._();

  Box get _box => Hive.box('cosmetics');

  List<String> getOwnedSkins() {
    final raw = _box.get('owned', defaultValue: <dynamic>[
      'ball_default', 'line_default', 'glow_default'
    ]);
    return List<String>.from(raw as List);
  }

  bool ownsSkin(String id) => getOwnedSkins().contains(id);

  Future<void> buySkin(String id) async {
    final owned = getOwnedSkins();
    if (!owned.contains(id)) {
      owned.add(id);
      await _box.put('owned', owned);
    }
  }

  String getEquippedBall() => _box.get('equippedBall', defaultValue: 'ball_default') as String;
  String getEquippedLine() => _box.get('equippedLine', defaultValue: 'line_default') as String;
  String getEquippedGlow() => _box.get('equippedGlow', defaultValue: 'glow_default') as String;

  Future<void> equipBall(String id) => _box.put('equippedBall', id);
  Future<void> equipLine(String id) => _box.put('equippedLine', id);
  Future<void> equipGlow(String id) => _box.put('equippedGlow', id);
}
