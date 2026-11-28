# UNO X — Stage 1 Completion Report

**Stage:** 1 of 5 — Foundation, Domain Architecture & Complete Game Engine  
**Status:** Complete & Verified  
**Workspace Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X`  
**Flutter Project Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x`

---

## A. Summary
Stage 1 established the persistent project documentation and implemented the complete, UI-independent UNO X game engine in pure Dart (`uno_x/lib/engine/`) inside the existing `uno_x` Flutter project:
- Immutable card, player, configuration, phase, pending-decision, and game-state models.
- Exact 116-card deck builder and validator (`DeckBuilder`).
- Game setup with 2–4 player validation, 7-card deal, opening colourless Wild/+4 skipping, non-activating opening coloured action cards, and an isolated `FirstPlayerPolicy`.
- Complete rule engine covering normal matching, Case A & Case B drawing, ordinary Wild, strict Wild +4, flexible cross-colour `+2` stacking with Last-Chance Draw (`PLAY` / `KEEP`), `Skip`, `Reverse` (including 2-player Skip-equivalent), custom `Skip Everyone`, clock-driven internal UNO declaration window and 2-card penalty, continuous ranking, spectator eligibility, discard-pile recycling, and an isolated `InsufficientCardsPolicy`.
- Typed `GameAction` commands, `ActionResult` responses, 25 sealed `GameEvent`s, safe `PlayerPerspectiveSnapshot`s, and `GameInvariants` validation.
- 44 new automated engine tests (across 11 test files, including a 60-game deterministic simulation suite) passing alongside the existing `widget_test.dart` smoke test.

---

## B. Architecture

### Folder / Module Structure
```text
uno_x/lib/engine/
├── uno_x_engine.dart                  # Public barrel export
├── game_engine.dart                   # UnoGameEngine state machine & public API
├── abstractions/
│   ├── first_player_policy.dart       # FirstPlayerPolicy, Provisional/Random/Fixed
│   ├── game_clock.dart                # GameClock, SystemGameClock, FakeGameClock
│   ├── insufficient_cards_policy.dart # InsufficientCardsPolicy, UnresolvedInsufficientCardsPolicy
│   └── random_source.dart             # RandomSource, SystemRandomSource, SeededRandomSource
├── actions/
│   ├── action_result.dart             # ActionResult, ActionStatus, ActionErrorCode
│   └── game_action.dart               # Sealed GameAction command hierarchy
├── deck/
│   └── deck_builder.dart              # Exact 116-card DeckBuilder & DeckValidationResult
├── events/
│   └── game_event.dart                # Sealed GameEvent hierarchy (25 events)
├── models/
│   ├── card_colour.dart               # CardColour
│   ├── card_type.dart                 # CardType
│   ├── game_config.dart               # GameConfig, PlayerSetup
│   ├── game_phase.dart                # GamePhase, PendingDecision, UnoDeclarationWindow
│   ├── game_state.dart                # GameState, PlayerPerspectiveSnapshot
│   ├── player.dart                    # PlayerKind, Player, PlayerSummary
│   ├── turn_direction.dart            # TurnDirection
│   └── uno_card.dart                  # UnoCard
└── rules/
    ├── card_matcher.dart              # Normal matching & +2 stacking rules
    ├── draw_pile_manager.dart         # Draw & discard-pile recycling
    ├── game_invariants.dart           # Full invariant checker
    └── turn_manager.dart              # ID-based rotation & SkipEveryone ordering
```

### Domain Models
- **`CardColour`:** `red`, `green`, `blue`, `yellow`.
- **`CardType`:** `number`, `skip`, `reverse`, `drawTwo`, `wild`, `wildDrawFour`, `skipEveryone` (distinct types; `Skip`, `Reverse`, and `Skip Everyone` are never merged).
- **`UnoCard`:** Unique physical `id`, `type`, optional `colour`, optional `number` (`0–9`), validated on construction.
- **`Player` & `PlayerSummary`:** Stable `id`, `name`, `PlayerKind` (`human` / `cpu`), unmodifiable `hand`, `finishingPosition`, `hasDeclaredUno`. CPU difficulty is intentionally excluded from `Player` and `GameState`.
- **`GameConfig` & `PlayerSetup`:** Enforces 2–4 players, unique IDs, exactly 1 human, and 1–3 CPUs.
- **`GameState` & `PlayerPerspectiveSnapshot`:** Immutable snapshots; `PlayerPerspectiveSnapshot` exposes only the viewer's private hand and public `PlayerSummary` card counts for opponents.

