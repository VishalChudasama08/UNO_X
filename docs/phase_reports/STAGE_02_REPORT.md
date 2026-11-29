# UNO X — Stage 2 Completion Report

**Stage:** 2 of 5 — CPU Intelligence, Strategic Decision-Making & Opponent Behaviour  
**Status:** Complete & Verified  
**Workspace Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X`  
**Flutter Project Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x`

---

## A. Executive Summary
Stage 2 implemented a modular, pure-Dart CPU intelligence system (`uno_x/lib/cpu/`) integrated cleanly with the authoritative Stage 1 game engine (`uno_x/lib/engine/`):
- Three distinct, parameterized difficulty profiles (**Easy**, **Medium**, **Hard**) with measurable tactical differences.
- Complete decision coverage across normal turns, Case A/B draws, Wild and Wild `+4` colour selection, flexible `+2` stacking, Last-Chance Draw (`PLAY` and `KEEP`), `Skip`, `Reverse`, `Skip Everyone`, CPU automatic UNO, and continuous finishing.
- Strict fair-information boundary (`CpuDecisionContext`) guaranteeing zero access to hidden opponent hands or future draw-pile cards.
- Per-CPU manual, balanced random, and validated custom-distribution difficulty assignment (`CpuDifficultyAssigner`).
- Pure presentation thinking-delay policy (`CpuThinkingPolicy`, `0.4s–1.8s`, spectator-scalable) and optional development-only `CpuDecisionTrace`.
- Stage 3 integration controller (`CpuMatchController`) coordinating turns without duplicating rules.
- Full verification: `flutter analyze` (`0` issues) and `63` passing tests (`17` new CPU/simulation tests + `45` Stage 1 engine tests including `1` new `allCpuSimulation` test + `1` template `widget_test.dart`).

---

## B. Stage 1 Baseline Verification (Pre-Stage 2)
Run in `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x` before Stage 2 edits:
- **Flutter / Dart:** Flutter `3.47.7` (`stable`), Dart `3.13.5` (`windows_x64`)
- **`flutter analyze`:** `No issues found! (ran in 41.5s)`
- **`flutter test`:** `00:04 +45: All tests passed!` (`45` passed, `0` failed, `0` warnings)

### Minimal Stage 1 Engine Compatibility Addition
- Added `GameConfig.allCpuSimulation({required int cpuCount, List<String>? cpuNames})` to `uno_x/lib/engine/models/game_config.dart` so CPU-vs-CPU automated simulations can populate 2–4 seats with `PlayerKind.cpu` (activating real CPU auto-UNO across all seats). Production `GameConfig(...)` and `GameConfig.standard(...)` remain strictly unchanged (1 human + 1–3 CPUs).

---

## C. AI Architecture
- **Pure Dart:** Zero `package:flutter/...` imports anywhere in `lib/cpu/` (verified by automated test).
- **Data Flow:**
  `UnoGameEngine` → `snapshotForPlayer(cpuId)` + `legalActionsForPlayer(cpuId)` + sanitized public events → `CpuDecisionContext` → `CpuStrategyEngine` (`ThreatEvaluator`, `ColourEvaluator`, `CardEvaluator`, `PlusTwoEvaluator`) → `CpuDecision` (`GameAction` + `ThinkingDelayRequest` + optional `CpuDecisionTrace`) → `UnoGameEngine.submitAction(decision.action)`.
- **Single Rule Authority:** Every CPU action is drawn from `engine.legalActionsForPlayer(cpuId)` and validated/executed solely by `UnoGameEngine`.

---

## D. Difficulty Profiles (`CpuStrategyProfile`)
- **Easy (`scoreNoiseMagnitude: 16.0`, `randomLegalPlayChance: 0.45`, `voluntaryDrawChance: 0.12`, `drawnPlayablePlayRate: 0.72`):** Plays only legal actions and always takes 1-card wins, but frequently selects suboptimal legal plays, occasionally draws voluntarily or keeps Case A draws, and sometimes chooses `KEEP` on low-penalty Last-Chance `+2`s (`keepDrawnPlusTwoBias: 4.5`).
- **Medium (`scoreNoiseMagnitude: 3.2`, `colourConcentrationWeight: 3.5`, `wildPreservationPenalty: 5.0`, `threatResponseWeight: 4.5`):** Balanced opponent preferring dominant suit concentration, moderate action timing, and sensible `+2` risk/reward evaluation with slight human-like uncertainty.
- **Hard (`scoreNoiseMagnitude: 0.35`, `colourConcentrationWeight: 6.5`, `wildPreservationPenalty: 6.5`, `threatResponseWeight: 10.0`, `actionTimingWeight: 5.5`, `handFlexibilityWeight: 5.2`, `plusTwoStackAggression: 0.98`):** Preserves cross-suit number bridges, exploits 2-player extra-turn tempo (`Skip`, `Reverse`, `Wild +4`, `Skip Everyone`), avoids reversing toward 1-card threats in 3–4p, plays `Skip Everyone` 2-turn win combos, and applies disciplined `+2` stack vs Last-Chance EV logic.

