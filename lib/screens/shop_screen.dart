import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cosmetics_data.dart';
import '../data/cosmetics_repository.dart';
import '../data/score_repository.dart';
import '../providers/game_providers.dart';
import '../services/haptic_service.dart';
import '../widgets/coin_icon.dart';

class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});
  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _goBack() {
    ref.read(gamePhaseProvider.notifier).state = GamePhase.home;
  }

  Future<void> _onSkinTap(SkinItem skin) async {
    final repo = CosmeticsRepository();
    final owned = ref.read(ownedSkinsProvider);

    if (owned.contains(skin.id)) {
      // Equip
      HapticService().selectionClick();
      if (skin.type == SkinType.ball) {
        await repo.equipBall(skin.id);
        ref.read(equippedBallProvider.notifier).state = skin.id;
      } else if (skin.type == SkinType.line) {
        await repo.equipLine(skin.id);
        ref.read(equippedLineProvider.notifier).state = skin.id;
      } else {
        await repo.equipGlow(skin.id);
        ref.read(equippedGlowProvider.notifier).state = skin.id;
      }
    } else {
      // Buy
      final coins = ref.read(coinsProvider);
      if (coins < skin.price) {
        _showNotEnoughCoins();
        return;
      }
      final confirmed = await _showBuyDialog(skin);
      if (confirmed == true) {
        HapticService().lightImpact();
        await repo.buySkin(skin.id);
        final newCoins = coins - skin.price;
        ref.read(coinsProvider.notifier).state = newCoins;
        await ScoreRepository().setCoins(newCoins);
        ref.read(ownedSkinsProvider.notifier).state = [...owned, skin.id];
        // Auto-equip
        if (skin.type == SkinType.ball) {
          await repo.equipBall(skin.id);
          ref.read(equippedBallProvider.notifier).state = skin.id;
        } else if (skin.type == SkinType.line) {
          await repo.equipLine(skin.id);
          ref.read(equippedLineProvider.notifier).state = skin.id;
        } else {
          await repo.equipGlow(skin.id);
          ref.read(equippedGlowProvider.notifier).state = skin.id;
        }
      }
    }
  }

  void _showNotEnoughCoins() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFFFB800), size: 20),
            SizedBox(width: 8),
            Text('Not enough coins!', style: TextStyle(color: Colors.white)),
          ],
        ),
        backgroundColor: const Color(0xFF1A1A22),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<bool?> _showBuyDialog(SkinItem skin) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF141418),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Preview
              _SkinPreview(skin: skin, size: 64),
              const SizedBox(height: 16),
              Text(skin.name,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 4),
              Text(skin.description,
                  style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.5))),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CoinIcon(size: 20),
                  const SizedBox(width: 6),
                  Text('${skin.price}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFFFFB800))),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text('CANCEL',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.5), letterSpacing: 1)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFB800),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('BUY', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coins = ref.watch(coinsProvider);
    final owned = ref.watch(ownedSkinsProvider);
    final equippedBall = ref.watch(equippedBallProvider);
    final equippedLine = ref.watch(equippedLineProvider);
    final equippedGlow = ref.watch(equippedGlowProvider);

    String equippedFor(SkinType t) {
      switch (t) {
        case SkinType.ball: return equippedBall;
        case SkinType.line: return equippedLine;
        case SkinType.glow: return equippedGlow;
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _goBack,
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  ),
                  const Expanded(
                    child: Text('SHOP',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 3)),
                  ),
                  // Coin balance
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFB800).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFFFB800).withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CoinIcon(size: 16),
                        const SizedBox(width: 5),
                        Text('$coins',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFFFFB800))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Tabs
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabCtrl,
                indicator: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white.withValues(alpha: 0.4),
                labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1.0),
                dividerColor: Colors.transparent,
                tabs: const [
                  Tab(text: 'BALLS'),
                  Tab(text: 'LINES'),
                  Tab(text: 'GLOW'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Grid
            Expanded(
              child: TabBarView(
                controller: _tabCtrl,
                children: [
                  _buildGrid(allBallSkins, owned, equippedFor(SkinType.ball)),
                  _buildGrid(allLineSkins, owned, equippedFor(SkinType.line)),
                  _buildGrid(allGlowSkins, owned, equippedFor(SkinType.glow)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(List<SkinItem> skins, List<String> owned, String equippedId) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.72,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemCount: skins.length,
      itemBuilder: (_, i) {
        final skin = skins[i];
        final isOwned = owned.contains(skin.id);
        final isEquipped = skin.id == equippedId;
        return _SkinCard(
          skin: skin,
          isOwned: isOwned,
          isEquipped: isEquipped,
          onTap: () => _onSkinTap(skin),
        );
      },
    );
  }
}

// ─── Skin Card ──────────────────────────────
class _SkinCard extends StatelessWidget {
  final SkinItem skin;
  final bool isOwned;
  final bool isEquipped;
  final VoidCallback onTap;

  const _SkinCard({
    required this.skin,
    required this.isOwned,
    required this.isEquipped,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isEquipped
              ? skin.primaryColor.withValues(alpha: 0.10)
              : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isEquipped
                ? skin.primaryColor.withValues(alpha: 0.5)
                : Colors.white.withValues(alpha: 0.08),
            width: isEquipped ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated preview
            _SkinPreview(skin: skin, size: 40),
            const SizedBox(height: 8),
            // Name
            Text(
              skin.name,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isOwned ? Colors.white : Colors.white.withValues(alpha: 0.6),
                letterSpacing: 0.5,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            // Status badge
            if (isEquipped)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: skin.primaryColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('EQUIPPED',
                    style: TextStyle(fontSize: 8, fontWeight: FontWeight.w800,
                        color: skin.primaryColor, letterSpacing: 1)),
              )
            else if (isOwned)
              Text('OWNED',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.35), letterSpacing: 1))
            else if (skin.isFree)
              const Text('FREE',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800,
                      color: Color(0xFF44DD66), letterSpacing: 1))
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CoinIcon(size: 11),
                  const SizedBox(width: 3),
                  Text('${skin.price}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFFFB800))),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Animated Skin Preview ──────────────────
class _SkinPreview extends StatefulWidget {
  final SkinItem skin;
  final double size;
  const _SkinPreview({required this.skin, required this.size});

  @override
  State<_SkinPreview> createState() => _SkinPreviewState();
}

class _SkinPreviewState extends State<_SkinPreview>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) => CustomPaint(
        size: Size(widget.size, widget.size),
        painter: _PreviewPainter(
          skin: widget.skin,
          animProgress: _ctrl.value,
        ),
      ),
    );
  }
}