### State Machine (`GamePhase` & `PendingDecision`)
- `awaitingPlayerAction` → `PlayCardAction` or `DrawCardAction`
- `awaitingNormalDrawDecision` → `PlayDrawnCardAction` or `KeepDrawnCardAction` (`NormalDrawDecision`)
- `awaitingWildColour` → `ChooseWildColourAction` (`WildColourDecision`)
- `awaitingPlusTwoDecision` → `PlayHeldPlusTwoAction`, `AcceptPlusTwoPenaltyAction`, or `LastChanceDrawAction` (`PlusTwoChallengeDecision`)
- `awaitingLastChancePlusTwoDecision` → `PlayLastChancePlusTwoAction` or `KeepLastChancePlusTwoAndAcceptAction` (`LastChancePlusTwoDecision`)
- `gameComplete` → Match finished (`currentPlayerId == null`)

### Turn Manager & Penalty Manager
- **`TurnManager`:** Resolves `nextActivePlayer` and `otherActivePlayersInOrder` using stable player IDs and `TurnDirection`, automatically skipping finished players in both directions.
- **`DrawPileManager`:** Validates `availableDrawableCount` before mutating state; recycles `discardPile` (preserving `discardPile.last`) via `RandomSource` whenever `drawPile` empties mid-draw; triggers `DrawInsufficient` cleanly without partial mutation if cards are insufficient.
- **Penalty Coordination (`UnoGameEngine`):** Tracks `pendingPlusTwoPenalty` and `pendingWildDrawFour` strictly separately so `+4` cannot be stacked/escaped and finishing on `+2` or `+4` still delivers the full effect to the next eligible active player.

### Event System (`GameEvent`)
25 typed events: `GameStarted`, `CardsDealt`, `OpeningCardRevealed`, `TurnStarted`, `CardPlayed`, `CardDrawn`, `DrawnCardPlayable`, `ColourChanged`, `WildEffectResolved`, `PlusTwoStacked`, `PlusTwoAccepted`, `LastChanceDrawTaken`, `LastChancePlusTwoDecisionRequired`, `PlusFourApplied`, `PlayerSkipped`, `DirectionReversed`, `SkipEveryoneApplied`, `UnoDeclarationOpened`, `UnoDeclared`, `UnoMissed`, `PlayerFinished`, `DrawPileRecycled`, `InsufficientPenaltyCards`, `SpectatorEligible`, `GameFinished`.
CPU-drawn cards omit `visibleCard` (`null`) in `CardDrawn` / `LastChanceDrawTaken` so private CPU hands never leak into UI events.

### Randomness & Time Abstractions
- **`RandomSource`:** `SystemRandomSource` (unseeded `Random()` for production) and `SeededRandomSource(seed)` (deterministic Fisher-Yates shuffles and selections for tests).
- **`GameClock`:** `SystemGameClock` (`DateTime.now()`) and `FakeGameClock` (`advance(Duration)`) driving `UnoDeclarationWindow` (`2500 ms` default) without real-time sleeps.

---

## C. Public Interfaces (Stage 2 / Stage 3 Contract)

Import `package:uno_x/engine/uno_x_engine.dart`:

1. **Create / Start Match:**
   - `UnoGameEngine.start({required GameConfig config, RandomSource? randomSource, GameClock? clock, FirstPlayerPolicy? firstPlayerPolicy, InsufficientCardsPolicy? insufficientCardsPolicy, Duration unoWindowDuration})`
   - `UnoGameEngine.fromState({required GameState state, ...})`
2. **Read Safe State Snapshot (for Stage 2 CPU):**
   - `PlayerPerspectiveSnapshot snapshot = engine.snapshotForPlayer(cpuId);`
   - Exposes `snapshot.viewerHand`, `snapshot.players` (`PlayerSummary` with `cardCount`, `finishingPosition`, `hasDeclaredUno`), `snapshot.topDiscard`, `snapshot.activeColour`, `snapshot.direction`, `snapshot.currentPlayerId`, `snapshot.phase`, `snapshot.pendingPlusTwoPenalty`, `snapshot.pendingNormalDrawnCardId`, `snapshot.pendingLastChanceCard`, `snapshot.finishedOrder`, `snapshot.isGameComplete`.
