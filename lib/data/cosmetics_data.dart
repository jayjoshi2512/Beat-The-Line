import 'dart:ui';

enum SkinType { ball, line, glow }

class SkinItem {
  final String id;
  final String name;
  final String description;
  final int price;
  final Color primaryColor;
  final Color? secondaryColor;
  final Color trailColor;
  final SkinType type;
  final bool hasGradient;

  const SkinItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.primaryColor,
    this.secondaryColor,
    required this.trailColor,
    required this.type,
    this.hasGradient = false,
  });

  bool get isFree => price == 0;
}

// ─── BALL SKINS ────────────────────────────────────────
const allBallSkins = <SkinItem>[
  SkinItem(id: 'ball_default', name: 'Classic', description: 'The original',
    price: 0, primaryColor: Color(0xFFFFFFFF), trailColor: Color(0x4DFFFFFF), type: SkinType.ball),
  SkinItem(id: 'ball_neon', name: 'Neon', description: 'Bright cyan glow',
    price: 300, primaryColor: Color(0xFF00FFFF), trailColor: Color(0x6600FFFF), type: SkinType.ball),
  SkinItem(id: 'ball_fire', name: 'Inferno', description: 'Burn through lines',
    price: 500, primaryColor: Color(0xFFFF6600), secondaryColor: Color(0xFFFF0000), trailColor: Color(0x66FF4400), type: SkinType.ball, hasGradient: true),
  SkinItem(id: 'ball_ghost', name: 'Phantom', description: 'Now you see me...',
    price: 400, primaryColor: Color(0x99FFFFFF), trailColor: Color(0x26FFFFFF), type: SkinType.ball),
  SkinItem(id: 'ball_pixel', name: 'Retro', description: '8-bit vibes',
    price: 350, primaryColor: Color(0xFF00FF00), trailColor: Color(0x4D00FF00), type: SkinType.ball),
  SkinItem(id: 'ball_rainbow', name: 'Prism', description: 'All the colors',
    price: 800, primaryColor: Color(0xFFFF0080), secondaryColor: Color(0xFF00FFFF), trailColor: Color(0x4DFF00FF), type: SkinType.ball, hasGradient: true),
  SkinItem(id: 'ball_gold', name: 'Royal', description: 'For the elite',
    price: 1000, primaryColor: Color(0xFFFFD700), secondaryColor: Color(0xFFB8860B), trailColor: Color(0x59FFD700), type: SkinType.ball, hasGradient: true),
  SkinItem(id: 'ball_plasma', name: 'Plasma', description: 'Electric energy',
    price: 600, primaryColor: Color(0xFFFF00FF), secondaryColor: Color(0xFF8800FF), trailColor: Color(0x59CC00FF), type: SkinType.ball, hasGradient: true),
  SkinItem(id: 'ball_ice', name: 'Frost', description: 'Cold precision',
    price: 450, primaryColor: Color(0xFF88DDFF), secondaryColor: Color(0xFF44AAFF), trailColor: Color(0x4D88DDFF), type: SkinType.ball, hasGradient: true),
  SkinItem(id: 'ball_shadow', name: 'Shadow', description: 'Dark and deadly',
    price: 700, primaryColor: Color(0xFF555555), trailColor: Color(0x33888888), type: SkinType.ball),
  SkinItem(id: 'ball_cherry', name: 'Cherry', description: 'Sweet and fierce',
    price: 350, primaryColor: Color(0xFFFF1744), secondaryColor: Color(0xFFD50000), trailColor: Color(0x4DFF1744), type: SkinType.ball, hasGradient: true),
  SkinItem(id: 'ball_mint', name: 'Mint', description: 'Cool and fresh',
    price: 300, primaryColor: Color(0xFF69F0AE), secondaryColor: Color(0xFF00E676), trailColor: Color(0x4D69F0AE), type: SkinType.ball, hasGradient: true),
  SkinItem(id: 'ball_sunset', name: 'Dusk', description: 'Golden hour',
    price: 550, primaryColor: Color(0xFFFF6F00), secondaryColor: Color(0xFFFF1744), trailColor: Color(0x59FF6F00), type: SkinType.ball, hasGradient: true),
  SkinItem(id: 'ball_toxic', name: 'Toxic', description: 'Radioactive drop',
    price: 450, primaryColor: Color(0xFF76FF03), secondaryColor: Color(0xFF33CC00), trailColor: Color(0x5976FF03), type: SkinType.ball, hasGradient: true),
  SkinItem(id: 'ball_void', name: 'Void', description: 'The abyss stares back',
    price: 900, primaryColor: Color(0xFF1A0033), secondaryColor: Color(0xFF6600CC), trailColor: Color(0x336600CC), type: SkinType.ball, hasGradient: true),
];

