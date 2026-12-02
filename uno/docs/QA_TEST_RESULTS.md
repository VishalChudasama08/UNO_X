# QA Test Results

**Date:** 2026-11-30  
**Flutter Version:** `3.47.7` (Dart `3.13.5`)  
**Physical Android Device:** `VG45XKGMSKXSZTDI` (`1080×2400`)

---

## 1. Automated Static Analysis & Tests

| Check | Command | Result | Scope |
|---|---|---|---|
| **Static Analysis** | `flutter analyze` | **0 issues** (`3.9s`) | Entire `uno/lib/` & `uno/test/` after final edit |
| **Unit & Widget Suite** | `flutter test` | **22 / 22 passed** (`11s`) | `game_engine_test.dart` (10), `special_cards_test.dart` (7 — incl. missed UNO 2-card penalty & timely UNO call), `settings_audio_test.dart` (2), `gameplay_widget_test.dart` (2), `widget_test.dart` (1) |

### Test Coverage Breakdown
- **Deck & Reshuffle:** 108-card Classic deck, 115-card Special deck, point values, discard-to-draw recycling.
- **Rules & Turn Order:** Number `0` matching, wild/special matching, 2-player Reverse acting as Skip, eliminated player skipping, round scoring, goal detection.
- **Special Cards:** `eliminatedplayer`, `charity`, `targeteddraw2`, `frozencolor`, plus full simulated 2-player and 4-player `CLASSIC` & `SPECIAL` matches to completion.
- **UI & Audio/Settings:** `SharedPreferences` persistence for SFX/Music toggles and volumes, 21-asset `GameSound` mapping, Main Menu -> Options -> Tutorial 1–15 navigation, 4-player `GameScreen` + `ColorPickerOverlay` + `ExitDialog`, and `ResultScreen`.

---

## 2. Physical Android Device Verification (`VG45XKGMSKXSZTDI`)

| Milestone | Verification | Observed Outcome |
|---|---|---|
| **App Install & Launch** | `flutter build apk --debug` (`70.3s`), `adb install -r`, `monkey -p com.uno.uno` | Installs & cold-starts cleanly with launcher label `UNO`; zero `flutter:E` or `AndroidRuntime:E` errors in `logcat`. |
| **Main Menu & Settings** | Screenshot `01_main_menu.png`, `07_settings.png` | `background_p.png` fills screen edge-to-edge; `logo_p.png`, `button_play.png`, top-right gear, SFX/Music toggles & sliders render cleanly with white status bar icons. |
| **Options & Tutorial** | Screenshots `02_options1.png`, `03_tutorial.png`, `04_options2.png` | `bpreplaybold` font renders cleanly; Players (`2–4`), Goal (`100–500`), Mode (`CLASSIC`/`SPECIAL`), card flip preview, and Tutorial `1/15` verified. |
| **4-Player SPECIAL & 2-Player CLASSIC Gameplay** | Screenshots `05_game.png`, `06_game_fixed.png`, `09_played.png` | Caught and fixed `PLAYER 4` right-seat text overlap; verified sequential card dealing, corner direction arrows, color indicator, playable card glow highlights, tap-to-play, and CPU turns. |
| **Exit Confirmation Scrim** | Screenshots `08_exit.png`, `10_exit_seamless.png` | Caught `item_pop_p.png` top/bottom margin seam on `9:20` display; fixed via `_OuterPopScrim` and re-verified on device. |
