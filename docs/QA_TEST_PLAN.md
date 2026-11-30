# UNO X — Stage 4 QA Test Plan

## 1. Purpose & Scope
This QA plan governs end-to-end Stage 4 verification of **UNO X** as one integrated offline Android card game combining:
- **Stage 1 Game Engine** (`uno_x/lib/engine/`) — authoritative rule state machine
- **Stage 2 CPU AI** (`uno_x/lib/cpu/`) — fair-information multi-difficulty opponents
- **Stage 3 Presentation UI & Orchestration** (`uno_x/lib/presentation/`) — landscape UI, custom cards, gestures, overlays, spectator mode, and native settings persistence

**In Scope:** Rule accuracy, 116-card deck/zone invariants, rule combinations, CPU legality & fairness, full-game simulations, UI navigation, tap/swipe hand interaction (no separate `PLAY` button), overlays, hidden-timer UNO, spectator mode (`1×–4×`), async/pause/restart/background concurrency hardening, accessibility, performance measurement, Android build/manifest/dependency audit, and physical Android phone QA.  
**Out of Scope / Guardrails:** Online multiplayer, backends, user accounts, advertisements, monetization, point scoring, two-sided UNO Flip mechanics, Android emulators, and silent resolution of unfinalized game rules (`FirstPlayerPolicy`, `InsufficientCardsPolicy`).

---

## 2. Test Environment
- **Workspace Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X`
- **Flutter Project Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x`
- **Flutter / Dart:** Flutter `3.47.7` (`channel stable`), Dart `3.13.5` (`windows_x64`), DevTools `2.60.0`
- **Android Build Toolchain:** AGP `9.1.0`, Gradle `9.3.1`, Kotlin Gradle `2.4.0` (`2.2.21` compiler), OpenJDK `21` (`C:\Program Files\Java\jdk-21`), `compileSdk = 36`, `targetSdk = 36`, `minSdk = 24`, `ndkVersion = 28.2.13676358`
- **Physical Android Test Device (Mandatory Only Android Target):**
  - Model: `RMX2001` (`VG45XKGMSKXSZTDI`), `android-arm64`, Android `11` (API `30`), `1080x2400` portrait / `2400x1080` landscape (`480dpi`)
  - Connected via USB ADB (`adb devices`, `flutter devices`); **zero Android emulators** installed or used.

---

## 3. Baseline Audit Snapshot (Pre-Hardening)
- **`flutter analyze`:** `No issues found! (ran in 47.0s)`
- **`flutter test --coverage`:** `00:20 +73: All tests passed!` (`73` passed, `0` failed, `0` skipped)
- **Code Coverage:** `3664 / 4237` lines (`86.5%`) — lower coverage spotted in `settings_store.dart` (`25.0%`), `app_settings.dart` (`43.2%`), `match_setup_config.dart` (`47.5%`), `game_invariants.dart` (`57.7%`), and `game_session_controller.dart` (`66.6%`).

---

## 4. Functional Test Categories & Coverage Matrix

### 4.1 Rule-Accuracy & Property Invariant Tests (`test/engine/`)
- Exact 116-card composition (`76` numbers, `24` coloured actions, `4` Wild, `4` Wild `+4`, `8` Skip Everyone), unique IDs, zero duplicates across zones.
- Initial deal (7 cards/player), colourless Wild/`+4` opening skips, coloured opening actions setting colour only without activating effects.
- Normal matching & one-card-per-turn enforcement; Case A vs Case B drawing separation.
- Ordinary Wild colour change; Strict Wild `+4` automatic +4 draw + skip with zero stacking/challenge/escape; final-card `+4` finishing immediately while applying effect.
- Flexible cross-colour `+2` stacking, accept penalty, optional Last-Chance Draw even when holding `+2`, and drawn `+2` explicit `PLAY` vs `KEEP` choice.
- `Skip`, `Reverse` (4p/3p and 2p Skip-equivalent), and custom `Skip Everyone` (excluding finished players, granting new turn).
- Human hidden UNO window (`2500 ms` default, `+2` missed penalty, no double penalty, immediate finish at 0 cards), CPU auto-UNO.
- Continuous finishing ranks (`1st..4th`, no points), `SpectatorEligible`, draw-pile recycling preserving top discard + colour/direction/stacks, and unresolved penalty shortage isolation (`InsufficientCardsPolicy`).
- **New Stage 4 Engine Hardening Targets:** Monotonic `stateRevision`, `expectedRevision` stale-action rejection, concurrent submission guard, sequential finishing positions invariant, and seeded 100-game property verification.

### 4.2 Twenty Rule-Combination Scenarios (Section 6)
Every combination fixture tests engine state, hands/zones, active player, direction, active colour, pending effects, finishing ranks, events, and CPU legality/UI reflection:
1. Wild played immediately before `+2`
2. `+2` stack passed across multiple players
3. Last-Chance Draw `+2` chosen `KEEP`
4. Last-Chance Draw `+2` chosen `PLAY`
5. `+2` stack ending with a player finishing on final `+2`
6. `+4` played as a player's final card
7. `Skip Everyone` with one or more already-finished players
8. `Reverse` played after a player has finished
9. Two-player `Reverse`
10. Two-player `Skip`
11. Two-player `Skip Everyone`
12. Draw pile recycles during an active `+2` challenge
13. Draw pile recycles during normal draw
14. Penalty larger than available draw + recyclable cards
15. UNO window expires while another turn/event is pending
16. Human finishes while CPU turns are queued
17. CPU finishes while a `+2` effect remains pending
18. Last active players finish in sequence (1st → 2nd → 3rd/4th auto-completion)
19. App/session paused during a multi-step decision (Wild/`+2`/Last-Chance)
20. Game restarted while old events or async highlight loops are in flight

