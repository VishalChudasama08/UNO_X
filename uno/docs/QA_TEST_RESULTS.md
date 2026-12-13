# QA Test Results

**Date:** 2026-12-13  
**Flutter SDK (Test/Build Host):** Local Flutter Windows SDK  
**Physical Android Device:** `VG45XKGMSKXSZTDI` (Realme 6 `RMX2001`, Android 11, `1080×2400`)

---

## 1. Automated Static Analysis & Tests

| Check | Command | Result | Scope |
|---|---|---|---|
| **Audio Static Analysis** | `flutter analyze --no-pub lib/audio/audio_service.dart test/services/audio_overlap_test.dart` | **0 issues** (`4.8s`) | Modified audio service & overlap test suite after final edit |
| **Full Static Analysis** | `flutter analyze --no-pub` | **0 errors, 0 warnings** (`23` pre-existing `info`s: `22` `material.dart` deprecations + `1` `use_null_aware_elements` in untouched files) | Entire `uno/lib/` & `uno/test/` |
| **Full Unit & Widget Suite** | `flutter test --no-pub` | **67 / 67 passed** (`15s`) | All 14 test files incl. `test/services/audio_overlap_test.dart` (`6` tests: non-stealing SFX contexts, rapid overlap without cutoff, oldest-only eviction on pool exhaustion, 4-game loop leak check, independent mute/volume, pause/resume lifecycle) |

### Test Coverage Breakdown
- **Deck & Reshuffle:** 108-card Classic deck, 115-card Special deck, point values, discard-to-draw recycling.
- **Rules & Turn Order:** Number `0` matching, wild/special matching, 2-player Reverse acting as Skip, eliminated player skipping, round scoring, goal detection, CPU intelligence levels `0%–100%`.
- **Special Cards:** `eliminatedplayer`, `charity`, `targeteddraw2`, `frozencolor`, plus full simulated 2-player and 4-player `CLASSIC` & `SPECIAL` matches to completion.
- **UI & Audio/Settings:** `SharedPreferences` persistence for SFX/Music toggles and volumes, 21-asset `GameSound` mapping, 6 audio overlap/focus/lifecycle tests via recording `AudioBackend`, Main Menu -> Options -> Tutorial 1–15 navigation, 4-player `GameScreen` + `ColorPickerOverlay` + `ExitDialog`, and `ResultScreen`.

---

## 2. Physical Android Device Verification (`VG45XKGMSKXSZTDI` — `RMX2001`, Android 11)

| Milestone | Verification | Observed Outcome |
|---|---|---|
| **Release Build & Install** | `flutter build apk --release --android-skip-build-dependency-validation --target-platform android-arm64` (`17.5 MB`), `adb install` | Installed & cold-started cleanly (`com.uno.uno`, `2,401 KB` Dalvik Heap after gameplay). |
| **Audio Focus & Mixer Concurrency** | `dumpsys audio` + `dumpsys media.audio_flinger` during Classic dealing & Special dealing | `com.uno.uno` music held `AUDIOFOCUS_GAIN` (`loss: none`, `USAGE_GAME`/`CONTENT_TYPE_MUSIC`); up to **`7–8` concurrent active tracks** mixed in `AudioFlinger` while music `Track 3596` stayed continuously active (`yes`). |
| **Multi-Match & Both Modes** | Match 1 (`Classic` 2P `100 PTS` to `GAME OVER` `PLAYER 2: 110 PTS`), Match 2 (`Classic` 3 rounds to `72 PTS` + Back pause dialog + Confirm exit to Menu), Match 3 (`Special` / UNO-X with `Frozen Color` + special cards) | Single BGM `Track 3596` remained unbroken across rapid taps, card deals, round scores, Match 1 `GAME OVER`, Back/Exit-to-menu, and Special match startup (`logcat` showed 0 `Audioplayers`/`SoundPool`/`flutter` errors). *(Note: automated ADB verification inspected `AudioFlinger`, `dumpsys audio`, and `logcat` telemetry; subjective speaker listening rests on the user.)* |
| **App Lifecycle Pause/Resume** | `KEYCODE_BACK` Exit dialog; `KEYCODE_HOME` -> `am start` resume | Back pause dialog kept BGM active inside app; `KEYCODE_HOME` paused hardware tracks (`11 Tracks of which 0 are active`); returning to app resumed the same BGM `Track 3596` cleanly (`11 Tracks of which 1 are active`, `loss: none`). |
