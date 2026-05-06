# 🛠️ BEAT THE LINE — Full Flutter Development Prompt

Use this prompt with any AI coding assistant (Claude, Cursor, ChatGPT) to build the complete game.

---

## MASTER PROMPT

```
Build a complete Flutter mobile game called "Beat the Line" using the Flame game engine.
Below is the full specification. Follow every detail exactly.

---

## TECH STACK

- Flutter (latest stable)
- flame: ^1.18.0 (game engine)
- flame_audio: ^2.10.0 (sound)
- flutter_animate: ^4.5.0 (UI animations)
- hive_flutter: ^1.1.0 (local storage)
- riverpod: ^2.5.1 (state management)
- google_mobile_ads: ^5.1.0 (ads)
- games_services: ^4.0.0 (leaderboard)

---

## GAME LOOP & CORE MECHANIC

The game is a single-screen experience built on Flame.

### Scene Setup
- Screen orientation: portrait, locked
- Background color: Color(0xFF0A0A0F) — near black, not pure black
- All game objects use Flame's PositionComponent system

### The Line Component
Create a LineComponent that extends PositionComponent:
- Renders as a horizontal white rectangle, full screen width, 3px height
- Has a "gap" — a section with no rendering, 35% of screen width initially
- Gap position is randomized on each new line, but never within 10% of screen edges
- Bounces up and down continuously using a sine wave:
  position.y = screenHeight * 0.5 + sin(elapsedTime * speed) * amplitude
  - amplitude = screenHeight * 0.3
  - speed starts at 2.0, increases per difficulty level
- The bounce eases at top and bottom (use sine, not linear — this is critical for feel)
- Gap edges have a subtle blue glow using a BlurMaskFilter

### The Ball Component
Create a BallComponent that extends PositionComponent:
- White filled circle, 18px radius
- Starts at top center of screen, just off screen top
- When tap is detected: ball begins falling
- Ball uses simulated gravity: velocity increases by 980 * dt each frame (realistic gravity)
- Ball draws a fading trail behind it — last 8 positions, opacity decreasing from 0.3 to 0

### Collision Detection
Every frame while ball is falling:
- Check if ball's Y position intersects with line's Y position (within 3px threshold)
- If ball's X position overlaps with gap X range → PASS (successful)
- If ball's X position does NOT overlap with gap X range → HIT (death)

### On Successful Pass
1. Play swoosh sound
2. Score += 1
3. Score component does a pop animation (scale 1.0 → 1.4 → 1.0 in 150ms)
4. Screen does a single pulse: overlay flashes white at opacity 0.05 for 80ms
5. Current line fades out (opacity 1.0 → 0.0 in 200ms) and is removed
6. New LineComponent is added below current position, fades in (opacity 0.0 → 1.0 in 200ms)
7. New line has updated speed and gap size based on difficulty_manager
8. Ball continues falling toward next line

On final line cleared: ball exits bottom of screen, new line appears from bottom

### On Hit (Death)
1. Play thud sound
2. Ball plays squish animation: scale(1.0, 1.0) → scale(1.5, 0.5) in 80ms
3. Screen flashes red overlay: Color(0xFFFF0000) at opacity 0.3 for 2 frames only
4. FREEZE everything for exactly 300ms (use Future.delayed, pause Flame game loop)
5. After freeze: game over screen slides up from bottom

### Difficulty Manager
Create DifficultyManager class:

Gap size schedule (lineWidth * percentage):
- Score 0–10: 0.35
- Score 11–25: 0.28
- Score 26–50: 0.20
- Score 51–75: 0.14
- Score 76–100: 0.10
- Score 100+: 0.08

Line speed schedule (oscillation speed):
- Score 0–5: 2.0
- Score 6–15: 2.8
- Score 16–30: 3.8
- Score 31–50: 5.0
- Score 51+: 6.5

Background color shift:
- Score 0–20: Color(0xFF0A0A0F)
- Score 21–50: lerp toward Color(0xFF1A0505) — dark red tint
- Score 51+: Color(0xFF1A0505) held constant
Use Color.lerp(), apply to game background each frame. Subtle, almost invisible.

---

## SCREENS

### Home Screen (Flutter widget, not Flame)
- Pure dark background Color(0xFF0A0A0F)
- Center column layout:
  - "BEAT THE LINE" — font: bold, large (48sp), white, letter spacing 4.0
  - 24px gap
  - "BEST: {score}" — 28sp, white opacity 0.7
  - 48px gap
  - "TAP TO PLAY" — 18sp, white, animate with pulsing opacity (0.4 → 1.0 → 0.4, loop, 1.5s)
- No other UI elements visible
- Tap anywhere → navigate to game screen with no transition animation (immediate cut)
- Settings: swipe up from bottom reveals settings panel as a bottom sheet

### Game Screen (Flame game embedded in Flutter)
- Flame GameWidget fills entire screen
- HUD overlay (Flutter widget on top of GameWidget):
  - Top left: "BEST {highScore}" — 14sp, white opacity 0.5
  - Top right: "{currentScore}" — 28sp, white, bold
  - Both have 16px padding from edges and top
- No other UI during gameplay

### Game Over Screen (Flutter widget, slides up from bottom)
- Slides up from bottom: animates from y=screenHeight to y=screenHeight*0.4 in 350ms using Curves.easeOutCubic
- Covers bottom 60% of screen. Top portion still shows the frozen game.
- Dark surface: Color(0xFF141418), 24px top border radius
- Content:
  - "GAME OVER" — 14sp, white opacity 0.5, letter spacing 3.0, top of panel
  - "{score}" — 72sp, bold, white, centered — the star of the screen
  - "BEST: {best}" — 20sp, white opacity 0.6
    - If new best: show "NEW BEST! 🔥" instead, gold color Color(0xFFFFD700), pulse animation
  - 32px gap
  - Primary button: "PLAY AGAIN" — full width, white background, black text, 56px height, 12px radius
  - 12px gap
  - Text link: "HOME" — white opacity 0.5, 14sp, centered
  - 16px gap
  - Rewarded ad button (shown only if score >= 5 AND not used this session):
    "▶ Watch ad for one more chance" — outlined button, white border, white text, 14sp

All buttons must be GestureDetector or InkWell, NOT ElevatedButton with default styling.
Custom style everything.

---

## DATA LAYER

### ScoreRepository (using Hive)
- Box name: 'scores'
- Keys:
  - 'highScore': int
  - 'totalGamesPlayed': int
  - 'totalPointsEarned': int — for coin calculation
  - 'coins': int
  - 'streakLastPlayed': DateTime string
  - 'streakCount': int

### Methods:
- Future<void> saveScore(int score)
  - Updates highScore if score > current best
  - Increments totalGamesPlayed
  - Adds score to totalPointsEarned
  - Calculates coin gain: coins += score (1 coin per point)
  - Updates streak logic: if last played was yesterday, streakCount++; else if today, no change; else reset to 1
- Future<int> getHighScore()
- Future<int> getCoins()
- Future<int> getStreak()

---

## GAME STATE (Riverpod)

Create these providers:

// Current game score — updated every point
final currentScoreProvider = StateProvider<int>((ref) => 0);

// High score — loaded from Hive on app start
final highScoreProvider = StateProvider<int>((ref) => 0);

// Game phase
enum GamePhase { home, playing, dead }
final gamePhaseProvider = StateProvider<GamePhase>((ref) => GamePhase.home);

// Coins
final coinsProvider = StateProvider<int>((ref) => 0);

---

## AUDIO

Use FlameAudio. Required sound files (place in assets/audio/):
- pass.mp3 — short clean high ding
- death.mp3 — low thud
- new_best.mp3 — rising tone
- combo.mp3 — deeper chime (plays on every 5th clean pass)

Load all on game start: await FlameAudio.audioCache.loadAll([...])

Play with: FlameAudio.play('pass.mp3');

If device is on silent: rely on haptic feedback only.
Use HapticFeedback.lightImpact() on pass, HapticFeedback.heavyImpact() on death.

---

## VISUAL POLISH DETAILS (Do not skip these)

1. Ball trail: Every frame, save ball position to a list (max 8 entries). 
   Draw circles at each saved position with decreasing opacity (0.3 to 0.0).
   Use CustomPainter or Flame's render method.

2. Line gap glow: Render two small rectangles at the gap edges with a 
   BoxShadow or paint with a BlurMaskFilter(ui.BlurStyle.normal, 8.0) 
   in neon blue Color(0xFF4488FF).

3. Score pop animation: When score increments, use flutter_animate on the 
   score text widget:
   Text('$score').animate(key: ValueKey(score))
     .scale(begin: Scalar(1.4), end: Scalar(1.0), duration: 150.ms, curve: Curves.easeOut)

4. Background color shift: In Flame's update() method, compute the lerped 
   background color and call game.backgroundColor property setter each frame.

5. Death freeze: In Flame, call pauseEngine() then await Future.delayed(Duration(milliseconds: 300)) then show game over screen. Do NOT use resumeEngine() — game is over.

---

## FILE STRUCTURE

lib/
├── main.dart                          ← ProviderScope, app root, Hive init
├── game/
│   ├── beat_the_line_game.dart        ← FlameGame root
│   ├── components/
│   │   ├── ball_component.dart
│   │   ├── line_component.dart
│   │   └── trail_painter.dart
│   └── managers/
│       ├── difficulty_manager.dart
│       └── collision_manager.dart
├── screens/
│   ├── home_screen.dart
│   ├── game_screen.dart               ← GameWidget + HUD overlay
│   └── game_over_screen.dart
├── providers/
│   └── game_providers.dart
├── data/
│   └── score_repository.dart
└── services/
    ├── audio_service.dart
    └── haptic_service.dart

assets/
├── audio/
│   ├── pass.mp3
│   ├── death.mp3
│   ├── new_best.mp3
│   └── combo.mp3
└── fonts/
    └── (your chosen geometric font)

---

## PUBSPEC.YAML DEPENDENCIES

dependencies:
  flutter:
    sdk: flutter
  flame: ^1.18.0
  flame_audio: ^2.10.0
  flutter_animate: ^4.5.0
  hive_flutter: ^1.1.0
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5
  google_mobile_ads: ^5.1.0
  games_services: ^4.0.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  hive_generator: ^2.0.1
  build_runner: ^2.4.9
  flutter_lints: ^4.0.0

flutter:
  assets:
    - assets/audio/

---

## MAIN.DART INITIALIZATION

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('scores');
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(ProviderScope(child: BeatTheLineApp()));
}

---

## IMPORTANT RULES

1. The game must feel instant. No loading screens. No splash screens. App opens → home screen immediately.

2. Restart must be instant. Tapping "Play Again" shows the game screen in under 16ms — no Navigator push animation delay.

3. The line is ALWAYS moving. Even on the home screen, show a demo line bouncing in the background at slow speed to communicate the mechanic immediately.

4. Score display during play must update every single frame it changes. Not debounced.

5. Never use default Flutter button widgets for game UI. Every interactive element is custom styled.

6. The game must run at 60fps on a mid-range Android device (Snapdragon 665 class). Optimize paint calls accordingly.

7. Test death at score 0, death at score 1, new high score flow, and the rewarded ad one-life mechanic before considering any feature complete.

Build the full game top to bottom in this order:
1. main.dart + Hive init
2. ScoreRepository
3. Flame game + LineComponent + BallComponent (core loop working)
4. Collision detection + scoring
5. Difficulty manager
6. Audio + haptics
7. Home screen
8. Game over screen
9. Visual polish (trail, glow, background shift, animations)
10. Providers wiring everything together
```

