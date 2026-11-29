# UNO X — CPU AI Specification (Stage 2)

## 1. AI Architecture & Module Boundaries
All Stage 2 CPU intelligence resides in pure Dart under `uno_x/lib/cpu/` (barrel export: `package:uno_x/cpu/uno_x_cpu.dart`) with **zero** `package:flutter/...` imports and **zero** network dependencies.

```text
uno_x/lib/cpu/
├── uno_x_cpu.dart                                    # Public Stage 2 barrel export
├── models/
│   ├── cpu_difficulty.dart                           # CpuDifficulty (easy, medium, hard)
│   ├── cpu_profile.dart                              # CpuStrategyProfile weights & tuning parameters
│   ├── cpu_assignment.dart                           # CpuProbabilityDistribution, CpuAssignmentMode, CpuMatchAssignments
│   ├── cpu_context.dart                              # Restricted immutable CpuDecisionContext & PublicPlayRecord
│   ├── cpu_decision.dart                             # CpuDecision & optional CpuDecisionTrace
│   └── thinking_delay.dart                           # ThinkingDelayCategory & ThinkingDelayRequest
├── strategy/
│   ├── threat_evaluator.dart                         # Public opponent threat & public miss estimation
│   ├── colour_evaluator.dart                         # Suit colour concentration, action quality & public pressure
│   ├── card_evaluator.dart                           # PlayCard, DrawCard (Case B), PlayDrawnCard vs KeepDrawnCard
│   ├── plus_two_evaluator.dart                       # +2 stack vs accept vs last-chance & PLAY vs KEEP
│   └── cpu_strategy_engine.dart                      # Unified scored-candidate & noise/tie-break selector
└── services/
    ├── cpu_difficulty_assigner.dart                  # Manual, BalancedRandom, CustomDistribution assignment
    ├── cpu_thinking_policy.dart                      # 0.4s–1.8s presentation delay suggestion policy
    ├── cpu_decision_service.dart                     # CpuDecisionService interface & StrategicCpuDecisionService
    └── cpu_match_controller.dart                     # Stage 3 integration adapter over UnoGameEngine
```

### Separation from Rules Engine
- `UnoGameEngine` (`lib/engine/`) remains the sole authority for legal actions, card matching, rotation, `+2`/`+4`/UNO/recycling rules, and state transitions.
- CPU logic never mutates `GameState` or `UnoGameEngine` directly; it produces a `CpuDecision` containing an engine-provided `GameAction`, which `CpuMatchController` submits to `UnoGameEngine.submitAction(...)`.

---

## 2. Fair Information Boundaries
`CpuDecisionContext` is constructed solely from:
1. `engine.snapshotForPlayer(cpuPlayerId)` (`PlayerPerspectiveSnapshot`): exposes **only** the acting CPU's `viewerHand` and public `PlayerSummary` metadata (`cardCount`, `finishingPosition`, `hasDeclaredUno`, `isActive`).
2. `engine.legalActionsForPlayer(cpuPlayerId)`: authoritative engine legal actions.
3. `CpuDecisionContext.sanitizePublicEvents(engine.eventHistory)`: projects only public play/colour/penalty/draw-count records, explicitly omitting `visibleCard` on `CardDrawn` / `LastChanceDrawTaken` so human-drawn cards never enter CPU context.

**Strictly inaccessible to CPUs:**
- Human or other CPUs' `Player.hand` lists.
- Remaining `drawPile` card order or contents.
- Engine RNG seeds or internal state not visible at a real table.

---

## 3. Difficulty Profiles & Implemented Parameters (`CpuStrategyProfile`)

| Parameter | Easy | Medium | Hard | Purpose |
|---|---|---|---|---|
| `scoreNoiseMagnitude` | `16.0` | `3.2` | `0.35` | Symmetric random perturbation (`[-mag, +mag]`) applied to candidate utility scores |
| `randomLegalPlayChance` | `0.45` | `0.0` | `0.0` | Chance Easy picks uniformly among legal `PlayCardAction`s (never skips 1-card win) |
| `voluntaryDrawChance` | `0.12` | `0.03` | `0.0` | Baseline willingness to draw voluntarily in Case B when playable cards exist |
| `colourConcentrationWeight` | `1.0` | `3.5` | `6.5` | Utility per card of matching suit in remaining hand |
| `wildPreservationPenalty` | `0.5` | `5.0` | `6.5` | Cost of spending ordinary `Wild` (or early 3–4p `Wild +4`) when coloured plays exist |
| `plusTwoPreservationPenalty` | `0.0` | `2.5` | `3.8` | Cost of spending `+2` in 3–4p without threat when ordinary plays exist |
| `threatResponseWeight` | `1.0` | `4.5` | `10.0` | Multiplier for disrupting opponents with `1–3` cards (`Skip`, `+2`, `+4`, `Skip Everyone`, `Reverse`) |
| `actionTimingWeight` | `0.0` | `2.8` | `5.5` | Penalty for wasting `Skip`/`Reverse`/`Skip Everyone` in low-impact 3–4p turns |
| `handFlexibilityWeight` | `0.2` | `2.4` | `5.2` | Value of preserving cross-suit number bridges and follow-up links |
| `plusTwoStackAggression` | `0.45` | `0.80` | `0.98` | Weight on stacking a held `+2` during a `+2` challenge |
| `lastChanceDrawTendency` | `0.40` | `0.35` | `0.22` | Baseline inclination toward Last-Chance Draw |
| `drawnPlayablePlayRate` | `0.72` | `0.94` | `1.0` | Probability of evaluating & playing a Case A newly drawn playable card |
| `keepDrawnPlusTwoBias` | `4.5` | `1.5` | `0.0` | Bias toward `KEEP` on small `+2` challenges after Last-Chance draws `+2` |

