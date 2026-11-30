# Flutter Architecture Specification

## 1. Design Principles

1. **Pure-Dart Game Engine:** All deck building, card matching, turn queuing, special card effects, CPU AI, scoring, and state-machine transitions live in pure Dart (`lib/engine/` and `lib/cpu/`) with **zero** `package:flutter` imports.
2. **Event-Driven Presentation:** The engine emits typed domain events (`CardDealtEvent`, `CardPlayedEvent`, `CardFlippedEvent`, `StatusBannerEvent`, `ColorPickerRequestedEvent`, `TargetSelectionRequestedEvent`, `CharitySelectionRequestedEvent`, `DirectionChangedEvent`, `RoundEndedEvent`, etc.) paired with async animation/delay hooks so Flutter widgets animate every motion faithfully before advancing the state machine.
3. **Faithful Asset Rendering:** Original PNGs from `uno_vertical/assets/` are rendered at their native aspect ratios using a scaled virtual stage (`768×1024` portrait / `1280×768` landscape via `FittedBox` / `LayoutBuilder` coordinate mapping) so proportions, margins, rotations, and overlaps match the original canvas composition across all Android phone aspect ratios.
4. **Offline & Lightweight:** Minimal dependencies (`audioplayers` for offline SFX/BGM, `shared_preferences` for persisted audio/options settings; `ChangeNotifier` + `ListenableBuilder` for state management — no heavy framework needed).

---

## 2. Directory Structure (`uno/`)

```text
uno/
├── android/                        # Native Android project (label: "UNO")
├── assets/
│   ├── images/                     # Root UI, backgrounds, buttons, icons, tutorial slides
│   ├── cards/                      # All 69 themes1 card PNGs
│   ├── sprites/                    # item_colors.png sprite sheet
│   ├── fonts/                      # bpreplaybold font
│   └── audio/                      # 21 original MP3 files
├── lib/
│   ├── main.dart
│   ├── core/
│   │   ├── constants/              # Stage dimensions, timings, color/score constants
│   │   ├── theme/                  # Colors & bpreplaybold typography helpers
│   │   └── configuration/          # AppScreen enum, GameConfig (players, goal, mode)
│   ├── engine/
│   │   ├── models/                 # CardModel, CardType, CardColor, PlayerState, TurnState
│   │   ├── deck/                   # DeckBuilder (108 Classic / 115 Special), DeckManager
│   │   ├── rules/                  # MatchEvaluator, DiscardResolver, TurnQueueItem
│   │   ├── turns/                  # TurnOrderResolver, FrozenColorTracker
│   │   ├── scoring/                # RoundScorer, MatchStanding
│   │   ├── events/                 # GameEvent sealed hierarchy
│   │   └── game_controller.dart    # Pure-Dart state machine & async step coordinator
│   ├── cpu/
│   │   └── cpu_ai.dart             # Faithful tryAIMove, color pick, target pick, charity pick
│   ├── presentation/
│   │   ├── app/                    # UnoApp root, lifecycle audio observer
│   │   ├── screens/                # PreloaderScreen, MainMenuScreen, OptionsScreen, GameScreen, ResultScreen
│   │   ├── widgets/                # SettingsDrawer, PlayerSeatWidget, ScoreBoardOverlay, ExitDialog
│   │   ├── cards/                  # UnoCardWidget (2-layer face + 3D/scaleX flip + highlight + shadow)
│   │   ├── overlays/               # ColorPickerOverlay, ActionStatusBanner, GuidePill
│   │   └── animations/             # AnimationTimeline / stage tween coordinators
│   ├── audio/
│   │   └── audio_service.dart      # Offline BGM + overlapping SFX pool + mute/volume
│   └── settings/
│       └── settings_store.dart     # SharedPreferences persistence
├── test/                           # Pure-Dart engine/CPU tests + widget tests
├── docs/                           # Phase A-I documentation
└── pubspec.yaml
```

---

## 3. Coordinate Mapping Strategy (Portrait-First Responsive)

Instead of hardcoding raw screen pixels that overflow on narrow (`9:20`) or short (`9:16`) Android phones:
- Render the game table inside an adaptive virtual stage anchored to `768×1024` (portrait) or `1280×768` (landscape):
  - `background_p.png` (or `background.png`) fills the entire physical screen (`BoxFit.cover`) behind safe areas, matching CSS `html { background-size: cover }`.
  - Safe content (`576×900` portrait / `1024×576` landscape) is guaranteed visible within `MediaQuery.padding` (status bar / gesture nav bar).
  - Top-right `button_settings` and its dropdown anchor cleanly inside safe-area top-right (`offset` equivalent).
  - Every card, seat bar, call button, direction arrow, color wheel, status banner, and popup uses exact `uno_vertical` relative offsets inside the scaled stage coordinate space.

---

## 4. Card Rendering & Flip Implementation

Each `UnoCardWidget` faithfully mirrors `createCard()` in `canvas.js` / `game.js`:
- **Shadow layer:** `theme_shadow.png` offset `(+5, +5)` scaled with card flip `scaleX`.
- **Card body:**
  - When face-down: `theme_front.png`.
  - When face-up: `Stack` of `[theme_{color}_bg.png (if colored), faceAsset]` (`100×150` aspect ratio `2:3`).
- **Highlight layer:** `theme_highlight.png` animated between `opacity: 0.5` and `1.0` (`300ms` reverse repeat) when playable or selectable.
- **Eliminated layer:** `theme_eliminated.png` shown when player is eliminated in Special mode.
- **Flip animation:** `scaleX` `1.0 -> 0.0` (`200ms`) swaps back/face, then `0.0 -> 1.0` (`200ms`) — identical `400ms` timing to `flipCard()` / `flipCardCover()`.

---

## 5. Audio Service Architecture

- **BGM player:** Single `AudioPlayer` in `ReleaseMode.loop` playing `assets/audio/music_game.mp3`, respecting `musicEnabled` and `musicVolume`, paused on app background (`AppLifecycleState.paused`/`inactive`) and resumed on `AppLifecycleState.resumed`.
- **SFX playback:** Lightweight pool of `AudioPlayer` instances (e.g., 6–8 players in `PlayerMode.lowLatency`) so rapid overlapping sounds (`sound_card_deal`, `sound_card_flip`, `sound_color_pick`) never cut each other off or leak native Android `MediaPlayer` handles.
- **Zero-network guarantee:** All audio loaded exclusively via `AssetSource`.