---

## PROMPTS FOR INDIVIDUAL COMPONENTS

Use these focused prompts when building piece by piece:

---

### Prompt: Line Component Only
```
Build a Flame PositionComponent called LineComponent for a Flutter game.

It renders as a horizontal white rectangle spanning full screen width, 3px height.
It has a gap — a portion of the line that is not rendered.
Gap width = gapFraction * screenWidth (gapFraction passed in constructor, default 0.35).
Gap X position = random, but never within 10% of screen edges.

The line oscillates vertically using:
y = centerY + sin(elapsedTime * oscillationSpeed) * amplitude
where amplitude = screenHeight * 0.3 and oscillationSpeed starts at 2.0.

In the render method, draw two white rectangles:
- Left segment: from x=0 to x=gapStart
- Right segment: from x=gapEnd to x=screenWidth

At the gap edges, draw a faint blue glow using a Paint with MaskFilter.blur.

Expose these properties:
- double oscillationSpeed (settable from outside for difficulty)
- double gapFraction (settable)
- double gapStartX (getter — used for collision detection)
- double gapEndX (getter)
- double currentY (getter — current Y center of line)
```

---

### Prompt: Ball Component Only
```
Build a Flame PositionComponent called BallComponent for a Flutter game.

It is a white circle with radius 18.
It starts at position (screenWidth/2, -20) — just off screen top.

It does NOT move until startFalling() is called.
Once falling: velocity.y increases by 980 * dt each frame (gravity).
position.y += velocity.y * dt each frame.

It maintains a trail: a list of the last 8 Y positions (stored each frame).
In render, draw 8 circles at those positions using decreasing opacity (0.3 to 0.0).

Expose:
- void startFalling()
- bool isFalling (getter)
- void reset() — returns ball to start position, clears velocity and trail
- double centerX (getter)
- double centerY (getter)
```