3. **Obtain Legal Decisions:**
   - `List<GameAction> actions = engine.legalActionsForPlayer(cpuId);` (or `engine.legalActionsForCurrentPlayer()`)
   - Returns typed legal actions for the exact active `GamePhase` (including all 4 `ChooseWildColourAction` options when in `awaitingWildColour`, `PlayHeldPlusTwoAction` / `AcceptPlusTwoPenaltyAction` / `LastChanceDrawAction` in `awaitingPlusTwoDecision`, and `PlayLastChancePlusTwoAction` / `KeepLastChancePlusTwoAndAcceptAction` in `awaitingLastChancePlusTwoDecision`).
4. **Submit Action & Resolve Pending Decisions:**
   - `ActionResult result = engine.submitAction(selectedAction);`
   - Convenience helpers: `engine.chooseWildColour(playerId, colour)`, `engine.declareUno(playerId)`.
   - Check `result.isAccepted`, `result.isRejected` (`result.errorCode`, `result.message`), `result.isUnresolvedCondition`.
5. **Receive Results & Events:**
   - `result.events` (events emitted during that step)
   - `engine.events` (`Stream<GameEvent>`)
   - `engine.eventHistory` (`List<GameEvent>`)
6. **UNO Window & Lifecycle Queries:**
   - `engine.checkUnoTimeout()` (call on clock advance / tick)
   - `engine.currentPlayerId`, `engine.finishedPlayerIds`, `engine.isGameComplete`, `engine.isHumanFinished`, `engine.isSpectatorEligible`

---

## D. File Map

### Engine Source (`uno_x/lib/engine/`)
| File | Purpose |
|---|---|
| `uno_x_engine.dart` | Public library barrel export |
| `game_engine.dart` | `UnoGameEngine` state machine & API |
| `models/card_colour.dart` | `CardColour` enum |
| `models/card_type.dart` | `CardType` enum |
| `models/uno_card.dart` | Physical `UnoCard` model & validation |
| `models/player.dart` | `PlayerKind`, `Player`, `PlayerSummary` |
| `models/turn_direction.dart` | `TurnDirection` enum |
| `models/game_config.dart` | `PlayerSetup`, `GameConfig` |
| `models/game_phase.dart` | `GamePhase`, `PendingDecision`, `UnoDeclarationWindow` |
| `models/game_state.dart` | `GameState`, `PlayerPerspectiveSnapshot` |
| `abstractions/random_source.dart` | `RandomSource`, `SystemRandomSource`, `SeededRandomSource` |
| `abstractions/game_clock.dart` | `GameClock`, `SystemGameClock`, `FakeGameClock` |
| `abstractions/first_player_policy.dart` | `FirstPlayerPolicy` + Provisional/Random/Fixed |
| `abstractions/insufficient_cards_policy.dart` | `InsufficientCardsPolicy` + `UnresolvedInsufficientCardsPolicy` |
| `deck/deck_builder.dart` | 116-card `DeckBuilder` & validator |
| `rules/card_matcher.dart` | `CardMatcher` normal & `+2` rules |
| `rules/turn_manager.dart` | `TurnManager` active-player rotation |
| `rules/draw_pile_manager.dart` | `DrawPileManager` draw & discard recycling |
| `rules/game_invariants.dart` | `GameInvariants` verifier |
| `actions/game_action.dart` | Sealed `GameAction` hierarchy |
| `actions/action_result.dart` | `ActionResult`, `ActionStatus`, `ActionErrorCode` |
| `events/game_event.dart` | Sealed `GameEvent` hierarchy |

### Tests (`uno_x/test/engine/`)
| File | Coverage |
|---|---|
| `test_helpers.dart` | 116-card-conserving custom `GameState` fixture builder |
| `deck_test.dart` | 116-card composition, quantities, unique IDs, validation |
| `setup_test.dart` | Player counts, 7-card deal, opening wild/action skipping, policies, zero Flutter imports |
| `matching_test.dart` | Colour/number/action/wild matching, invalid plays, 1-card-per-turn |
| `normal_draw_test.dart` | Case A (play drawn only / keep / unplayable), Case B, pending-effect blocks |
| `wild_and_plus_four_test.dart` | Ordinary Wild, strict +4 draw & skip, no escape/stacking, final +4 finish |
| `plus_two_test.dart` | Cross-colour +2 stacking, accept, last-chance draw (non-+2 / PLAY / KEEP), final +2 |
| `skip_reverse_skip_everyone_test.dart` | Normal & 2p Skip/Reverse, Skip Everyone, finished-player exclusion |
| `uno_test.dart` | Human UNO window open/declare/timeout/no-double-timeout/late-reject, CPU auto-UNO, immediate finish |
| `finishing_and_lifecycle_test.dart` | Finishing ranks, rotation removal, spectator eligibility, private hand hiding |
| `recycling_test.dart` | Empty draw pile recycle, mid-draw recycle, unresolved insufficient-card preservation |
| `simulation_test.dart` | 60 full-game deterministic simulations with per-step invariant checks |

