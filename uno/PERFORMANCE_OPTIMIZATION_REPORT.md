# UNO KING — Performance Engineering & Resource Optimization Report

**Project Path:** `UNO_King/uno/`
**Primary Target Device:** Realme 6 (`RMX2001`, Android 11, 4 GB RAM, MediaTek Helio G90T / Mali-G76 MC4)
**Engineering Philosophy:** *"Maximum performance with minimum resources and power"* — preserving 100% of existing Classic, Special, UNO X placeholder, and 0%–100% per-CPU gameplay rules and UI.

---

## 1. Original Architecture

- **Root Shell (`lib/presentation/app/uno_app.dart`, `lib/main.dart`):**
  - Portrait-locked Flutter app (`DeviceOrientation.portraitUp`, `SystemUiMode.edgeToEdge`).
  - `_UnoAppState` owned `SettingsStore`, `MatchStateStore`, `AudioService`, and `GameController`, wrapping `MaterialApp` → `PopScope` → `UnoStage` → `AnimatedSwitcher` across `MainMenuScreen`, `OptionsScreen`, `GameScreen`, and `ResultScreen`.
- **Game Engine (`lib/engine/game_controller.dart`, `lib/engine/**`):**
  - Pure-Dart state machine managing `CLASSIC` (108 cards), `SPECIAL` (115 cards with 7 special wilds), turn queues (`TurnQueueAction`), UNO timers, color roulette, charity/targeting, stalemate handling, and JSON snapshot persistence (`exportSnapshot` / `restoreFromSnapshot`).
  - Emitted UI updates via `onStateChanged` and `onEvent` callbacks.
- **CPU Intelligence (`lib/cpu/cpu_ai.dart`, `lib/cpu/cpu_decision_evaluator.dart`):**
  - Non-peeking heuristic evaluator + softmax selection across `0%–100%` per-CPU skill levels.
- **Audio & Persistence (`lib/audio/audio_service.dart`, `lib/settings/**`):**
  - `AudioService` backed by `audioplayers` (`1` music player + `8` SFX players); `SettingsStore` and `MatchStateStore` backed by `shared_preferences`.

---

## 2. Identified Bottlenecks

1. **Snapshot Serialization & Disk I/O on Every State Tick (P0):** `_UnoAppState._onGameStateChanged()` called `_persistActiveMatch()` on every `_notify()` during active gameplay—including all 28 sequential dealing ticks and ~14 color roulette ticks—re-allocating JSON maps for 108–115 cards and invoking `SharedPreferences.setString` repeatedly.
2. **Root-Level `setState` Rebuilding `MaterialApp` & `UnoStage` (P0):** Every game state notification and `StatusBannerEvent` rebuilt `_UnoAppState` from `MaterialApp` downward.
3. **Audio Lifecycle & Eager Pool Waste (P0):** `AudioService.startMusicLoop()` played `music_game.mp3` at volume `0.0` even when `musicEnabled == false`, `toggleMusic()` muted by volume instead of `pause()`, and `init()` eagerly allocated `9` native `AudioPlayer` instances (`1` music + `8` SFX) with 3 platform calls per SFX.
4. **Heavy `Canvas::saveLayer` Offscreen Passes & Active Pause Tickers (P0):** Baseline gameplay/paused frames executed **8–10 `Canvas::saveLayer` calls per frame** (`Opacity(0.5)` on 3 inactive player seats + `FadeTransition` on active name & every highlighted card) and kept infinite `repeat(reverse: true)` animations ticking behind `ExitDialog`.
5. **Eager Dual `AnimationController`s & Over-Segmented `RepaintBoundary`s Per Card (P1):** Every `UnoCardWidget` (~30–50+ cards) eagerly created 2 `AnimationController`s (`_flipController` + `_blinkController`) and 1 `RepaintBoundary` layer, while `topDrawCard` used `ValueKey('card_${card.id}')` and reconstructed its widget state on every draw.
6. **Polled 80–100 ms `Future.delayed` Loops (P1):** `GameController._delay` and `_waitCancellableDuration` spawned 10–32 sequential `Timer` objects per turn/banner/score delay to poll `_paused`.
7. **Repeated CPU Scans & Uncached Table Layout (P1):** `CpuDecisionEvaluator.scorePlayableCard` rescanned `opponents` and `hand` for every legal card (`O(K × H)`), and `GameScreen` recomputed `_TableGeometry.compute` on every rebuild.
8. **Score Roll-Up & Unreferenced Assets (P2/P3):** `ResultScreen` re-sorted players in `build()` and rebuilt the full leaderboard `Column` per animation frame (`ScoreBoardOverlay` rebuilt full rows); 8 legacy landscape/unused PNG assets (`129.0 KB`) remained bundled.

