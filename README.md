# UNO GAMES — Offline Flutter UNO (`uno/`)

![Flutter](https://img.shields.io/badge/Flutter-Native%20Mobile-02569B?logo=flutter&logoColor=white)
![Dart SDK](https://img.shields.io/badge/Dart-%5E3.13.5-0175C2?logo=dart&logoColor=white)
![Modes](https://img.shields.io/badge/Modes-Classic%20%7C%20Special-FF9800)
![Tests](https://img.shields.io/badge/Tests-56%20Passing-2EA44F)

An offline, feature-rich native Flutter recreation of **UNO** in [`uno/`](uno), featuring **2–4 player** Human vs. CPU matches, **Classic (108-card)** and **Special (115-card)** rule sets, **individually configurable CPU intelligence levels (`0%–100%`)**, **toggleable gameplay hints**, **21 synthesized/asset audio cues**, responsive portrait table layouts, and automatic match state persistence.

> **Inspiration Note:** This Flutter game is inspired by the original web version in [`uno_web/`](uno_web), rebuilt from the ground up in [`uno/`](uno) with a modular Dart game engine, fair strategic CPU AI, mobile-first HUD, and persistent preferences.

---

## Key Features

### Game Modes & Rules
- **Flexible Match Setup:** Choose **2 to 4 players** (Human vs. 1–3 CPUs) and target goal points (**100, 200, 300, 400, or 500 PTS**).
- **Classic Mode (108 Cards):** Official deck distribution with Number cards (`0–9`), **Skip**, **Reverse** (behaves as Skip in 2-player mode), **Draw Two (`+2`)**, **Wild**, and **Wild Draw Four (`+4`)**, plus automatic discard-pile recycling and fair **1-card UNO call + 2-card penalty** enforcement for both human and CPU players.
- **Special Mode (115 Cards):** Includes all Classic cards plus **7 Special Wild Action Cards**:
  - **True Sight** — Temporarily reveals a chosen opponent's hand.
  - **One For Me** — Forces you to draw 1 card.
  - **Devil Deal** — Chains Reverse + Skip + targeted `+2`.
  - **Charity** — Hand 2 cards of your choice to a targeted opponent.
  - **Targeted Draw 2** — Forces a selected opponent to draw 2 cards while keeping play moving.
  - **Eliminate Player** — Removes a targeted opponent from the current round.
  - **Frozen Color** — Locks the active color and skips the next turn until play returns to the caster.
- **Mode-Specific Tutorial (`?`):** Displays **10 Classic pages** in Classic mode and **15 full pages** in Special mode directly inside the options flow.
- **UNO X Slot:** Reserved (`COMING SOON`) in the Mode Selection screen for future rule expansion.

### Individual CPU Intelligence System (`0%–100%`)
- **Per-CPU Sliders:** Expand **CPU INTELLIGENCE** on the Mode Selection screen to configure **Player 2**, **Player 3**, and **Player 4** independently from `0%` to `100%` (automatically adapting when switching between 2, 3, and 4 players).
- **Live In-Game Indicators:** Opponent nameplates display each CPU's configured intelligence right on the gameplay table (e.g., `PLAYER 2 (4%)`, `PLAYER 3 (50%)`, `PLAYER 4 (98%)`).
- **Strictly Fair Evaluation:** Driven by [`CpuDecisionEvaluator`](uno/lib/cpu/cpu_decision_evaluator.dart) and [`CpuAi`](uno/lib/cpu/cpu_ai.dart) using only public table state and each CPU's own hand—never peeking at hidden hands or future draw-pile cards:
  - **`0%`:** Random legal play with higher chance of missed UNO calls.
  - **`25%–75%`:** Progressive softmax rationality weighting across card efficiency, color control, action conservation, and threat defense.
  - **`100%`:** Optimal visible strategy—saves Wild/Wild Draw Four until needed, counters low-card threats, selects dominant Wild colors, targets the highest-risk opponent, gives away low-synergy cards in Charity, and reliably calls UNO.

### Hint Toggle, Audio & Persistence
- **Settings Hint Toggle (`HINT ON` / `HINT OFF`):** Accessible from the top-right Settings gear button alongside SFX and Music controls:
  - Turning **Hints OFF** removes the yellow blinking highlight on playable bottom cards and the Draw Pile, and disables the pulsing size-reminder animation on the UNO **`1`** button when reaching 1 card—while keeping legal card taps, UNO calling, and 2-card penalty rules fully active.
- **Audio Engine ([`AudioService`](uno/lib/audio/audio_service.dart)):** Dedicated looping background music and 8-voice SFX pool covering 21 sound events with independent SFX/Music mute toggles and volume sliders.
- **Full Persistence ([`SettingsStore`](uno/lib/settings/settings_store.dart), [`MatchStateStore`](uno/lib/settings/match_state_store.dart)):** Persists audio preferences, Hint state, CPU intelligence percentages, and mid-game match snapshots (restoring interrupted rounds seamlessly on relaunch).

### Responsive Gameplay & Navigation
- **Dynamic Safe-Area Table ([`GameScreen`](uno/lib/presentation/screens/game_screen.dart)):** Automatically fits large card hands across bottom, top, left, and right seats without overlap across varied Android aspect ratios.
- **Clean HUD & Controls:** Compact `UNO KING` header (`Players | Mode | Goal PTS`), live Draw/Discard card-count badges, active color/freeze indicator, animated turn-direction arrows, round scoreboard, and Android system **Back** support (step-by-step menu navigation + in-game pause/exit confirmation).

---

## Project Architecture (`uno/`)

```text
uno/
├── assets/
│   ├── audio/                        # Looping game music + 20 SFX clips (.mp3)
│   ├── cards/                        # Classic & Special card faces, backs, shadows, highlights
│   ├── fonts/                        # bpreplaybold.ttf UI typography
│   └── images/                       # Menus, buttons, tutorial sheets, status icons
├── lib/
│   ├── main.dart                     # App entrypoint
│   ├── audio/
│   │   └── audio_service.dart        # Music + pooled SFX playback & volume/mute state
│   ├── core/
│   │   ├── configuration/
│   │   │   └── game_config.dart      # Player count, goal points, mode, per-CPU intelligences
│   │   ├── constants/
│   │   │   └── game_constants.dart   # Stage geometry, timings, limits, goal presets
│   │   └── theme/
│   │       └── uno_theme.dart        # Typography & color tokens
│   ├── cpu/
│   │   ├── cpu_ai.dart               # Intelligence-scaled decision selection (0%..100%)
│   │   └── cpu_decision_evaluator.dart # Public-state heuristics (cards, color, targets, charity)
│   ├── engine/
│   │   ├── game_controller.dart      # Complete async match loop, rules, UNO timer & snapshots
│   │   ├── deck/                     # 108 Classic / 115 Special builder & discard recycling
│   │   ├── events/                   # Typed UI & audio event stream
│   │   ├── models/                   # CardModel, PlayerState, TurnState, MatchState
│   │   ├── rules/                    # Legal move matching (MatchEvaluator)
│   │   ├── scoring/                  # Hand point totals & goal winner resolution
│   │   └── turns/                    # Clockwise/counter-clockwise & elimination turn routing
│   ├── presentation/
│   │   ├── app/                      # Root UnoApp lifecycle, persistence & Back handler
│   │   ├── cards/                    # Animated 3D-scale card flip & blink highlight widget
│   │   ├── overlays/                 # Color picker, action banners, guide pill, scoreboard, exit
│   │   ├── screens/                  # Main menu, options/tutorial, gameplay table, results
│   │   └── widgets/                  # Responsive stage, seat HUDs, UNO badge, SettingsHud
│   └── settings/
│       ├── match_state_store.dart    # Mid-match JSON snapshot persistence
│       └── settings_store.dart       # SharedPreferences store for audio, hints & CPU sliders
└── test/
    ├── cpu/                          # CPU intelligence monotonicity, fairness & match tests
    ├── engine/                       # Rules, special cards, edge cases, fairness & snapshots
    ├── presentation/                 # CPU UI, Hint toggle, gameplay widgets & responsive layout
    ├── services/                     # Audio & SettingsStore unit tests
    └── widget_test.dart              # End-to-end navigation & mode-specific tutorial tests
```

---

## Tech Stack & Dependencies

Defined in [`uno/pubspec.yaml`](uno/pubspec.yaml):

| Package / Tool | Version | Purpose |
| :--- | :--- | :--- |
| **Flutter SDK** | Material / Dart `^3.13.5` | Cross-platform native UI & animations |
| [`audioplayers`](uno/pubspec.yaml) | `^6.1.0` | Offline background music & pooled sound effects |
| [`shared_preferences`](uno/pubspec.yaml) | `^2.3.5` | Persistent settings, CPU intelligences & match snapshots |
| [`flutter_lints`](uno/pubspec.yaml) | `^6.0.0` | Static analysis & code quality rules |

---

## Getting Started

All Flutter commands run from inside the [`uno/`](uno) directory:

### 1. Install Dependencies
```bash
cd uno
flutter pub get
```

### 2. Run on Connected Device
```bash
flutter devices
flutter run
```

### 3. Build Android APK
```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release
```

---

## Quality & Verification

The [`uno/`](uno) test suite includes **56 automated tests** across 12 test files:

```bash
cd uno
flutter analyze --no-pub
flutter test --no-pub
```

**Test Coverage Breakdown:**
- **CPU AI & Snapshots:** [`cpu_intelligence_test.dart`](uno/test/cpu/cpu_intelligence_test.dart)
- **Game Engine & Rules:** [`game_engine_test.dart`](uno/test/engine/game_engine_test.dart), [`special_cards_test.dart`](uno/test/engine/special_cards_test.dart), [`edge_cases_audit_test.dart`](uno/test/engine/edge_cases_audit_test.dart), [`fairness_audit_test.dart`](uno/test/engine/fairness_audit_test.dart), [`match_persistence_test.dart`](uno/test/engine/match_persistence_test.dart)
- **UI, Settings & Layout:** [`cpu_intelligence_ui_test.dart`](uno/test/presentation/cpu_intelligence_ui_test.dart), [`hint_toggle_test.dart`](uno/test/presentation/hint_toggle_test.dart), [`gameplay_widget_test.dart`](uno/test/presentation/gameplay_widget_test.dart), [`responsive_layout_test.dart`](uno/test/presentation/responsive_layout_test.dart), [`settings_audio_test.dart`](uno/test/services/settings_audio_test.dart), [`widget_test.dart`](uno/test/widget_test.dart)