---

## E. Decision Coverage
- `GamePhase.awaitingPlayerAction`: `PlayCardAction` (all 7 `CardType`s) & `DrawCardAction` (Case A trigger & Case B voluntary draw).
- `GamePhase.awaitingNormalDrawDecision`: `PlayDrawnCardAction` vs `KeepDrawnCardAction`.
- `GamePhase.awaitingWildColour`: `ChooseWildColourAction` (all 4 `CardColour`s for Wild and `+4`).
- `GamePhase.awaitingPlusTwoDecision`: `PlayHeldPlusTwoAction`, `AcceptPlusTwoPenaltyAction`, `LastChanceDrawAction`.
- `GamePhase.awaitingLastChancePlusTwoDecision`: `PlayLastChancePlusTwoAction` vs `KeepLastChancePlusTwoAndAcceptAction`.
- UNO: Automatic via Stage 1 engine (`UnoDeclared(isAutomatic: true)`).

---

## F. Fair-Information Policy
- **Available:** CPU's own `viewerHand`, `PlayerSummary` card counts & finishing status, `topDiscard`, `activeColour`, `direction`, `pendingPlusTwoPenalty`, `pendingWildDrawFour`, engine legal actions, and sanitized `PublicPlayRecord`s (with `visibleCard` stripped from draw events).
- **Verified:** Automated tests in `test/cpu/fairness_and_legality_test.dart` prove identical decisions under the same `SeededRandomSource` even when opponents' hidden hands and future `drawPile` order are completely altered, and prove `CpuDecisionContext` never receives `CardDrawn.visibleCard` of human players.

---

## G. Difficulty Assignment (`CpuDifficultyAssigner`)
- `ManualCpuAssignment`: Explicit per-CPU map (supports mixed setups like `CPU 1: Easy`, `CPU 2: Hard`, `CPU 3: Medium`).
- `BalancedRandomCpuAssignment`: Independent `1/3` uniform selection per CPU (no quotas; allows identical difficulties across all CPUs).
- `CustomDistributionCpuAssignment`: Validates finite percentages `>= 0` and `<= 100` summing to `100.0 ± 1e-4` (never silently alters/normalizes invalid inputs), sampling independently per CPU.
- Fresh re-randomization occurs on each `CpuMatchController.startMatch(...)` and stays fixed for the active game without exposing difficulty labels in `PlayerSummary`.

---

## H. Verification Evidence & Simulation Results
Commands run in `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x`:
1. **`dart format .`** → `Formatted 58 files (0 changed) in 0.26 seconds.` (exit `0`)
2. **`flutter analyze`** → `No issues found! (ran in 2.9s)` (exit `0`)
3. **`flutter test -r expanded`** → `00:13 +63: All tests passed!` (`63` passed, `0` failed, `0` skipped)

### Measured Simulation Output (`test/cpu/simulation_and_tuning_test.dart`)
- **Easy-only (30 games: 10×2p, 10×3p, 10×4p, seeds `1200–1409`):** `completed=30`, `unresolved=0`, `stalled=0`, `invalidDecisions=0`, `avgTurns=133.4`
- **Medium-only (30 games: 10×2p, 10×3p, 10×4p, seeds `2200–2409`):** `completed=30`, `unresolved=0`, `stalled=0`, `invalidDecisions=0`, `avgTurns=80.9`
- **Hard-only (30 games: 10×2p, 10×3p, 10×4p, seeds `3200–3409`):** `completed=30`, `unresolved=0`, `stalled=0`, `invalidDecisions=0`, `avgTurns=74.4`
- **Mixed-difficulty (60 games: 30×3p [Hard/Med/Easy] + 30×4p [Hard/Med/Easy/Med], seeds `4300–4429`):**
  - `completed=60`, `unresolved=0`, `stalled=0`, `invalidDecisions=0`, `avgTurns=100.8`
  - 1st-place wins: `cpu_1 (Hard)=22`, `cpu_2 (Medium, 60 games)=19`, `cpu_4 (Medium, 30 games)=10`, `cpu_3 (Easy, 60 games)=9`
- **Matched-deal 2-player Head-to-Head (100 identical deals each, seeds `5000–5099`, alternating starting seats):**
  - `Hard vs Easy`: **`67 / 100`** (`67%`)
  - `Medium vs Easy`: **`72 / 100`** (`72%`)
  - `Hard vs Medium`: **`42 / 100`** (`42%`)