// ─── LINE SKINS ────────────────────────────────────────
const allLineSkins = <SkinItem>[
  SkinItem(id: 'line_default', name: 'Classic', description: 'Clean white',
    price: 0, primaryColor: Color(0xFFFFFFFF), trailColor: Color(0xFFFFFFFF), type: SkinType.line),
  SkinItem(id: 'line_toxic', name: 'Toxic', description: 'Radioactive green',
    price: 250, primaryColor: Color(0xFF39FF14), trailColor: Color(0xFF39FF14), type: SkinType.line),
  SkinItem(id: 'line_electric', name: 'Electric', description: 'Shocking blue',
    price: 300, primaryColor: Color(0xFF2196F3), trailColor: Color(0xFF2196F3), type: SkinType.line),
  SkinItem(id: 'line_blood', name: 'Crimson', description: 'Blood red edge',
    price: 300, primaryColor: Color(0xFFFF1744), trailColor: Color(0xFFFF1744), type: SkinType.line),
  SkinItem(id: 'line_gold', name: 'Gilded', description: 'Premium luxury',
    price: 500, primaryColor: Color(0xFFFFD700), trailColor: Color(0xFFFFD700), type: SkinType.line),
  SkinItem(id: 'line_purple', name: 'Amethyst', description: 'Royal purple',
    price: 350, primaryColor: Color(0xFFBB86FC), trailColor: Color(0xFFBB86FC), type: SkinType.line),
  SkinItem(id: 'line_cyan', name: 'Aqua', description: 'Deep ocean',
    price: 250, primaryColor: Color(0xFF00E5FF), trailColor: Color(0xFF00E5FF), type: SkinType.line),
  SkinItem(id: 'line_pink', name: 'Sakura', description: 'Cherry blossom',
    price: 300, primaryColor: Color(0xFFFF4081), trailColor: Color(0xFFFF4081), type: SkinType.line),
  SkinItem(id: 'line_sunset', name: 'Ember', description: 'Burning ember',
    price: 400, primaryColor: Color(0xFFFF9100), trailColor: Color(0xFFFF9100), type: SkinType.line),
  SkinItem(id: 'line_ice', name: 'Glacier', description: 'Frozen edge',
    price: 350, primaryColor: Color(0xFF80D8FF), trailColor: Color(0xFF80D8FF), type: SkinType.line),
  SkinItem(id: 'line_white_hot', name: 'White Hot', description: 'Blinding bright',
    price: 450, primaryColor: Color(0xFFFFFFEE), trailColor: Color(0xFFFFFFEE), type: SkinType.line),
];

// ─── GLOW SKINS ────────────────────────────────────────
const allGlowSkins = <SkinItem>[
  SkinItem(id: 'glow_default', name: 'Azure', description: 'Classic blue glow',
    price: 0, primaryColor: Color(0xFF4488FF), trailColor: Color(0xFF4488FF), type: SkinType.glow),
  SkinItem(id: 'glow_green', name: 'Emerald', description: 'Green shimmer',
    price: 200, primaryColor: Color(0xFF00FF88), trailColor: Color(0xFF00FF88), type: SkinType.glow),
  SkinItem(id: 'glow_red', name: 'Ruby', description: 'Red warning',
    price: 200, primaryColor: Color(0xFFFF4444), trailColor: Color(0xFFFF4444), type: SkinType.glow),
  SkinItem(id: 'glow_gold', name: 'Solar', description: 'Golden aura',
    price: 300, primaryColor: Color(0xFFFFD700), trailColor: Color(0xFFFFD700), type: SkinType.glow),
  SkinItem(id: 'glow_purple', name: 'Mystic', description: 'Purple haze',
    price: 250, primaryColor: Color(0xFFBB86FC), trailColor: Color(0xFFBB86FC), type: SkinType.glow),
  SkinItem(id: 'glow_pink', name: 'Rose', description: 'Pink radiance',
    price: 250, primaryColor: Color(0xFFFF4081), trailColor: Color(0xFFFF4081), type: SkinType.glow),
  SkinItem(id: 'glow_cyan', name: 'Crystal', description: 'Cyan sparkle',
    price: 200, primaryColor: Color(0xFF00E5FF), trailColor: Color(0xFF00E5FF), type: SkinType.glow),
  SkinItem(id: 'glow_white', name: 'Nova', description: 'Pure white flash',
    price: 350, primaryColor: Color(0xFFFFFFFF), trailColor: Color(0xFFFFFFFF), type: SkinType.glow),
];

SkinItem findSkin(String id) {
  for (final s in allBallSkins) { if (s.id == id) return s; }
  for (final s in allLineSkins) { if (s.id == id) return s; }
  for (final s in allGlowSkins) { if (s.id == id) return s; }
  return allBallSkins[0];
}
