# ⭐ Teach Twinkle — Task 2

> *A tiny star named Twinkle fell from the sky. Help Twinkle learn five words about Earth.*

A polished, preschool-first vocabulary learning activity built with **Flutter Web**, designed specifically for children aged **3–5 years**.

---

## 🌐 Live Demo

**[https://romal20.github.io/sprout-teach-twinkle/](https://romal20.github.io/teach-twinkle/)**

Open in any modern browser. No installation required.

---

## 📖 The Experience

```
Child opens app
    ↓
Welcome screen — Twinkle floats, stars sparkle
    ↓
One-time instructions screen (shown only on first play)
    ↓
Game starts — random 5 objects from a catalog of 50+
    ↓
Child sees object → taps it
    ↓
Vocabulary word is spoken clearly ("Apple", "Dog", "Car"...)
    ↓
Twinkle reacts with heart eyes 💛
    ↓
One star fills
    ↓
Next object appears
    ↓
After 5 words:
⭐ ⭐ ⭐ ⭐ ⭐
"Twinkle learned 5 things today!"
[Teach Twinkle Again]
```

---

## 🎯 Design Principles

Every decision in this app was made with one question: **"Is this right for a 3–5 year old?"**

| Principle | Implementation |
|-----------|---------------|
| **One action on screen** | Only the object card is tappable during gameplay |
| **No failure states** | There are no wrong answers. Every tap is celebrated |
| **Immediate feedback** | TTS speaks the word the moment the tap registers |
| **No reading required** | Large emoji/images communicate everything visually |
| **No timers or pressure** | Child controls the pace entirely |
| **Simple completion** | 5 stars + happy Twinkle. No badges, no scores, no rankings |
| **Audio locks interaction** | Next tap is only possible after the word is fully spoken |
| **Age-appropriate rewards** | Stars children can see filling up. Nothing abstract |

---

## ✨ Features

### Twinkle — The Star Character
- **Lottie animations** with 3 emotional states:
  - `happy_twinkle_star.json` — idle, welcoming, listening
  - `star_with_hearteyes.json` — celebrates every correct tap
  - `sad_star.json` — gently sleepy during inactivity
- **Flutter-layer animations** always active regardless of Lottie:
  - Gentle floating (up/down loop, 2.2s)
  - Breathing scale (1.0 → 1.08, 2.8s)
  - Pulsing glow halo that brightens with each star earned
  - Sparkle burst on tap (10 animated particles)
  - Blink animation (random, 2–5s interval)
- **Polished fallback** — if Lottie fails to load, a fully animated CustomPaint star renders instead. Twinkle is **never blank**.

### Object Catalog
- **50+ child-friendly objects** across 5 categories:
  - 🍎 Food (apple, banana, cake, ice cream...)
  - 🐶 Animals (dog, cat, duck, elephant, lion...)
  - 🌸 Nature (leaf, flower, sun, moon, rainbow...)
  - 🚗 Vehicles (car, bus, train, airplane, rocket...)
  - 🪑 Household (cup, book, ball, clock, umbrella...)
- **5 unique objects randomly selected** every session — no repeats within a session
- **Session feels fresh** on every play

### Text-to-Speech (Vocabulary Only)
- Speaks **only the vocabulary word** — no extra sounds, no reactions
- Uses `flutter_tts` with `awaitSpeakCompletion(true)` on native
- Web-safe: uses `setCompletionHandler` callback pattern on Flutter Web
- **Interaction is locked** until the word is fully pronounced
- Clear, unhurried speech rate (0.42) appropriate for young listeners
- Language: `en-US`, slight pitch lift (1.05) for a friendly voice

### Progress System
- 5 animated stars at the top of the screen
- Each star pops in with elastic scale animation when earned
- Pulsing gold glow on filled stars
- Empty stars are visible (white outline) — child can see how many remain

### Responsive Layout
Three breakpoints for any screen size:

| Breakpoint | Layout | Twinkle | Card |
|-----------|--------|---------|------|
| Mobile `< 600px` | Vertical stack | 140dp | Full width |
| Tablet `600–960px` | Vertical, larger | 180dp | 380dp max |
| Desktop `≥ 960px` | **Side-by-side** Twinkle + card | 220dp | 440dp max |

### Inactivity Handling
- After **20 seconds** of no interaction: Twinkle becomes drowsy (sad Lottie, dimmed)
- After **30 seconds**: full sleep state with overlay
- Wake up: tap anywhere → Twinkle back to happy immediately
- Progress is always preserved through sleep/wake cycles

---

## 🏗️ Project Structure

```
lib/
├── main.dart                    # Entry point — MultiProvider setup
├── app.dart                     # MaterialApp + theme + AnimatedSwitcher router
│
├── constants/
│   ├── colors.dart              # SproutColors design tokens
│   ├── durations.dart           # All animation timing constants
│   └── teach_objects.dart       # 50+ object catalog + pickSessionObjects()
│
├── models/
│   ├── app_state.dart           # AppState enum (intro → instructions → teaching → completion)
│   └── teach_object.dart        # TeachObject data class (id, label, emoji, assetPath, cardColor)
│
├── controllers/
│   └── teach_controller.dart    # ChangeNotifier — all game state + session persistence
│
├── services/
│   ├── tts_service.dart         # flutter_tts wrapper — speakWord(), completion handler
│   ├── audio_service.dart       # audioplayers wrapper — chime, lullaby
│   └── analytics_service.dart   # debugPrint event logger (Firebase-ready)
│
├── screens/
│   ├── intro_screen.dart        # Welcome screen with Twinkle + floating stars
│   ├── instruction_screen.dart  # One-time how-to-play (4 step cards)
│   ├── game_screen.dart         # Main gameplay — stars, Twinkle, object card
│   └── completion_screen.dart   # 5-star celebration — no badges, no rankings
│
└── widgets/
    ├── twinkle_widget.dart       # Lottie + Flutter fallback star character
    ├── object_card.dart          # Tappable vocabulary card (image + large word)
    ├── star_progress_bar.dart    # Animated 5-star progress row
    ├── feedback_banner.dart      # "Great Job!" pop-in banner (yellow, brief)
    ├── night_sky_background.dart # CustomPaint night sky — gradient, moon, 55 stars
    ├── confetti_painter.dart     # 60-piece falling confetti CustomPainter
    ├── kiddo_button.dart         # Large 3D-press button with drop shadow
    └── ...other widgets
```

---

## 🔄 State Machine

```
AppState.intro
    │ onStartTapped()
    ▼
AppState.instructions  ←── (first time only, then skipped)
    │ onInstructionsContinue()
    ▼
AppState.teaching  ◄──────────────────────────────────┐
    │ onObjectTapped() × 5                             │
    │                     30s idle                     │
    ▼                        ▼                         │
(glowLevel++)          AppState.sleeping               │
    │                        │ tap                     │
    │ glowLevel == 5          └──────────────────►    │
    ▼                      onWakeUp()                  │
AppState.completion                                    │
    │ onCompletionShown()                              │
    ▼                                                  │
AppState.done                                         │
    │ onReplayTapped() ────────────────────────────────┘
    │ onGoHome() ──────────────────────► AppState.intro
```

---

## 🎨 Design Tokens

```dart
// Night sky
backgroundBase:   #0D1B2A  (deep navy)
backgroundLight:  #1A237E  (indigo)

// Stars
starFilled:       #FFD54F  (bright gold)
starGlow:         #FFEC02  (intense yellow glow)
starEmpty:        white @ 90% alpha

// Text on dark
warmText:         #FFF9C4  (warm cream)
darkText:         #3E2723  (deep brown)

// Interactive
buttonPrimary:    #FF7043  (warm coral-orange)
correctGlow:      #00E676  (bright green on correct tap)
```

---

## 🚀 Running Locally

### Prerequisites
- Flutter ≥ 3.22.0
- Chrome browser

### Commands

```bash
cd task2/sprout_teach
flutter pub get
flutter run -d chrome
```

For a release build:
```bash
flutter build web --release --base-href "/sprout-teach-twinkle/"
```

---

## 🧪 Tests

Property-based tests covering all critical behaviours:

```bash
flutter test
```

| Test file | Property | What it checks |
|-----------|----------|---------------|
| `twinkle_upper_half_test.dart` | P1 | Twinkle.center.dy < viewport.height × 0.5 |
| `no_overflow_test.dart` | P2 | No horizontal overflow at widths 320–1280px |
| `teach_controller_test.dart` | P4, P9, P10, P11 | State machine correctness |
| `sleep_preserves_glow_test.dart` | P8 | Glow preserved through sleep/wake |
| `background_tap_test.dart` | P5 | Background tap never moves the object |
| `audio_interruption_test.dart` | P7 | Only latest audio clip plays |

---

## 📦 Dependencies

```yaml
provider: ^6.1.2          # State management
audioplayers: ^6.1.0      # Audio playback (chime, lullaby)
lottie: ^3.1.2            # Twinkle character animations
shared_preferences: ^2.3.2 # Session count persistence
google_fonts: ^6.2.1      # Nunito font
flutter_tts: ^4.2.0       # Text-to-speech vocabulary pronunciation
```

---

## 🚢 Deployment

Deployed automatically via **GitHub Actions** on every push to `master`:

1. Flutter 3.44.2 is set up on Ubuntu
2. `flutter pub get` installs dependencies
3. `flutter build web --release --base-href "/sprout-teach-twinkle/"` builds
4. `build/web/` is deployed to GitHub Pages

**Workflow file:** `.github/workflows/deploy.yml`

**Live URL:** https://romal20.github.io/sprout-teach-twinkle/

---

## 🐛 Known Issues Fixed

| Issue | Root Cause | Fix Applied |
|-------|-----------|------------|
| Grey box where Twinkle should be | `twinkle_star.json` was a placeholder, not a real Lottie file | Removed from use; `happy_twinkle_star.json` is now primary idle asset with CustomPaint fallback |
| Page was scrollable | `SingleChildScrollView` nested inside `Expanded` + `ConstrainedBox.minHeight` created height conflict | Removed all scroll views; pure `Column + Expanded + Flexible` hierarchy |
| TTS overlap on web | `awaitSpeakCompletion(true)` is a no-op on Flutter Web | Web path uses `setCompletionHandler` callback to sequence speech |
| Extra audio (Woof!, Yummy!) | TTS was speaking word + reaction phrase | Now speaks **only** the vocabulary word |
| Interaction before TTS done | No lock after tap | `_audioLocked = true` until `onDone` callback fires |
| Narrow layout on desktop | Fixed `maxWidth: 420dp` column | LayoutBuilder with 3 breakpoints; desktop uses side-by-side Row |
| Badge/Trophy/Earth Explorer | Not age-appropriate for 3–5 | Replaced with simple 5 stars + "Twinkle learned 5 things today!" |

---

## 📝 Design Rationale

**Why vocabulary word only (no Woof/Yummy)?**
The learning goal is vocabulary acquisition. When a child hears "Apple" they form the word-object connection. When they hear "Yummy!" they form a sound association that competes with the word. For ages 3–5 the primary TTS output should be the **target vocabulary item only**.

**Why no badge/achievement system?**
Children aged 3–5 do not understand abstract achievement titles ("Earth Explorer"), badge systems, or star ratings. They understand: "I did it!" and seeing stars fill up. The completion screen was simplified to exactly that.

**Why block interaction during TTS?**
At speech rate 0.42 (~2.5s for a two-syllable word), a child can easily tap again before the word finishes. This would stack TTS calls causing overlap. The `_audioLocked` flag ensures one clean, complete pronunciation per object.

**Why random object selection?**
Preschool children replay apps many times. Random selection from 50+ objects means each session feels new, maintaining engagement across dozens of play sessions.
