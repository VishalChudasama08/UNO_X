# UNO X — Technical Architecture (Stages 1 & 2)

## 1. Repository & Project Layout
- **Workspace Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X`
- **Flutter Project Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x`
- **Documentation Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\docs`
- **Pure-Dart Game Engine:** `uno_x/lib/engine/` (barrel export: `package:uno_x/engine/uno_x_engine.dart`)
- **Pure-Dart CPU AI Layer:** `uno_x/lib/cpu/` (barrel export: `package:uno_x/cpu/uno_x_cpu.dart`)

## 2. Architectural Boundary Principle
Both Stage 1 (`lib/engine/`) and Stage 2 (`lib/cpu/`) are **100% independent of Flutter UI**:
- Zero `package:flutter/...` imports anywhere under `uno_x/lib/engine/` or `uno_x/lib/cpu/`.
- No widgets, `BuildContext`, `AnimationController`, audio services, or navigation routes exist in either layer.
- Stage 2 (CPU AI) and Stage 3 (Flutter UI) interact with `UnoGameEngine` strictly via typed `GameAction` commands, `legalActionsForPlayer(...)` / `legalActionsForCurrentPlayer()`, safe `PlayerPerspectiveSnapshot` views, and typed `GameEvent`s.
- Stage 3 interacts with CPU opponents via `CpuMatchController` (`decideNextCpuStep()`, `applyCpuDecision(...)`, `stepCpuOnce()`, `ThinkingDelayRequest.scaledBy(...)`).

## 3. Dependencies
Stage 1 introduces **zero** new external packages to `uno_x/pubspec.yaml`:
- Runtime dependencies: `flutter` SDK, `cupertino_icons: ^1.0.8` (existing template default; unused by `lib/engine/`)
- Dev dependencies: `flutter_test` SDK, `flutter_lints: ^6.0.0`

## 4. Engine Module Structure
```text
uno_x/lib/engine/
├── uno_x_engine.dart                     # Public barrel export
├── game_engine.dart                      # UnoGameEngine state machine & public API
├── abstractions/
│   ├── first_player_policy.dart          # FirstPlayerPolicy + Provisional/Random/Fixed policies
│   ├── game_clock.dart                   # GameClock + SystemGameClock + FakeGameClock
│   ├── insufficient_cards_policy.dart    # InsufficientCardsPolicy + UnresolvedInsufficientCardsPolicy
│   └── random_source.dart                # RandomSource + SystemRandomSource + SeededRandomSource
├── actions/
│   ├── action_result.dart                # ActionResult, ActionStatus, ActionErrorCode
│   └── game_action.dart                  # Sealed GameAction command hierarchy
├── deck/
│   └── deck_builder.dart                 # Exact 116-card DeckBuilder & DeckValidationResult
├── events/
│   └── game_event.dart                   # Sealed GameEvent hierarchy (25 typed events)
├── models/
│   ├── card_colour.dart                  # CardColour enum (red, green, blue, yellow)
│   ├── card_type.dart                    # CardType enum (7 distinct semantic types)
│   ├── game_config.dart                  # PlayerSetup & validated GameConfig (2–4 players)
│   ├── game_phase.dart                   # GamePhase enum, PendingDecision, UnoDeclarationWindow
│   ├── game_state.dart                   # Immutable GameState & PlayerPerspectiveSnapshot
│   ├── player.dart                       # PlayerKind, Player, PlayerSummary
│   ├── turn_direction.dart               # TurnDirection (clockwise, counterClockwise)
│   └── uno_card.dart                     # Immutable physical UnoCard with validation
└── rules/
    ├── card_matcher.dart                 # Normal matching & +2 stacking predicates
    ├── draw_pile_manager.dart            # Atomic multi-card drawing & discard-pile recycling
    ├── game_invariants.dart              # Structural & rule invariant verifier
    └── turn_manager.dart                 # Centralized ID-based rotation & SkipEveryone ordering