---

## 3. Changes Implemented

### P0 — Critical CPU, Memory, Battery & Render-Pass Fixes
- **Scoped Engine & Banner Rebuilds:**
  - Extended `ChangeNotifier` in `GameController` so `GameScreen` listens locally via `ListenableBuilder`, avoiding `MaterialApp` / `UnoStage` rebuilds on gameplay ticks.
  - Isolated `StatusBannerEvent` updates into `ValueNotifier<StatusBannerEvent?>` + `ValueListenableBuilder` inside `GameScreen` so banners do not rebuild table cards or player seats.
- **Checkpoint & Coalesced Snapshot Persistence:**
  - Added `GameController.shouldPersistSnapshot` (skips transient `dealing` and 90 ms `rouletteHighlightedColorIndex` ticks) and coalesced consecutive writes in `_UnoAppState._schedulePersistActiveMatch()` (`60 ms` debounce), while keeping immediate flushes on pause dialog and `AppLifecycleState` pause/background transitions.
- **Audio Power & Memory Optimization:**
  - Prevented `AudioService.startMusicLoop()` from starting `music_game.mp3` when muted (`!_musicEnabled` or `_appPaused`); `toggleMusic()` now pauses/resumes `_musicPlayer` cleanly instead of decoding at `0.0` volume.
  - Replaced the eager 8-player SFX pool with a lazy pool capped at `4` players, caching per-player volume and skipping redundant `stop()` / `setVolume()` platform calls when idle or unchanged.
- **Zero-`saveLayer` Alpha & Explicit Pause-Ticker Gating:**
  - Replaced `Opacity(0.5)` in `PlayerSeatChrome` with direct `TextStyle` alpha + `Image.asset(opacity: const AlwaysStoppedAnimation(0.5))`, replaced `FadeTransition` on active player names with direct `TextStyle.color` alpha, and replaced `FadeTransition` on `UnoCardWidget` / `_BlinkingBadge` with native `Image.asset(..., opacity: _blinkController)`.
  - Wrapped the gameplay table in `TickerMode(enabled: !showExitDialog && !controller.isPaused)` and explicitly stopped/disposed blink/pulse controllers when paused (`isPaused` / `blinkEnabled`).

### P1 — Engine, Card State & CPU Optimizations
- **Lazy Card Animation Controllers & Selective Layering:**
  - Made `_flipController` and `_blinkController` in `UnoCardWidget` lazy (created only during an active flip or when `highlighted && blinkEnabled`, and disposed once complete/inactive).
  - Removed per-card `RepaintBoundary` across static cards, kept `RepaintBoundary` selectively on actively blinking cards and once around the entire `GameScreen` table, and stabilized the draw pile key (`const ValueKey('draw_pile_top')`).
- **Pauseable Single-Shot Timers (`_PendingDelay`):**
  - Replaced `80–100 ms` polling loops in `GameController._delay` and `_waitCancellableDuration` with `Stopwatch` + single-shot `Timer` tracking (`_PendingDelay`) that pauses/resumes remaining duration with exact timing and cancels instantaneously on `callHumanUno()`, `stopMatch()`, or `dispose()`.
- **Precomputed CPU Context & Geometry Memoization:**
  - Added `CpuTurnContext` in `CpuDecisionEvaluator` so `CpuAi.pickCard` scans `hand` and `opponents` once per turn (`O(H + P)`) instead of per candidate card (`O(K × H)`).
  - Memoized `_TableGeometry` in `_GameScreenState` keyed on `(w, h, playerHandCounts)`.

### P2/P3 — Score Overlays & Unused Assets
- Pre-sorted `_rankedPlayers` in `ResultScreen` (`initState`/`didUpdateWidget`) and isolated `AnimatedBuilder` strictly around the animated score `Text` widgets in `ResultScreen` and `ScoreBoardOverlay`.
- Removed 8 verified unreferenced PNG assets (`129.0 KB`).

---

## 4. Files Modified