### Tuning Notes (Initial → Tuned)
During matched-deal simulation tuning:
1. Fixed an initial number-bridge heuristic that rewarded burning duplicate-number bridges early; reversed it so cross-suit number bridges are preserved (`-bridgeCount * handFlexibilityWeight * 0.45`).
2. Removed 2-player waiting penalties on `Skip`, `Reverse`, `+2`, and `Wild +4` because in 1v1 (`activeCount == 2`), `Skip`/`Reverse`/`Wild +4` immediately grant tempo/extra turns and `+2` directly pressures the sole opponent.
3. Tuned Hard's `wildPreservationPenalty` from `9.0` → `6.5`, `plusTwoPreservationPenalty` from `4.8` → `3.8`, `colourConcentrationWeight` from `6.0` → `6.5`, `threatResponseWeight` from `9.5` → `10.0`, and relaxed Wild preservation in late hands (`<= 3` cards) so Hard closes out matches aggressively instead of over-hoarding Wilds.

---

## 4. Decision Flow for Every Situation
1. **Normal Turn (`awaitingPlayerAction`):**
   - Emptying hand (`remainingHand.isEmpty`) scores `+1000.0` across all profiles.
   - Reaching UNO (`remainingHand.length == 1`) adds `+24.0 + handFlexibilityWeight * 1.2` plus a final-card flexibility bonus (retaining a `Wild` or matching-colour card).
   - Evaluates colour concentration, cross-suit number bridges, follow-up links, Wild/`+2` preservation, 2-player extra-turn combos, 3–4 player `Reverse` threat deflection (`nextThreat - prevThreat`), and `Skip Everyone` 2-turn finish combos.
   - `DrawCardAction` (Case B voluntary draw) is never picked at `<= 2` cards or by Hard (`-80.0`), rarely considered by Medium only on bloated `>= 6`-card Wild-only hands, and occasionally chosen by Easy (`voluntaryDrawChance: 0.12`).
2. **Normal Draw Decision (`awaitingNormalDrawDecision`):**
   - Evaluates `PlayDrawnCardAction` using `CardEvaluator.scoreCardPlay` vs `KeepDrawnCardAction` (`0.0`); Easy occasionally keeps via `drawnPlayablePlayRate: 0.72`.
3. **Wild / +4 Colour Selection (`awaitingWildColour`):**
   - Scores all 4 `CardColour`s via `ColourEvaluator.scoreColours`: suit count, action-card strength, distinct numbers, plus (Medium/Hard) public colour-miss inference and threat-colour avoidance.
4. **Pending +2 Challenge (`awaitingPlusTwoDecision`):**
   - Scores `PlayHeldPlusTwoAction` (stacking `+2`, favouring matching remaining suit or winning immediately), `AcceptPlusTwoPenaltyAction`, and `LastChanceDrawAction` (evaluating `~6.9%` `+2` deck rate vs `1 + penalty` risk; Hard prefers `Accept` on `+2` with large hands and `LastChanceDraw` on larger stacks or critical threats).
5. **Last-Chance +2 Drawn (`awaitingLastChancePlusTwoDecision`):**
   - Explicitly scores `PlayLastChancePlusTwoAction` vs `KeepLastChancePlusTwoAndAcceptAction` (never hardcodes auto-play).
6. **UNO Declaration:**
   - Handled automatically by the Stage 1 engine whenever any `PlayerKind.cpu` player reaches 1 card (`UnoDeclared(isAutomatic: true)`).

---

## 5. Difficulty Assignment & Configuration (`CpuDifficultyAssigner`)
Supports three `CpuAssignmentMode` variants assigned once at match start and kept hidden from human gameplay UI:
1. **`ManualCpuAssignment`:** Explicit `Map<String, CpuDifficulty>` per CPU ID (validates all CPUs present).
2. **`BalancedRandomCpuAssignment`:** Independent uniform `1/3` random pick per CPU via `RandomSource.nextInt(3)` (no quota; e.g., `Hard/Hard/Hard` is valid).
3. **`CustomDistributionCpuAssignment`:** Independent sampling from `CpuProbabilityDistribution(easyPercent, mediumPercent, hardPercent)`. Validates finite values in `[0, 100]` summing to `100.0 ± 1e-4` without silent normalization.

Re-randomization occurs whenever `CpuMatchController.startMatch(...)` starts a new match in a random mode, and stays fixed during the active match.

---

## 6. Thinking-Delay Policy & Deterministic Testing
- **`CpuThinkingPolicy`:** Returns a `ThinkingDelayRequest` (`category`, `minDelay`, `maxDelay`, `suggestedDelay` in `400–1800 ms`, plus `scaledBy(double speedMultiplier)` for Stage 3 spectator `1×–4×` timing).
- Forced single-option turns (`400–750 ms`) are quicker than tactical `+2` decisions (`700–1800 ms`), and Hard is not artificially slower than Easy/Medium.
- Core CPU logic never calls `Future.delayed`; all randomness uses injected `RandomSource` (`SeededRandomSource` in tests, `SystemRandomSource` in production).
- Optional diagnostics: `CpuStrategyEngine(includeDiagnostics: true)` populates `CpuDecisionTrace` (candidate scores, rationale, public threat signals) without private opponent hands or draw-pile data.
