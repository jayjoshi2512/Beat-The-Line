# 🎯 BEAT THE LINE — Full Game Design Document (GDD)

---

## 1. GAME OVERVIEW

| Field | Details |
|---|---|
| **Title** | Beat the Line |
| **Platform** | Android & iOS (Flutter) |
| **Genre** | Hyper-casual / Arcade |
| **Target Audience** | 13–35, anyone with a phone and 30 seconds to kill |
| **Core Emotion** | "One more try" rage-satisfaction loop |
| **Session Length** | 10 seconds – 3 minutes |
| **Monetization** | Rewarded ads + cosmetics |

---

## 2. THE CORE MECHANIC (The Heart of Everything)

### What happens on screen:

A **horizontal line** with a **gap cut into it** bounces up and down continuously across the screen. A **ball** sits at the top, waiting.

You **tap the screen** → the ball drops straight down.

If the ball passes **through the gap** → you score a point. The next line appears below, slightly faster, with a slightly smaller gap.

If the ball **hits the line** → the screen flashes red, a satisfying thud plays, game over.

### Why this works:

- You only do ONE thing: tap
- The entire challenge is **timing**
- Every failure is 100% your fault — no randomness to blame
- Restart is instant — zero loading, zero menu, just play again
- Your high score sits on screen at all times, mocking you

---

## 3. GAME FEEL (Most Important Section)

Game feel is what separates a game people delete from a game people play for months. Every frame must feel intentional.

### Ball Drop
- Ball doesn't just fall — it has **weight**. Slight acceleration, not uniform speed.
- Small squish animation on landing/collision
- Leaves a faint trailing streak as it falls (motion blur effect)

### Line Movement
- The line doesn't slide mechanically. It **eases** — slows slightly at the top and bottom of its bounce, like a pendulum. This makes timing feel natural and learnable.
- The gap edges have a subtle glow so the eye is drawn there instinctively

### Successful Pass
- Ball passes through: satisfying **swoosh** sound
- Screen does a **micro-pulse** (not a shake, a pulse — like a heartbeat)
- Score number does a **pop animation** — grows slightly and snaps back
- The next line fades in with a **slide-in** from below

### Collision (Death)
- Ball hits line: deep **thud** sound, not a buzzer — thuds feel more visceral
- Screen flashes **red for exactly 2 frames** — enough to register, not enough to annoy
- Ball does a **splat** squish animation against the line
- Everything **freezes for 0.3 seconds** before the game over screen — this pause is critical, it lets the player feel the death before moving on
- Game over screen slides up from bottom

### Restart
- Single tap anywhere on game over screen → instant restart
- No animation delay on restart — the line is already moving before the screen finishes appearing
- This is intentional: catches players off guard and makes the first attempt of a new run feel urgent

---

## 4. DIFFICULTY PROGRESSION

The game must be easy enough to understand in 2 seconds and hard enough to still be challenging at score 100.

### Gap Size

| Score Range | Gap Size |
|---|---|
| 0 – 10 | 35% of screen width |
| 11 – 25 | 28% of screen width |
| 26 – 50 | 20% of screen width |
| 51 – 75 | 14% of screen width |
| 76 – 100 | 10% of screen width |
| 100+ | 8% — near pixel perfect |

### Line Speed

| Score Range | Speed |
|---|---|
| 0 – 5 | Slow — learnable |
| 6 – 15 | Medium — attentive |
| 16 – 30 | Fast — focused |
| 31 – 50 | Very fast — reactive |
| 51+ | Borderline impossible — mythic |

### Gap Position
- Gap position on the line is **randomized each time** but never within 10% of the screen edge — always reachable in theory
- At score 30+, gap position can change mid-bounce on a new line (not the same line — that would feel unfair)

### Multiple Lines (Advanced Mode — unlocked at score 50 ever achieved)
- Two lines on screen simultaneously, both moving at different speeds
- Ball must pass through both in one drop
- Gap on second line is partially obscured until ball is close — adds prediction challenge

