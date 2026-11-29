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