class _PreviewPainter extends CustomPainter {
  final SkinItem skin;
  final double animProgress;

  _PreviewPainter({required this.skin, required this.animProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    switch (skin.type) {
      case SkinType.ball:
        _paintBall(canvas, cx, cy, size.width * 0.35);
        break;
      case SkinType.line:
        _paintLine(canvas, cx, cy, size);
        break;
      case SkinType.glow:
        _paintGlow(canvas, cx, cy, size.width * 0.3);
        break;
    }
  }

  void _paintBall(Canvas canvas, double cx, double cy, double r) {
    // Gentle bounce animation
    final bounceY = sin(animProgress * 2 * pi) * r * 0.4;

    // Trail
    for (int i = 0; i < 4; i++) {
      final trailY = cy + bounceY + (i * 3);
      final opacity = (1.0 - i / 4) * 0.3;
      final trailR = r * (0.5 + 0.5 * (1.0 - i / 4));
      canvas.drawCircle(
        Offset(cx, trailY),
        trailR,
        Paint()..color = skin.trailColor.withValues(alpha: opacity),
      );
    }

    // Main ball
    final paint = Paint();
    if (skin.hasGradient && skin.secondaryColor != null) {
      paint.shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        colors: [skin.primaryColor, skin.secondaryColor!],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy + bounceY), radius: r));
    } else {
      paint.color = skin.primaryColor;
    }
    canvas.drawCircle(Offset(cx, cy + bounceY), r, paint);
  }

  void _paintLine(Canvas canvas, double cx, double cy, Size size) {
    final gapW = size.width * 0.3;
    const h = 2.5;
    final drift = sin(animProgress * 2 * pi) * size.width * 0.1;
    final y = cy + drift;

    final paint = Paint()..color = skin.primaryColor.withValues(alpha: 0.9);
    // Left
    canvas.drawRect(Rect.fromLTWH(0, y - h / 2, cx - gapW / 2, h), paint);
    // Right
    canvas.drawRect(Rect.fromLTWH(cx + gapW / 2, y - h / 2, size.width - cx - gapW / 2, h), paint);
  }

  void _paintGlow(Canvas canvas, double cx, double cy, double r) {
    final pulse = 0.7 + 0.3 * sin(animProgress * 2 * pi);
    // Outer glow
    canvas.drawCircle(
      Offset(cx, cy),
      r * 1.5 * pulse,
      Paint()
        ..color = skin.primaryColor.withValues(alpha: 0.15 * pulse)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    // Inner glow
    canvas.drawCircle(
      Offset(cx, cy),
      r * pulse,
      Paint()
        ..color = skin.primaryColor.withValues(alpha: 0.4 * pulse)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    // Core
    canvas.drawCircle(
      Offset(cx, cy),
      r * 0.3,
      Paint()..color = skin.primaryColor,
    );
  }

  @override
  bool shouldRepaint(covariant _PreviewPainter old) =>
      old.animProgress != animProgress || old.skin.id != skin.id;
}