---

### Prompt: Collision Detection
```
Build a CollisionManager class for a Flutter Flame game.

It takes a BallComponent and a LineComponent as constructor parameters.

It has a method checkCollision() that should be called every frame from the game's update().

Logic:
- If ball is not falling, return CollisionResult.none
- If ball.centerY is within 3px of line.currentY (above or below):
  - If ball.centerX >= line.gapStartX AND ball.centerX <= line.gapEndX:
    return CollisionResult.pass
  - Else:
    return CollisionResult.hit
- Otherwise: return CollisionResult.none

enum CollisionResult { none, pass, hit }

This class should have zero Flutter imports — pure Dart logic only.
```

---

### Prompt: Game Over Screen
```
Build a Flutter widget called GameOverScreen.

It receives: int score, int bestScore, bool isNewBest, VoidCallback onPlayAgain, VoidCallback onHome, VoidCallback? onWatchAd.

It animates in by sliding up from the bottom of the screen.
Use AnimationController with duration 350ms, Curves.easeOutCubic.
Panel starts at y = screenHeight, ends at y = screenHeight * 0.4.

Visual design:
- Background: Color(0xFF141418), top corners 24px radius
- Internal padding: 24px horizontal, 32px vertical
- Layout top to bottom:
  - "GAME OVER" — 14sp, white 50% opacity, letterSpacing 3.0
  - 16px gap
  - "$score" — 72sp, white, bold, FontWeight.w900
  - isNewBest ? "NEW BEST! 🔥" in Color(0xFFFFD700) with pulse animation : "BEST: $bestScore" in white 60% opacity, 20sp
  - 32px gap
  - Play Again button: full width, 56px height, white background, black text "PLAY AGAIN", 14px corner radius, FontWeight.bold
  - 12px gap
  - "HOME" as plain centered text, white 50% opacity, 14sp — GestureDetector, not a button
  - If onWatchAd != null:
    - 16px gap
    - Outlined button: "▶ Watch ad for one more chance" — 14sp, white border 1px, white text, full width, 48px height

No default Flutter button widgets. Use GestureDetector + custom Container for all interactions.
```

---

## BUILD ORDER CHECKLIST

```
□ Project setup + pubspec.yaml dependencies installed
□ main.dart — Hive init, orientation lock, immersive mode
□ ScoreRepository — Hive CRUD
□ Game providers — Riverpod state
□ BallComponent — renders, falls, has trail
□ LineComponent — renders, oscillates, has gap
□ CollisionManager — pass / hit detection
□ BeatTheLineGame (FlameGame) — wires ball + line + collision
□ DifficultyManager — gap and speed schedule
□ Audio loaded and playing on correct events
□ Haptics on pass and death
□ HUD overlay — best score top left, current score top right
□ Home screen — title, best, tap to play, demo line in background
□ Game over screen — score, best, play again, home, ad button
□ Death freeze (300ms pause)
□ Background color shift by score
□ Score pop animation
□ Line gap glow
□ New best flow — gold "NEW BEST!" animation
□ Streak logic in ScoreRepository
□ Full play test: score 0 death, score 50 death, new best, ad flow
□ Performance check: 60fps on mid-range device
□ Release build test on physical Android device
```