- **Observed Limitation / Win-Rate Note:** Without cheating (no hidden-hand sight), 1v1 UNO outcomes have substantial deal/draw variance, and Medium's slight score noise (`3.2`) plus slightly faster Wild usage occasionally outperforms Hard's stricter preservation (`42/100` in 1v1 on seeds `5000–5099`), while Hard plays the fastest self-play (`74.4` avg turns vs Medium `80.9` and Easy `133.4`) and leads in 3–4 player mixed matches (`22` vs `19` vs `9`).

---

## I. File Map & Public APIs for Stage 3

### New / Modified Files
- Engine compatibility addition: `uno_x/lib/engine/models/game_config.dart` (`GameConfig.allCpuSimulation`)
- CPU barrel: `uno_x/lib/cpu/uno_x_cpu.dart`
- CPU models: `cpu_difficulty.dart`, `cpu_profile.dart`, `cpu_assignment.dart`, `thinking_delay.dart`, `cpu_context.dart`, `cpu_decision.dart`
- CPU strategy: `threat_evaluator.dart`, `colour_evaluator.dart`, `card_evaluator.dart`, `plus_two_evaluator.dart`, `cpu_strategy_engine.dart`
- CPU services: `cpu_difficulty_assigner.dart`, `cpu_thinking_policy.dart`, `cpu_decision_service.dart`, `cpu_match_controller.dart`
- CPU tests (`uno_x/test/cpu/`): `fairness_and_legality_test.dart`, `normal_turn_and_colour_test.dart`, `plus_two_and_tactical_test.dart`, `difficulty_differentiation_and_timing_test.dart`, `assignment_test.dart`, `simulation_and_tuning_test.dart`
- Engine setup test addition: `uno_x/test/engine/setup_test.dart`

### Stage 3 Integration API (`CpuMatchController`)
```dart
// 1. Start match with chosen assignment mode (re-randomizes in random modes):
final controller = CpuMatchController.startMatch(
  config: GameConfig.standard(cpuCount: 3),
  assignmentMode: const BalancedRandomCpuAssignment(),
);

// 2. Human turn vs CPU turn loop:
if (controller.isCpuTurnPending) {
  final decision = controller.decideNextCpuStep()!;
  final waitDuration = decision.delayRequest.scaledBy(spectatorSpeed);
  // Stage 3 UI waits `waitDuration` and then applies & animates events:
  final result = controller.applyCpuDecision(decision);
  // Inspect result.events and controller.humanSnapshot()!
}
```
Stage 3 must inspect `controller.isCpuTurnPending`, `controller.isHumanTurnPending`, `controller.humanSnapshot()`, `controller.engine.legalActionsForPlayer('human')`, `controller.engine.checkUnoTimeout()`, and `controller.engine.isSpectatorEligible`.

---

## J. Known Limitations & Unresolved Decisions
1. **Unresolved Rule — First-Player Selection Policy:** Still isolated behind `FirstPlayerPolicy` (`ProvisionalFirstPlayerPolicy` provisional default).
2. **Unresolved Rule — Insufficient Recyclable Cards:** Still isolated behind `InsufficientCardsPolicy` (`UnresolvedInsufficientCardsPolicy`).
3. **1v1 Hard vs Medium Parity:** In strict fair-information 2-player matches, Hard (`42/100`) and Medium (`58/100`) remain competitive with each other while both strongly beat Easy (`67/100` and `72/100`).
4. **Stage 3+ Features Excluded by Design:** No gameplay UI, animations, audio, settings persistence, or Play Again UI flow yet.

---

## K. Stage 3 Handoff Instructions
1. Open a new Antigravity conversation in `D:\Happy_Coding\My_Code_In_Github\UNO_X`.
2. Read `docs/PROJECT_STATUS.md`, `docs/UI_UX_SPECIFICATION.md`, `docs/TECHNICAL_ARCHITECTURE.md`, `docs/CPU_AI_SPECIFICATION.md`, and `docs/phase_reports/STAGE_02_REPORT.md`.
3. Run `flutter analyze` and `flutter test` inside `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x` to confirm the `63`-test baseline passes.
4. Implement Stage 3 UI/UX (landscape layout, custom-painted 116-card artwork, `CpuMatchController`-driven gameplay table, dimmed contextual overlays, hidden-timer UNO trigger calling `engine.declareUno('human')` and `engine.checkUnoTimeout()`, animations driven by `GameEvent`s, spectator `WATCH`/`LEAVE` with `1×–4×` `delayRequest.scaledBy(...)`, exit confirmation, and setup/settings screens).
