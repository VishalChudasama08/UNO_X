# Implementation Plan

## Phase A — Workspace & Reference Audit (Current)
- [x] Verify workspace root (`uno_x/`, `uno_web/`, no existing `uno/`).
- [x] Reverse-engineer `uno_vertical/` (`index.html`, `css/main.css`, `js/*.js`) and compare with `uno_vertical/uno/`.
- [x] Measure and catalog all original assets and audio files.
- [x] Author all 11 Phase A docs in `uno/docs/`.

## Phase B — New Flutter Foundation
- Create `uno/` with `flutter create --org com.uno --project-name uno uno`.
- Configure Android `AndroidManifest.xml` (`android:label="UNO"`, portrait orientation default, offline permissions only).
- Copy permitted original assets into `uno/assets/` (`images/`, `cards/`, `sprites/`, `audio/`, `fonts/`), handling `bpreplaybold` font conversion/loading so Flutter renders `bpreplaybold` faithfully.
- Configure `pubspec.yaml` (`audioplayers`, `shared_preferences`, `flutter_lints`).
- Establish directory skeleton (`core/`, `engine/`, `cpu/`, `presentation/`, `audio/`, `settings/`).
- Build and install smoke test on physical device `VG45XKGMSKXSZTDI`.

## Phase C — Core Game Engine (Pure Dart)
- Implement `CardModel`, `CardColor`, `CardType` (Classic + all 7 Special cards), `DeckBuilder` (108 / 115 cards), `PlayerState`, `TurnState`.
- Implement `MatchEvaluator`, `DiscardResolver`, `TurnQueueItem`, `TurnOrderResolver`, `FrozenColorTracker`, `RoundScorer`.
- Implement `CpuAi` (random legal card selection, color heuristic + wild-only fallback, fewest-card opponent targeting, random 2-card Charity selection).
- Implement `GameController` state machine driving both `CLASSIC` and `SPECIAL` modes.
- Write comprehensive unit tests covering every rule, special card, edge case, and full simulated matches; pass `flutter test`.

## Phase D — Original Visual Interface
- Implement `MainMenuScreen` (`logo_p`, `button_play`, `background_p`, `SettingsDrawer`).
- Implement `OptionsScreen` (Page 1: Players/Goal/Mode steppers; Page 2: Card Theme flip preview + Start; Page 3: 15-page Tutorial viewer).
- Implement `GameScreen` table layout (2/3/4 player seats, draw/discard piles, `item_colors` wheel, `item_frozen`, `button_call`/`button_called`, `item_arrow`, `item_player_line` stats).
- Implement `ColorPickerOverlay`, `ActionStatusBanner`, `GuidePill`, `ScoreBoardOverlay`, `ExitDialog`, and `ResultScreen`.
- Capture screenshots on `VG45XKGMSKXSZTDI` and compare side-by-side with `uno_vertical`.

## Phase E — Gameplay Controls & Interactions
- Wire single-tap card play, draw-pile tap when no legal cards exist, Charity 2-card hand selection, Special target aim selection, Wild color selection, UNO `"1"` call button, and all input locking gates (`action`, `animating`, `played`).
- Verify full interactive gameplay on `VG45XKGMSKXSZTDI`.

## Phase F — Animations & Effects
- Implement sequential round-robin dealing (`0.2s` + `flipCard` `0.4s`), card hand fan/re-centering (`0.2s`), discard fly + flip, `0.3s` highlight blinking, player focus scale (`1.3×`), `item_colors` pop + CPU color roulette (`0.1s` × 3 rounds), `item_arrow` rotation (`0.5s`), target reticle slam (`3.0 -> 1.0`), status banner fades, and score count-ups.
- Test animation smoothness and controller disposal on `VG45XKGMSKXSZTDI`.

## Phase G — Audio
- Implement `AudioService` with `music_game.mp3` loop and pooled SFX for all 21 sound assets.
- Persist music/SFX mute and volume settings via `SettingsStore` (`shared_preferences`), adding volume sliders cleanly inside Settings if helpful while keeping original toggle buttons intact.
- Verify offline audio playback and lifecycle pause/resume on `VG45XKGMSKXSZTDI`.

## Phase H — Full QA
- Run `flutter analyze` and full `flutter test` suite (engine + CPU + widget + audio/settings tests).
- Play full 2-player, 3-player, and 4-player matches in both `CLASSIC` and `SPECIAL` modes on `VG45XKGMSKXSZTDI`.
- Capture final comparison screenshots and fix any visual or gameplay discrepancies.

## Phase I — Final Documentation
- Update `PROJECT_STATUS.md` and create `KNOWN_ISSUES.md`, `REFERENCE_PARITY_REPORT.md`, `QA_TEST_RESULTS.md`, and `FINAL_IMPLEMENTATION_REPORT.md`.
