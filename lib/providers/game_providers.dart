import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/cosmetics_repository.dart';


// ─── Game State ─────────────────────────────
enum GamePhase { home, playing, dead, shop }

final gamePhaseProvider = StateProvider<GamePhase>((ref) => GamePhase.home);
final currentScoreProvider = StateProvider<int>((ref) => 0);
final highScoreProvider = StateProvider<int>((ref) => 0);
final coinsProvider = StateProvider<int>((ref) => 0);
final soundEnabledProvider = StateProvider<bool>((ref) => true);
final hapticsEnabledProvider = StateProvider<bool>((ref) => true);


// ─── Cosmetics ──────────────────────────────
final equippedBallProvider = StateProvider<String>((ref) => CosmeticsRepository().getEquippedBall());
final equippedLineProvider = StateProvider<String>((ref) => CosmeticsRepository().getEquippedLine());
final equippedGlowProvider = StateProvider<String>((ref) => CosmeticsRepository().getEquippedGlow());
final ownedSkinsProvider = StateProvider<List<String>>((ref) => CosmeticsRepository().getOwnedSkins());