```

## 5. Domain Model & State Machine

### 5.1 Phases (`GamePhase`)
1. `awaitingPlayerAction` — `currentPlayerId` may submit `PlayCardAction` (for a legal card) or `DrawCardAction`.
2. `awaitingNormalDrawDecision` — Normal Draw Case A produced a playable card (`pendingNormalDrawnCardId`); `currentPlayerId` may submit `PlayDrawnCardAction(cardId: pendingNormalDrawnCardId)` or `KeepDrawnCardAction`.
3. `awaitingWildColour` — `currentPlayerId` just played `wild` or `wildDrawFour` (`pendingWildDrawFour`) and must submit `ChooseWildColourAction`.
4. `awaitingPlusTwoDecision` — `currentPlayerId` faces `pendingPlusTwoPenalty > 0` and may submit `PlayHeldPlusTwoAction` (if holding a `+2`), `AcceptPlusTwoPenaltyAction`, or `LastChanceDrawAction`.
5. `awaitingLastChancePlusTwoDecision` — `currentPlayerId` took `LastChanceDrawAction` and drew a `+2` (`pendingLastChanceCard`); must submit `PlayLastChancePlusTwoAction` or `KeepLastChancePlusTwoAndAcceptAction`.
6. `gameComplete` — Match ended (`currentPlayerId == null`, all players ranked in `finishedOrder`).

### 5.2 Pending UNO Declaration Window (`UnoDeclarationWindow`)
- Tracked on `GameState.unoWindow` alongside turn progression so the human player's `DeclareUnoAction` remains valid during the `unoWindowDuration` (`2500 ms` default) even after rotation advances to the next player.
- Evaluated deterministically via `GameClock.now()` in `UnoGameEngine.checkUnoTimeout()` and automatically checked before valid subsequent turn actions.
- Cleared immediately if the player declares UNO in time, times out (+2 cards), empties their hand (`0` cards), or draws back above `1` card.
- CPU players automatically receive `hasDeclaredUno = true` and `UnoDeclared(isAutomatic: true)` when reaching `1` card.

### 5.3 Turn & Penalty Coordination
- **`TurnManager`:** Resolves next active player by stable player ID and `TurnDirection`, skipping all finished players cleanly in either direction. Computes `otherActivePlayersInOrder` for `SkipEveryone`.
- **`DrawPileManager`:** Checks `availableDrawableCount = drawPile.length + max(0, discardPile.length - 1)` before mutating state. When `drawPile` empties mid-draw, keeps `discardPile.last` on top, shuffles all earlier discards via `RandomSource`, emits `DrawPileRecycled`, and finishes drawing. If total obtainable cards `< requestedCount`, returns `DrawInsufficient` without mutating any pile, invoking `InsufficientCardsPolicy`.
- **Single-Survivor Completion:** When a player finishes leaving only 1 active player remaining (after resolving any final `+4` or `+2`), the lone remaining player's hand is moved beneath `discardPile.last` (preserving `topDiscard` and 116-card conservation) and they receive the final finishing rank, transitioning to `GamePhase.gameComplete`.

## 6. Public Engine Interface (`UnoGameEngine`)
- **Construction:**
  - `UnoGameEngine.start({required GameConfig config, RandomSource? randomSource, GameClock? clock, FirstPlayerPolicy? firstPlayerPolicy, InsufficientCardsPolicy? insufficientCardsPolicy, Duration unoWindowDuration})`
  - `UnoGameEngine.fromState({required GameState state, ...})`
- **State & Safe Snapshots:**
  - `GameState get state`
  - `PlayerPerspectiveSnapshot snapshotForPlayer(String playerId)` (exposes only `viewerHand` + `PlayerSummary` counts for opponents)
  - `PlayerPerspectiveSnapshot? humanSnapshot()`
  - `Player? get currentPlayer`, `String? get currentPlayerId`
  - `List<String> get finishedPlayerIds`, `List<Player> get finishedPlayers`
  - `bool get isGameComplete`, `bool get isHumanFinished`, `bool get isSpectatorEligible`
- **Queries & Actions:**
  - `List<GameAction> legalActionsForCurrentPlayer()`
  - `List<GameAction> legalActionsForPlayer(String playerId)`
  - `ActionResult submitAction(GameAction action)`
  - `ActionResult chooseWildColour(String playerId, CardColour colour)`
  - `ActionResult declareUno(String playerId)`
  - `List<GameEvent> checkUnoTimeout()`
- **Domain Events:**
  - `ActionResult.events` (events emitted by that step)
  - `List<GameEvent> get eventHistory`
  - `Stream<GameEvent> get events`
  - `Future<void> dispose()`

## 7. Event Ordering for Compound Effects
- **Final `+4`:** `CardPlayed` → `PlayerFinished` → (`ChooseWildColourAction`) → `ColourChanged` → [`DrawPileRecycled`] → `PlusFourApplied` → `PlayerSkipped(wildDrawFour)` → [`SpectatorEligible` | `PlayerFinished(last)` + `GameFinished`] | `TurnStarted`.
- **Final `+2` in Stack:** `CardPlayed` → `PlayerFinished` → (`PlusTwoStacked` → [`SpectatorEligible`] → `TurnStarted`) OR (if 1 active survivor left: `PlusTwoStacked` → [`DrawPileRecycled`] → `PlusTwoAccepted` → `PlayerFinished(survivor)` → `GameFinished`).
- **`Skip Everyone`:** `CardPlayed` → `SkipEveryoneApplied` → `PlayerSkipped(skipEveryone)` (for each active opponent in rotation order) → [`UnoDeclarationOpened` | `UnoDeclared`] → `TurnStarted(samePlayer)` (or completion/next turn if finisher).

## 8. Test & Invariant Approach
- `GameInvariants.check(GameState)` verifies 116-card physical conservation, unique IDs, non-empty discard pile, finished-player constraints, phase-specific pending state consistency, and penalty invariants.
- Deterministic unit tests use `SeededRandomSource`, `FakeGameClock`, and `GameState` fixtures built from real 116-card `DeckBuilder` pools.
- Multi-game simulation tests run complete matches with randomized legal actions and CPU-vs-CPU strategies (`GameConfig.allCpuSimulation`, added as a minimal opt-in Stage 2 compatibility factory without altering user-facing `GameConfig` validation) and verify `GameInvariants.check` after every transition.

## 9. Stage 2 CPU Layer Summary
See `docs/CPU_AI_SPECIFICATION.md` for full details on `lib/cpu/` (`CpuDifficulty`, `CpuStrategyProfile`, `CpuDecisionContext`, `CpuStrategyEngine`, `CpuDifficultyAssigner`, `CpuThinkingPolicy`, `CpuMatchController`).

---

## 10. Stage 3 Presentation Layer & Native Integration

### 10.1 Minimal Engine Compatibility Addition
- Added `final UnoCard? previousDiscard;` to `PlayerPerspectiveSnapshot` (`uno_x/lib/engine/models/game_state.dart`), populated as `discardPile.length >= 2 ? discardPile[discardPile.length - 2] : null`, so the UI renders strictly the top discard and immediately previous discard without reading `GameState.discardPile` directly.

### 10.2 Flutter Presentation Module Structure (`uno_x/lib/presentation/`)
```text
uno_x/lib/presentation/
├── app/
│   └── uno_x_app.dart                     # MaterialApp root wiring SettingsController, feedback, and test seams
├── cards/
│   ├── card_symbols.dart                  # CustomPainter vector glyphs (Skip, Reverse, single-arrow Skip Everyone, Wild)
│   ├── uno_card_widget.dart               # Face-up & back card widget + semantics + elevation/glow
│   └── human_hand_widget.dart             # Overlap/scroll fan + tap-select, tap-play, horizontal scrub, upward swipe
├── controllers/
│   ├── pausable_game_clock.dart           # Pausable GameClock preserving UNO window elapsed time across Pause
│   ├── match_setup_config.dart            # UI setup config bridging cleanly to GameConfig + CpuAssignmentStrategy
│   └── game_session_controller.dart       # Match lifecycle, epoch-guarded CPU turn scheduling, UNO polling, SkipEveryone cues, spectator 1x-4x
├── overlays/
│   ├── wild_colour_overlay.dart           # 4-colour Wild / Wild +4 chooser
│   ├── plus_two_challenge_overlay.dart    # Held +2 stack vs Accept Penalty vs Last-Chance Draw
│   ├── last_chance_decision_overlay.dart  # Last-Chance +2 revealed -> PLAY +2 vs KEEP +2
│   ├── normal_draw_decision_overlay.dart  # Case A newly drawn playable card -> Play vs Keep
│   ├── pause_menu_overlay.dart            # Resume, Restart (confirm), Main Menu (confirm)
│   └── spectator_choice_overlay.dart      # WATCH vs LEAVE when human finishes before CPUs
├── screens/
│   ├── welcome_screen.dart
│   ├── main_menu_screen.dart
│   ├── how_to_play_screen.dart
│   ├── game_setup_screen.dart
│   ├── gameplay_screen.dart
│   ├── results_screen.dart
│   └── settings_screen.dart
├── settings/
│   ├── app_settings.dart                  # Music, SFX, Vibration, Animations, AppTableTheme JSON model
│   ├── settings_store.dart                # ChannelSettingsStore (Android) & InMemorySettingsStore (tests)
│   ├── settings_controller.dart
│   └── feedback_service.dart              # HapticFeedback + SystemSound SFX gated by settings & AppLifecycleState
├── table/
│   ├── center_table_piles.dart            # Draw pile, top+previous discard, active colour, direction, +2 stack
│   └── player_seat_widget.dart            # Opponent card counts, TURN halo, SkipEveryone skip glow, UNO & rank badges (no difficulty shown)
└── theme/
    └── uno_x_theme.dart                   # Obsidian Slate & Emerald Felt themes + vibrant suit tokens
```

### 10.3 Android Native Layer (`uno_x/android/`)
- **`AndroidManifest.xml`:** `android:label="UNO X"`, `android:screenOrientation="sensorLandscape"`.
- **`MainActivity.kt`:** Exposes `MethodChannel("com.example.uno_x/settings")` (`readJson` / `writeJson`) backed by Android `SharedPreferences("uno_x_settings", Context.MODE_PRIVATE)` — zero external pub packages or network dependencies.

### 10.4 Concurrency & Pause Safety (`GameSessionController`)
- Uses a monotonically increasing `_lifecycleEpoch` counter incremented on `pause()`, `resume()`, `restartMatch()`, `abandonToMenu()`, and `dispose()`. Async CPU turn timers and sequential `SkipEveryone` highlight steps abort immediately if their captured epoch no longer matches `_lifecycleEpoch`, preventing stale CPU plays or timer leaks across pause, backgrounding (`WidgetsBindingObserver`), restart, and exit.