---

## 5. SCREENS & UI

### 5.1 Home Screen

- **Background:** Deep dark — near black. Not pure black (#0A0A0F).
- **Center:** The game title "BEAT THE LINE" in a heavy geometric font — white, no drop shadow
- **Below title:** Your all-time best score. Large. Impossible to miss.
- **Below score:** "TAP TO PLAY" — pulsing slowly. Not blinking. Pulsing.
- **No other buttons on this screen.** No settings icon in the corner. No social buttons. Nothing. Clean.
- Settings accessible by swiping up from bottom

### 5.2 Game Screen

```
┌─────────────────────────┐
│                         │
│   HIGH: 47    NOW: 12   │  ← top bar, minimal
│                         │
│                         │
│           ●             │  ← ball falling
│                         │
│   ════════  ════════    │  ← line with gap, bouncing
│                         │
│                         │
│                         │
└─────────────────────────┘
```

- No unnecessary elements
- High score top left, current score top right
- Ball is white circle — 18px diameter
- Line is white — 3px height
- Gap is simply the absence of line
- Background stays dark throughout
- At score 20+, background very slowly shifts from near-black to dark red — almost imperceptible but subconsciously stressful

### 5.3 Game Over Screen

- Slides up from bottom, covers bottom 60% of screen
- Shows: **YOUR SCORE** (huge, centered)
- Below: **BEST: XX** (if new best, "BEST: XX 🔥 NEW!" with a pulse)
- Two buttons: **PLAY AGAIN** (primary, full width) and **HOME** (text link, small)
- Optional: Rewarded ad button — "Watch ad for one extra life" — appears only once per session and only after score 5+
- No share button shoved in your face. Optional share accessible via long press on score.

### 5.4 Settings Screen (Swipe up from home)

- Sound ON/OFF
- Haptic feedback ON/OFF
- Theme selector (if cosmetics unlocked)
- Remove Ads purchase
- That's it. Nothing else.

---

## 6. SCORING SYSTEM

- Each successful pass = +1 point
- **Combo system:** 5 consecutive clean passes (ball passes dead center of gap) = "CLEAN x5" bonus shown on screen — no extra points, just acknowledgment. This rewards skillful play without changing the core balance.
- **Personal best** is stored locally AND in cloud (Google Play / Game Center)
- Global leaderboard — top 100 all time. Refreshes weekly. Weekly winner gets a cosmetic crown on their score bubble.

---

## 7. COSMETICS & MONETIZATION

### Free
- Default white ball, white line, dark background

### Unlockable via coins (earned by playing)
- **Ball skins:** Fire ball, neon ball, ghost ball, pixel ball, rainbow trail ball
- **Line colors:** Neon green, electric blue, blood red, gold
- **Background themes:** City skyline silhouette, space, sunset gradient

### Premium ($1.99 one time)
- Remove all ads
- Unlock "Prestige" ball skin (animated, exclusive)

### Rewarded Ads
- One extra life per session (one chance to continue after death)
- 2x coins for 5 minutes
- **Never forced. Never between every round. Never before round 5.**
  Forced ads kill hypercasual games. Every ad is a player's choice.

### Coin Economy
- +1 coin per point scored
- Skins cost 500–2000 coins
- Players who play 10 minutes a day unlock something new every 3–4 days — this is the engagement loop

---

## 8. RETENTION MECHANICS

### Daily Streak
- Play once a day = streak counter
- Day 7 streak = exclusive ball skin
- Day 30 streak = permanent "Veteran" badge on leaderboard name
- Miss a day = streak resets. No mercy. The harshness is the point.

### Personal Challenge System
- Game quietly tracks your average: "Your average is 18. Today's challenge: beat 25."
- Shown on home screen below high score
- Completing it = coin bonus
- This is more motivating than generic daily challenges because it's personal

### Weekly Tournament
- Score as high as possible. Top 10% of players that week get a cosmetic reward.
- No entry fee. No pay to win. Just play.

---

## 9. SOUND DESIGN

Sound is 40% of what makes a hyper-casual game addictive. Do not use free asset packs.

| Event | Sound |
|---|---|
| Ball drop | Soft whoosh — air moving |
| Successful pass | Clean high-pitched ding — satisfying, not cutesy |
| Combo (5 clean) | Deeper resonant chime — feels special |
| Collision/death | Low thud — visceral, weighty |
| New high score | Rising tone that peaks — dopamine trigger |
| Line speed increase | Barely audible low drone — subconscious tension builder |

All sounds must work with phone on silent via haptic equivalents:
- Pass: short light tap
- Death: one strong pulse
- New best: double pulse + long vibration

---

## 10. TECHNICAL STACK (Flutter)

| Component | Package/Approach |
|---|---|
| Game Loop | `flame` engine — handles delta time, game loop, component system |
| Animations | `flutter_animate` for UI, Flame's built-in for game objects |
| Local Storage | `hive` — fast, local, no setup |
| Cloud Leaderboard | `games_services` — Google Play Games + Apple Game Center |
| Ads | `google_mobile_ads` |
| In-App Purchase | `in_app_purchase` |
| State Management | `riverpod` |
| Haptics | `flutter_haptic_feedback` |
| Audio | `flame_audio` |

### Architecture

```
lib/
├── main.dart
├── game/
│   ├── beat_the_line_game.dart     ← Flame game root
│   ├── components/
│   │   ├── ball.dart               ← Ball physics + animation
│   │   ├── line.dart               ← Line + gap logic
│   │   └── score_display.dart      ← HUD overlay
│   └── managers/
│       ├── difficulty_manager.dart ← Speed + gap size logic
│       └── audio_manager.dart      ← All sound triggers
├── screens/
│   ├── home_screen.dart
│   ├── game_over_screen.dart
│   └── settings_screen.dart
├── data/
│   ├── score_repository.dart       ← Local + cloud sync
│   └── cosmetics_repository.dart
└── services/
    ├── ad_service.dart
    └── iap_service.dart
```

---

## 11. LAUNCH STRATEGY

### Pre-launch
- Record 6 gameplay clips: 3 showing near misses, 2 showing insane high scores, 1 showing a death at score 1. Post on Instagram Reels and YouTube Shorts. No commentary. Just gameplay + sound.
- The rage of dying at score 1 after a near miss at score 50 is inherently shareable.

### ASO (App Store Optimization)
- Title: Beat the Line — Tap & Score
- Keywords: reflex game, one tap game, timing game, hypercasual, arcade
- Icon: White ball mid-pass through a gap on pure black. Nothing else.
- Screenshots: Show score 47 with near-miss moment. Show game over at score 3. Show leaderboard.

### Soft Launch
- Launch in India + one English-speaking market simultaneously
- India first because zero marketing cost via organic sharing, massive mobile gaming audience, and the game requires no language

---

## 12. SUCCESS METRICS

| Metric | Target (Month 1) |
|---|---|
| Day 1 Retention | >40% |
| Day 7 Retention | >20% |
| Session Length | >3 minutes average |
| Sessions Per Day | >4 |
| Ad Revenue Per DAU | $0.03–0.08 |
| Conversion to Remove Ads | >4% |

A game hitting these numbers with 10k DAU generates $300–800/month passively. At 100k DAU — real money.

---

## 13. WHAT MAKES THIS DIFFERENT FROM EVERY OTHER TIMING GAME

- **The score is always visible.** Always. Even during play. Seeing your own high score while playing a new run creates constant internal pressure.
- **Death freeze.** That 0.3 second freeze before game over is stolen from the best fighting games. It makes death feel meaningful, not cheap.
- **No lives system.** You don't "run out." You just play again. Infinite attempts with zero friction.
- **The background shifts color.** Almost invisible, but subconsciously stressful. Players can't articulate why high scores feel more tense — this is why.
- **One rewarded ad per session maximum.** Players trust a game that doesn't abuse them.
