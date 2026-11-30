# UNO X — Known Issues & Release Risks (Stage 4 Tracking)

All Stage 4 code defects discovered during verification (`BUG-001` through `BUG-006`) have been **Resolved** with automated regression coverage. Unfinalized game rules (`KI-001`, `KI-002`) and Stage 5 release packaging items (`KI-003`, `KI-004`) remain documented clearly below.

---

## 1. Active Unresolved Issues, Unfinalized Rules & Release Constraints

### KI-001 — Unresolved Game Rule: First-Player Selection Policy
- **Severity:** Medium (Design Decision Pending User Sign-Off)
- **Affected Module:** `uno_x/lib/engine/abstractions/first_player_policy.dart`, `UnoGameEngine.start`
- **Reproduction Steps:** Start a new match via `GameSetupScreen` or `UnoGameEngine.start`.
- **Expected Behaviour:** Follow final user-approved rule for choosing who takes turn 1.
- **Actual Behaviour:** Isolated behind `FirstPlayerPolicy` (`ProvisionalFirstPlayerPolicy` defaults to seat 0; `RandomFirstPlayerPolicy` and `FixedFirstPlayerPolicy` are also available).
- **Root Cause:** Intentional domain boundary awaiting rulebook confirmation.
- **Workaround:** Fully playable offline as-is with deterministic seat-0 start.
- **Release Impact:** Confirm before public production release in Stage 5 if random starter is desired instead of provisional seat 0.
- **Next Action:** Review with developer during Stage 5 sign-off.

### KI-002 — Unresolved Game Rule: Insufficient Cards for Penalty / Draw
- **Severity:** Medium (Rare Rule Edge Case)
- **Affected Module:** `uno_x/lib/engine/abstractions/insufficient_cards_policy.dart`, `DrawPileManager`, `GameplayScreen._buildUnresolvedRuleDialog`
- **Reproduction Steps:** Accumulate a `+2` stack or penalty larger than `drawPile + recyclable discards`.
- **Expected Behaviour:** Final user rule specifying partial draw vs reshuffle cap vs tie resolution.
- **Actual Behaviour:** `UnresolvedInsufficientCardsPolicy` aborts atomically without partial state mutation, preserves 116-card conservation, emits `InsufficientPenaltyCards`, and shows the safe Restart / Main Menu dialog.
- **Root Cause:** Intentional rulebook isolation without inventing unapproved outcomes.
- **Workaround:** Recovery dialog prevents soft-lock and preserves invariants.
- **Release Impact:** Extremely rare in 2–4p matches (`0` occurrences across 100 Stage 4 property games and `0` across 120 Stage 4 CPU simulations); preserve isolation unless user specifies a final rule.
- **Next Action:** Keep isolated unless finalized by user.

### KI-003 — Audio Assets Placeholder (Background Music Toggle)
- **Severity:** Low
- **Affected Module:** `uno_x/lib/presentation/settings/feedback_service.dart`, `uno_x/lib/presentation/screens/settings_screen.dart`
- **Reproduction Steps:** Toggle `Background Music` or `Sound Effects` in `SettingsScreen`.
- **Expected Behaviour:** Preferences persist and audio respects toggles/lifecycle.
- **Actual Behaviour:** Settings persist cleanly across full OS restarts (`MainActivity` `SharedPreferences`). SFX triggers lifecycle-gated `SystemSound.play(SystemSoundType.click)` + `HapticFeedback`; Music toggle persists cleanly as an audio hook without bundled `.mp3`/`.ogg` audio files.
- **Root Cause:** Intentional asset minimization to keep APK lightweight and license-clean.
- **Workaround:** All turn, skip, penalty, UNO, and card states remain 100% clear visually and via haptics.
- **Release Impact:** Non-blocking for offline release; UI explicitly states placeholder hook readiness.
- **Next Action:** Bundle optional audio assets only if requested prior to/in Stage 5.