### Modified Source Files
- [uno_app.dart](file:///d:/Happy_Coding/My_Code_In_Github/UNO_King/uno/lib/presentation/app/uno_app.dart)
- [game_controller.dart](file:///d:/Happy_Coding/My_Code_In_Github/UNO_King/uno/lib/engine/game_controller.dart)
- [audio_service.dart](file:///d:/Happy_Coding/My_Code_In_Github/UNO_King/uno/lib/audio/audio_service.dart)
- [cpu_decision_evaluator.dart](file:///d:/Happy_Coding/My_Code_In_Github/UNO_King/uno/lib/cpu/cpu_decision_evaluator.dart)
- [cpu_ai.dart](file:///d:/Happy_Coding/My_Code_In_Github/UNO_King/uno/lib/cpu/cpu_ai.dart)
- [uno_card_widget.dart](file:///d:/Happy_Coding/My_Code_In_Github/UNO_King/uno/lib/presentation/cards/uno_card_widget.dart)
- [game_screen.dart](file:///d:/Happy_Coding/My_Code_In_Github/UNO_King/uno/lib/presentation/screens/game_screen.dart)
- [player_seat_widget.dart](file:///d:/Happy_Coding/My_Code_In_Github/UNO_King/uno/lib/presentation/widgets/player_seat_widget.dart)
- [uno_stage.dart](file:///d:/Happy_Coding/My_Code_In_Github/UNO_King/uno/lib/presentation/widgets/uno_stage.dart)
- [result_screen.dart](file:///d:/Happy_Coding/My_Code_In_Github/UNO_King/uno/lib/presentation/screens/result_screen.dart)
- [score_board_overlay.dart](file:///d:/Happy_Coding/My_Code_In_Github/UNO_King/uno/lib/presentation/overlays/score_board_overlay.dart)

### Added Test File
- [performance_optimizations_test.dart](file:///d:/Happy_Coding/My_Code_In_Github/UNO_King/uno/test/engine/performance_optimizations_test.dart)

### Removed Unused Assets (`129.0 KB` total)
- `assets/images/background.png` (`85.7 KB`)
- `assets/images/logo.png` (`15.8 KB`)
- `assets/images/Glossy Yellow UNO Logo.png` (`9.5 KB`)
- `assets/images/loader.png` (`7.3 KB`)
- `assets/cards/theme_front.png` (`6.1 KB`)
- `assets/images/item_pop.png` (`2.8 KB`)
- `assets/images/item_arrow_sigle_big.png` (`1.6 KB`)
- `assets/images/item_arrow.png` (`0.2 KB`)

---

## 5. Dependencies Removed or Retained

- **Retained:** `audioplayers: ^6.1.0` and `shared_preferences: ^2.3.5` (both are actively required for offline MP3 playback and settings/match snapshot persistence; `flutter_lints: ^6.0.0` is dev-only).
- **Removed:** None (no bloated or redundant third-party packages were present).

---

## 6. Memory Improvements

- **Active Gameplay `Dalvik Heap` (Profile Mode, `RMX2001`):** Reduced from **`17,216 KB`** → **`5,400 KB`** (**`-68.6%`**, `-11.5 MB` peak Java/plugin heap pressure from reduced `SharedPreferences` & eager `AudioPlayer` churn; release APK gameplay `Dalvik Heap` measured `6,156 KB`).
- **Active Gameplay `TOTAL PSS` (Profile Mode, `RMX2001`):** Reduced from **`158,607 KB`** → **`151,861 KB`** (**`-6,746 KB` / `-4.3%`**).
- **Release Mode Active Gameplay `TOTAL PSS` (`RMX2001`):** **`114,781 KB`** (`112.1 MB`, `-4.9 MB` lower after adding table-level `RepaintBoundary` isolation vs `119,644 KB`).
- **Per-Card Allocation Reduction:** Eliminated ~60–100 eager `AnimationController`s and 30–50 per-card GPU `RepaintBoundary` layers per round via lazy flip/blink controllers.

---

## 7. CPU Improvements

- **CPU AI Card Scoring Micro-Benchmark (10,000 × 10-card hands = 100,000 evaluations):**
  - Legacy `scorePlayableCard`: **`118,997 µs`** (`119.0 ms`)
  - Optimized `CpuTurnContext` + `scorePlayableCardWithContext`: **`11,342 µs`** (`11.3 ms`) — **10.5× faster (`-90.5%` CPU time)** with identical mathematical output.
- **Profile-Mode Active 4P SPECIAL Gameplay CPU (`RMX2001`, 12s `/proc/<pid>/stat`):** Reduced from `761` clock ticks (`63.4%` single-core) → `697` ticks (`58.1%`, `-8.4%`), and minor page faults dropped `-12.3%` (`6,814` → `5,977`).
- **Profile-Mode Paused Dialog CPU (`RMX2001`, 6s `/proc/<pid>/stat`):** Reduced from `458` ticks (`76.3%` single-core) → `314` ticks (`52.3%`, **`-31.4%`**).
- **Release-Mode Gameplay & Paused CPU After Table `RepaintBoundary` (`RMX2001`, 6s `/proc/<pid>/stat`):**
  - Active 4P SPECIAL gameplay CPU dropped from `574` ticks (`95.7%`) → **`281` ticks (`46.8%`, `-51.0%`)**, and minor page faults dropped **`-90.2%`** (`2,363` → `231`).
  - Paused dialog CPU dropped from `579` ticks (`96.5%`) → **`237` ticks (`39.5%`, `-59.1%`)**, and minor page faults dropped **`-80.3%`** (`2,335` → `461`).
- **Timer Churn:** Replaced `10–32` sequential polling timers per delay with `1` pauseable `Timer` (`_PendingDelay`).

---

## 8. Rendering Improvements

- **`Canvas::saveLayer` Elimination (Dart VM Timeline on `RMX2001`):** Reduced from **`976` `saveLayer` calls / 2s** (`~8–10` per frame) down to **`0` `Canvas::saveLayer` calls** (**`-100%`**).
- **GPU Render Passes (`RenderPassGLES::EncodeCommandsInReactor`):** Reduced from **`610` passes / 2s** (`~5` passes/frame) down to **`92` passes / 1.5s** (`1` pass/frame, **`-80.2%`**).
- **Scoped Tree Rebuilds:** Engine ticks rebuild only `GameScreen`'s table (`ListenableBuilder`), banners update only `ActionStatusBanner` (`ValueListenableBuilder`), and score roll-ups update only the numeric score `Text` widgets.

---

## 9. Battery-Related Improvements

- **True Audio Pause When Muted:** Muting music no longer decodes `music_game.mp3` in the background at `0.0` volume; `AudioService` only starts playback when `musicEnabled && !_appPaused` and explicitly pauses the native player when muted or backgrounded.
- **Zero-Frame Pause Verification in Flutter Framework:** Verified via widget test that opening `ExitDialog` reduces `SchedulerBinding.instance.transientCallbackCount` to `0` and `hasScheduledFrame` to `false`.
- **Lower Sustained Thermal/GPU Load:** Removing all `Canvas::saveLayer` passes (`0` vs `8–10`/frame) and adding table `RepaintBoundary` cut release-mode CPU load by **51–59%** and page faults by **80–90%** on the Helio G90T / Mali-G76 device.

---

## 10. Before/After Benchmark Results

| Metric | Before (Baseline) | After (Optimized) | Delta |
| :--- | :--- | :--- | :--- |
| **Release APK (`arm64-v8a`)** | `18,023,422` B (`17.2 MB`) | `17,955,382` B (`17.1 MB`) | `-68,040` B |
| **Release APK (`armeabi-v7a`)** | `15,561,546` B (`14.8 MB`) | `15,444,354` B (`14.7 MB`) | `-117,192` B |
| **Release APK (`x86_64`)** | `19,259,170` B (`18.4 MB`) | `19,125,594` B (`18.2 MB`) | `-133,576` B |
| **Profile Active 4P PSS (`RMX2001`)** | `158,607 KB` | `151,861 KB` | `-6,746 KB` (`-4.3%`) |
| **Profile Active Dalvik Heap (`RMX2001`)** | `17,216 KB` | `5,400 KB` | `-11,816 KB` (`-68.6%`) |
| **Profile Menu PSS (`RMX2001`)** | `134,803 KB` | `138,470 KB` *(cold start 1)* / `132,170 KB` *(run 2)* | `~0–2%` |
| **Release Active 4P PSS (`RMX2001`)** | `119,644 KB` *(pre-table-RB)* | `114,781 KB` | `-4,863 KB` |
| **`Canvas::saveLayer` (`RMX2001` VM Trace)** | `976` / 2s (`~8–10`/frame) | `0` / 1.5s (`0`/frame) | **`-100%`** |
| **GLES Render Passes (`RMX2001` VM Trace)** | `610` / 2s (`~5`/frame) | `92` / 1.5s (`1`/frame) | **`-80.2%`** |
| **Profile Gameplay CPU (12s, `RMX2001`)** | `761` ticks (`63.4%`) | `697` ticks (`58.1%`) | **`-8.4%`** |
| **Profile Paused CPU (6s, `RMX2001`)** | `458` ticks (`76.3%`) | `314` ticks (`52.3%`) | **`-31.4%`** |
| **Release Gameplay CPU (6s, `RMX2001`)** | `574` ticks (`95.7%` pre-RB) | `281` ticks (`46.8%`) | **`-51.0%`** |
| **Release Paused CPU (6s, `RMX2001`)** | `579` ticks (`96.5%` pre-RB) | `237` ticks (`39.5%`) | **`-59.1%`** |
| **CPU Scoring (`100k` evals, Dart)** | `118,997 µs` | `11,342 µs` | **`10.5×` faster (`-90.5%`)** |

*Note on `RMX2001` 60 FPS `BufferQueueProducer` swap observation:* On Android 11 (`Flutter 3.44.4` Impeller OpenGLES on Mali-G76), `SurfaceView` still exhibits 60 Hz `BufferQueueProducer` swaps while awake even on the static `MainMenuScreen` (`task-521` release build: `59.99–60.30 FPS`, `25.2%` CPU) and when `SchedulerBinding.instance.transientCallbackCount == 0` in tests; eliminating `saveLayer` passes and adding the table `RepaintBoundary` prevented per-swap re-rasterization of the 35+ table layers, driving the measured 51–59% CPU drop.

---

## 11. Test Results

Ran after the final code edit:
- `flutter test --no-pub`: **61 / 61 tests passed** across all 13 test files (all 56 original engine, fairness, edge-case, persistence, CPU intelligence, audio/settings, hint toggle, responsive layout, and widget tests + 5 new tests in `test/engine/performance_optimizations_test.dart`).
- `flutter analyze --no-pub`: **0 errors, 0 warnings** (`23` SDK-wide `info` notices on `package:flutter/material.dart` deprecation in Flutter `3.44.4`/pre-3.47).
- `flutter build apk --release --split-per-abi --android-skip-build-dependency-validation`: **Built cleanly** and verified running on `RMX2001` (`VG45XKGMSKXSZTDI`).

---

## 12. Remaining Optimization Opportunities

1. **Sprite Atlas Packing for Card Faces:** Packing the 70 `100×150` card PNGs into 1–2 texture atlases would further reduce image decode/texture bind count during round start, at the cost of altering asset loading paths.
2. **Audio Asset Cleanup (`sound_round.mp3`, `sound_card_draw.mp3`):** These two MP3s (`33.6 KB` total) are mapped in `AudioService.assetPaths` but never emitted during gameplay; they were retained to preserve the explicit 21-entry `AudioService.assetPaths.length` unit test contract in `settings_audio_test.dart`.
3. **AGP Version Bump (`9.1.0` → `9.1.1`):** Updating `com.android.application` in `android/settings.gradle.kts` when ready will remove the need for `--android-skip-build-dependency-validation` in `flutter build`.

---

## 13. Post-Optimization Audio Overlap & Focus Hotfix (2026-12-13)

- **Regression Note:** Reducing `_sfxPoolSize` from `8` → `4` and switching BGM mute/pause from `0.0` volume to `pause()`/`resume()` exposed latent `audioplayers_android` issues during gameplay: default `AndroidAudioFocus.gain` on SFX players stole audio focus from `_musicPlayer` (`WrappedPlayer.onLoss` paused native `MediaPlayer` while Dart state remained `PlayerState.playing`), and `SoundPoolPlayer`'s missing `onCompletion` left `4` round-robin slots stuck as `PlayerState.playing` and leaking `urlToPlayers` under `ReleaseMode.stop`.
- **Follow-up Fix:** Configured explicit non-exclusive `AudioContext` (`AndroidAudioFocus.none` globally and per SFX player, `AndroidAudioFocus.gain` on `_musicPlayer`), restored an `8`-slot lazy SFX pool (`6` `lowLatency` + `2` `mediaPlayer` fanfare/overflow slots) with timer-free `inFlight` + duration tracking, released `lowLatency` slots cleanly on reuse, and added `test/services/audio_overlap_test.dart` (`67 / 67` tests passing, `17.5 MB` `arm64` release APK, `2,401 KB` post-gameplay Dalvik Heap on `RMX2001`).