### 4.3 CPU Intelligence, Fairness & Guarded Simulations (`test/cpu/`)
- Legality compliance across all phases (zero illegal proposals, zero finished-player acts, zero `+4` defence).
- Fair-information verification: `CpuDecisionContext` mutation invariance when hidden hands & draw-pile order change; `visibleCard` omitted from CPU events.
- Difficulty separation (`Easy`, `Medium`, `Hard`) and assignment strategies (`Manual`, `BalancedRandom`, `CustomDistribution` 100% validation).
- Expanded multi-seed guarded CPU-vs-CPU simulations (2p, 3p, 4p, mixed difficulties) recording total games, completion rate, average turns/actions, max-action guard hits (`0` allowed), engine exceptions (`0` allowed), and difficulty distribution stats.

### 4.4 Presentation, Gestures, Concurrency & Overlays (`test/presentation/`, `test/integration/`)
- All 10 end-to-end User Journeys **A through J** (2p match + Play Again, 4p finishing rotation, Custom % hidden difficulty + Play Again re-randomization, controlled `+2` stack + Last-Chance `PLAY`/`KEEP`, `+4` mandatory draw/skip, Human finishes 1st → `WATCH` + speed `1×–4×` → results, Human finishes 1st → `LEAVE`, Pause/Resume/Restart isolation during CPU thinking, Background/Resume lifecycle without duplicate CPU actions, Settings persistence across controller reloads + Reduced Motion mode).
- Exact `HumanHandWidget` gesture tests: tap select, tap selected plays, horizontal drag changes selection without playing, upward swipe plays, large-hand (`14+` cards) overlap hit-testing & auto-scroll, zero `PLAY` button.
- Discard pile shows strictly top + slightly rotated `previousDiscard`; older discards hidden.
- Hidden UNO window has zero visible countdown text/progress bar and appears only during open window.
- Corrupted/empty settings JSON recovers cleanly to safe defaults (`ChannelSettingsStore` + `AppSettings`).

### 4.5 Performance, Accessibility & Android / Dependency Hygiene
- **Performance:** CPU simulation throughput benchmark, repeated multi-game session create/dispose memory stability, `RepaintBoundary` containment for cards/centre piles, large-hand frame layout build check, Android APK size inspection.
- **Accessibility:** Symbol distinction (`SKP` barred circle vs `REV` dual arrows vs `ALL` single circular arrow; `6`/`9` underline; Yellow card dark-outline/shadow contrast), minimum touch targets (`>= 48dp`), semantic labels on cards/piles/overlays/toggles, scaled system font (`textScaler: 1.4`) layout check without clipping/overflow.
- **Android & Dependency Review:** Remove unused `cupertino_icons` if unused, verify zero `NETWORK`/`INTERNET` permissions in manifest, verify `applicationId = com.example.uno_x`, version `1.0.0+1`, debug build verification (`--target-platform android-arm64`), release build readiness without embedded keystore secrets.

### 4.6 Physical Phone QA Matrix (`RMX2001` / `VG45XKGMSKXSZTDI`)
Tested live over USB ADB on real Android 11 phone in **both** landscape-left and landscape-right orientations:
- Cold start & Welcome -> Menu -> Setup -> Start Match orientation lock (`sensorLandscape`)
- Hand gestures (tap select/play, horizontal swipe, upward swipe)
- Gameplay table fit (2p/4p), card readability, Yellow contrast, `+2` / Wild overlays
- Pause, Restart confirmation, Android Back button behavior during gameplay & overlays
- App background / Home / resume lifecycle (no duplicate CPU turn)
- Spectator mode (`WATCH`, `1×–4×`), Settings persistence across process kill & relaunch
- Repeated match restarts (`adb logcat` zero Flutter/Dart exceptions) & frame rendering / startup timing check

---

## 5. Deterministic Seeds & Regression Strategy
- Engine rule suites: fixed deck fixtures + seeds `1000–1399` (`test/engine/`).
- Expanded Stage 4 property & simulation suites: explicit documented seeds (e.g. `4000–4099`, `6000–6199`) with hard per-game `maxActions` guards (failing any stalled/guarded game).
- Widget & integration journeys: deterministic `SeededRandomSource`, `PausableGameClock` (`wallNow` override), and zero-delay `delayResolver` for deterministic frame pumping without wall-clock flakiness.
- **Regression Gate:** Every Stage 4 bug fix gets an automated regression test first/alongside the fix, and full `flutter analyze` + `flutter test` + physical `RMX2001` verification must pass after final edits.

---

## 6. Severity Definitions & Entry/Exit Criteria
- **Critical:** App crash, corrupted `GameState` / broken 116-card conservation, impossible continuation/soft-lock, severe rule violation, data corruption.
- **High:** Broken core journey, illegal action accepted, duplicated CPU turn, race/mutation after pause/restart/leave.
- **Medium:** Gesture misfire, clipping/overflow at supported scale/viewport, accessibility label/contrast gap, lifecycle quirk with safe workaround.
- **Low:** Minor spacing/copy polish, non-blocking visual glitch, unused dependency hygiene.

**Exit Criteria:** Zero open Critical issues, zero unblocked High issues, `flutter analyze` 0 issues, full regression test suite passing (`100%`), physical Android phone QA executed and logged honestly in `QA_TEST_RESULTS.md`, `KNOWN_ISSUES.md` up to date, and Stage 5 release handoff complete in `PROJECT_STATUS.md` and `STAGE_04_REPORT.md`.