### KI-004 — Stage 5 Release Signing Keystore & Multi-ABI Network Cache Note
- **Severity:** High (Release Blocker for Public Distribution — Expected Stage 5 Task)
- **Affected Module:** `uno_x/android/app/build.gradle.kts`
- **Reproduction Steps:** Inspect `buildTypes.release` in `uno_x/android/app/build.gradle.kts`.
- **Expected Behaviour:** Release builds use a dedicated private upload/release keystore configured via git-ignored `key.properties` / environment variables and unique non-example application ID if publishing to Play Store.
- **Actual Behaviour:** `build.gradle.kts` currently sets `signingConfig = signingConfigs.getByName("debug")` and `applicationId = "com.example.uno_x"` with zero keystore files (`*.jks` / `*.keystore` / `key.properties`) present in `android/`. Release AOT APK (`--target-platform android-arm64`) compiles cleanly (`16.5 MB`).
- **Root Cause:** Stage 5 owns final signing keystore setup and Play distribution packaging.
- **Workaround:** `--target-platform android-arm64` builds debug & release APKs cleanly for `RMX2001`.
- **Release Impact:** **Must be resolved in Stage 5** before distributing any public release APK/AAB.
- **Next Action:** Configure release keystore + `key.properties` (excluded from VCS) and review `applicationId` in Stage 5.

---

## 2. Resolved Stage 4 Defects

| Defect ID | Severity | Module | Root Cause & Fix Summary | Regression Test / Evidence | Status |
|---|---|---|---|---|---|
| **BUG-001** | High | `lib/engine/`, `lib/cpu/` | Missing monotonic `stateRevision`, stale-action rejection (`staleGameRevision` / `concurrentActionRejected`), sequential finishing-position invariant check, and revision increment on `_handleDeclareUno`. Added `stateRevision` across `GameState`, `PlayerPerspectiveSnapshot`, `UnoGameEngine`, `CpuDecision`, `CpuMatchController`, and sequential position checks in `GameInvariants`. | `test/engine/stage4_combinations_and_invariants_test.dart`, `test/cpu/stage4_cpu_audit_and_benchmark_test.dart` | **Resolved** |
| **BUG-002** | High | `lib/presentation/controllers/game_session_controller.dart` | `_unoTimer` could invoke `engine.checkUnoTimeout()` while `_isProcessing == true` (mid-`SkipEveryoneApplied` delay); `pauseGame()` and `enterSpectatorMode()` left `_highlightedSkippedPlayerId` / `_lastDrawnAnimationCardId` stale; `showTemporaryUnoButton` lacked `!_awaitingSpectatorChoice`. Added deferred `_onUnoTimerFired`, stale-highlight clearing on pause/spectator/submit, and `expectedRevision` checks on human & CPU submissions. | `test/presentation/stage4_integration_and_qa_test.dart` (`Background/resume`, `Pause mid-SkipEveryone`) | **Resolved** |
| **BUG-003** | Medium | `lib/presentation/screens/gameplay_screen.dart` | `didUpdateWidget` did not swap `settingsController` listeners on widget rebuild; `EXIT SPECTATOR` height `32dp` was under `48dp` tap target guidance. Updated `didUpdateWidget` and set `minimumSize: Size(48, 40)` + `MaterialTapTargetSize.padded`. | `flutter analyze` + `stage4_integration_and_qa_test.dart` | **Resolved** |
| **BUG-004** | Medium | `lib/presentation/cards/human_hand_widget.dart` | Large scrollable hands (`needsScroll == true`) did not scroll to show a newly drawn card (`highlightedCardId`). Added `didUpdateWidget` post-frame scroll to newly highlighted card respecting `animationsEnabled`. | `test/presentation/stage4_integration_and_qa_test.dart` (16-card hand test) | **Resolved** |
| **BUG-005** | Medium | `lib/presentation/` (`overlays/*`, `results_screen.dart`, `uno_card_widget.dart`, `center_table_piles.dart`, `uno_x_theme.dart`) | Fixed `ResultsScreen` ordinals (`2nd/3rd/4th Place`) + back-to-menu `PopScope`; replaced `WildColourOverlay` `GridView` with `SingleChildScrollView` + flexible button rows (`48dp` min height) so `1.4×` font scaling fits cleanly; added `GestureDetector(behavior: HitTestBehavior.opaque)` scrim blocking across all 6 overlays; darkened Yellow gradient bottom & strengthened corner-text contrast; added concise `Semantics` + `ExcludeSemantics` on `CenterTablePiles`; noted `main.dart` uses `SystemUiMode.edgeToEdge` (correcting Stage 3 report text). | `test/presentation/stage4_integration_and_qa_test.dart` + `RMX2001` screenshots `s4_5.png` / `s4_6.png` | **Resolved** |
| **BUG-006** | Low | `uno_x/pubspec.yaml` | Removed unused template dependency `cupertino_icons: ^1.0.8` after verifying `0` references across `lib/` and `test/`. | `flutter pub get --offline` & `task-841` | **Resolved** |
