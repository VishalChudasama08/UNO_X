# Dual-Mode Architecture Specification (`CLASSIC` & `UNO-X`)

**Goal:** Support two cleanly isolated rule engines (`UnoXRuleEngine` and `ClassicRuleEngine`) sharing a unified Flutter presentation, animation, audio, and CPU orchestration infrastructure.

---

## 1. Core Design Principle
- **UI never hardcodes game rules.** Widgets and `GameSessionController` query the active engine (`UnoSessionEngine` / `GameModeConfig`) for legal actions, pending decisions, card points/scores, and mode capabilities (e.g., whether `+2` stacking / Last-Chance Draw / Spectator mode applies).
- **Zero regression on UNO-X:** The existing `UnoGameEngine` (`uno_x/lib/engine/game_engine.dart`) remains the authoritative engine for `GameMode.unoX`, preserving every invariant and all 91 existing tests.

---

## 2. Proposed Module Layout (`uno_x/lib/`)

```text
uno_x/lib/
├── engine/
│   ├── uno_x_engine.dart                 # Barrel export (existing + mode contracts)
│   ├── mode/
│   │   ├── game_mode.dart                # enum GameMode { classic, unoX }
│   │   ├── game_mode_config.dart         # Mode-specific setup (classicGoalPoints, etc.)
│   │   └── session_engine.dart           # Shared UnoSessionEngine interface
│   ├── classic/
│   │   ├── classic_deck_builder.dart     # Exact 108-card Classic deck
│   │   ├── classic_card_matcher.dart     # Classic matching (+4 anytime vs restricted per Q2)
│   │   ├── classic_scoring.dart          # 0-9 / 20 / 50 pt tally + multi-round goal check
│   │   └── classic_game_engine.dart      # Pure-Dart Classic state machine implementing UnoSessionEngine
│   └── ... (existing UnoGameEngine, models, rules, actions, events preserved)
│
├── cpu/
│   └── ... (existing CpuDecisionService / CpuMatchController querying active UnoSessionEngine & mode capabilities)
│
└── presentation/
    ├── animation/
    │   └── table_animation_controller.dart # Shared event-driven deal/draw/play/flip/burst coordinator
    ├── audio/
    │   ├── game_audio_service.dart         # audioplayers + AudioBackend test seam + lifecycle
    │   └── sound_effect.dart               # Semantic SoundEffect enum
    ├── cards/
    │   ├── dynamic_card_painter.dart       # CustomPainter card faces, diamond motif, wilds, backs
    │   └── uno_card_widget.dart            # Data-driven card widget using DynamicCardPainter
    └── ... (updated controllers, screens, overlays, theme)
```

---

## 3. Shared Engine Interface (`UnoSessionEngine`)
Both `UnoGameEngine` (UNO-X) and `ClassicGameEngine` (Classic) implement a pure-Dart interface (with zero `package:flutter` imports):

- **Metadata & Capabilities:**
  - `GameMode get mode`
  - `bool get supportsPointScoring` (`true` for Classic, `false` for UNO-X)
  - `int? get classicGoalPoints`
  - `Map<String, int> get cumulativeScoresByPlayerId`
  - `int get roundNumber`
- **State & Snapshots:**
  - `GameState get state`
  - `PlayerPerspectiveSnapshot snapshotForPlayer(String playerId)`
  - `PlayerPerspectiveSnapshot? humanSnapshot()`
  - `Player? get currentPlayer`, `String? get currentPlayerId`
  - `bool get isGameComplete`, `bool get isRoundComplete` (Classic round-end before match-end)
  - `bool get isHumanFinished`, `bool get isSpectatorEligible` (`false` in Classic)
- **Actions & Queries:**
  - `List<GameAction> legalActionsForCurrentPlayer()`
  - `List<GameAction> legalActionsForPlayer(String playerId)`
  - `ActionResult submitAction(GameAction action)`
  - `ActionResult chooseWildColour(String playerId, CardColour colour)`
  - `ActionResult declareUno(String playerId)`
  - `ActionResult startNextRound()` (Classic only; advances round while preserving cumulative scores)
  - `List<GameEvent> checkUnoTimeout()`
  - `List<GameEvent> get eventHistory`, `Stream<GameEvent> get events`, `Future<void> dispose()`

---

## 4. Mode Isolation Guarantees
1. **Deck Isolation:** `ClassicDeckBuilder` produces strictly 108 cards with **zero** `CardType.skipEveryone` cards; `DeckBuilder` (UNO-X) produces strictly 116 cards.
2. **State Isolation:** `ClassicGameEngine` and `UnoGameEngine` are freshly instantiated per match via `MatchSetupConfig.createEngine(...)`. Changing `GameMode` on `GameSetupScreen` only updates `MatchSetupConfig`, never an active session.
3. **Action Isolation:**
   - Classic never enters `awaitingPlusTwoDecision`, `awaitingLastChancePlusTwoDecision`, or `SpectatorEligible`.
   - UNO-X never uses Classic's multi-round point tally or `startNextRound()`.
4. **CPU Compatibility:** `CpuDecisionService` already inspects `legalActions` and `PlayerPerspectiveSnapshot`; adding a small mode-capability check ensures Classic CPUs never look for `SkipEveryone` or `+2` stacking and pick legal Classic moves cleanly across Easy/Medium/Hard.
5. **Restart & Play Again:**
   - **Restart** disposes/cancels all active timers, audio cues, and animation flights (`_lifecycleEpoch++`), then constructs a brand-new engine with the exact same `MatchSetupConfig` (preserving selected `GameMode`, goal points, and CPU setup, resetting scores & round to 1).
   - **Play Again** navigates back to Setup with previous `MatchSetupConfig` preselected, or starts a fresh session cleanly with zero leaked state.