### Documentation (`docs/`)
- `docs/UNO_X_MASTER_SPECIFICATION.md`
- `docs/GAME_RULES.md`
- `docs/UI_UX_SPECIFICATION.md`
- `docs/TECHNICAL_ARCHITECTURE.md`
- `docs/DEVELOPMENT_ROADMAP.md`
- `docs/PROJECT_STATUS.md`
- `docs/phase_reports/STAGE_01_REPORT.md`

---

## E. Dependencies & Environment
- **Flutter:** `3.47.7` (`stable`)
- **Dart:** `3.13.5` (`windows_x64`)
- **Android SDK:** `36.1.0` (verified via `flutter doctor -v`)
- **Packages (`uno_x/pubspec.yaml`):** `flutter` SDK, `cupertino_icons: ^1.0.8`, `flutter_test` SDK, `flutter_lints: ^6.0.0`. Zero extra packages added.

---

## F. Verification Evidence
Commands run inside `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x`:

1. **`dart format .`**
   - Result: `Formatted 36 files (0 changed) in 0.18 seconds.` (exit code `0`)
2. **`flutter analyze`**
   - Result: `No issues found! (ran in 3.6s)` (exit code `0`)
3. **`flutter test`**
   - Result: `00:08 +45: All tests passed!` (exit code `0`)
   - Total tests passed: **45** (44 Stage 1 engine tests + 1 existing `widget_test.dart` smoke test)
   - Failed: **0**
   - Skipped: **0**
4. **Simulations (`test/engine/simulation_test.dart`):**
   - Count: **60** deterministic games (20 × 2-player, 20 × 3-player, 20 × 4-player)
   - Seeds: `1100–1119` (2p), `1200–1219` (3p), `1300–1319` (4p)
   - Policy: Random legal-action policy (card play preferred when available with 10% Case B random draw, 50% human UNO declaration vs timeout)
   - Result: **60/60** passed with **0** invariant violations (`GameInvariants.check` verified on every step of every game).

---

## G. Known Issues & Unresolved Decisions
1. **Unresolved Rule — First-Player Selection Policy:** Not finalized by user; isolated behind `FirstPlayerPolicy` (`ProvisionalFirstPlayerPolicy` used as temporary default).
2. **Unresolved Rule — Insufficient Recyclable Cards for Large Penalty/Draw:** Not finalized by user; isolated behind `InsufficientCardsPolicy` (`UnresolvedInsufficientCardsPolicy` preserves state safely, maintains 116-card conservation, emits `InsufficientPenaltyCards`, and returns `ActionStatus.unresolvedInsufficientCards`).
3. **Engine Single-Survivor Completion Rule:** When a player finishes leaving only 1 active player remaining (after resolving any final-card Wild/+4/+2 effect), that lone active player cannot play against an opponent and is automatically assigned the final finishing position so the game completes cleanly without invalid self-targeting turns.
4. **Pre-existing Git Working Tree:** Original files at repo root were moved into `Prompts & Rules/` prior to Stage 1; git index was left untouched.

---

## H. Stage 2 Instructions
In a new Antigravity conversation in `D:\Happy_Coding\My_Code_In_Github\UNO_X`:
1. Read `docs/PROJECT_STATUS.md`, `docs/TECHNICAL_ARCHITECTURE.md`, `docs/GAME_RULES.md`, and this report (`docs/phase_reports/STAGE_01_REPORT.md`).
2. Inspect `uno_x/lib/engine/uno_x_engine.dart` and verify `flutter analyze` + `flutter test` pass.
3. Build the Stage 2 CPU intelligence layer in a separate module (e.g., `uno_x/lib/cpu/`) that:
   - Uses `engine.snapshotForPlayer(cpuId)` exclusively (never reads `engine.state.players` hands of other players).
   - Queries `engine.legalActionsForPlayer(cpuId)` and submits chosen actions via `engine.submitAction(...)`.
   - Implements difficulty profiles, strategic evaluation, and `0.4s–1.8s` injectable thinking delays without duplicating any game rules.
