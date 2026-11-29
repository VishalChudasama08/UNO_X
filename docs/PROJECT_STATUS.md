# UNO X — Project Status (Continuity Source of Truth)

## 1. Project Roots & Locations
- **Workspace / Git Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X`
- **Flutter Project Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x`
- **Documentation Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\docs`
- **Stage 1 Report:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\docs\phase_reports\STAGE_01_REPORT.md`
- **Stage 2 Report:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\docs\phase_reports\STAGE_02_REPORT.md`
- **CPU AI Spec:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\docs\CPU_AI_SPECIFICATION.md`
- **Prompts & Rulebook:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\Prompts & Rules\`

## 2. Current Stage & Status
- **Stage 1 (Game Engine):** **COMPLETE & VERIFIED**
- **Stage 2 (CPU Intelligence & Strategic AI):** **COMPLETE & VERIFIED**
- **Next Stage:** **Stage 3 — Complete UI/UX, Gameplay Table & Animations** (not started)

## 3. Environment & Tooling Versions
- **Flutter:** `3.47.7` (channel `stable`, revision `abaf9c5237`)
- **Dart:** `3.13.5` (stable, `windows_x64`)
- **Android Toolchain:** Android SDK `36.1.0`, Platform `android-36.1`, build-tools `36.1.0`, OpenJDK `21.0.10`, all Android licenses accepted (via `flutter doctor -v`)

## 4. Dependencies & Versions (`uno_x/pubspec.yaml`)
- `environment.sdk`: `^3.13.5`
- `dependencies`: `flutter` SDK, `cupertino_icons: ^1.0.8` (template default; unused by `lib/engine/` and `lib/cpu/`)
- `dev_dependencies`: `flutter_test` SDK, `flutter_lints: ^6.0.0`
- **Engine & CPU External Dependencies:** None. Both `lib/engine/` and `lib/cpu/` are 100% pure Dart with zero `package:flutter` imports and zero network dependencies.

## 5. Implemented Features & Engine Compatibility Additions
### Stage 1 (Preserved & Tested)
- Pure-Dart `UnoGameEngine` (`uno_x/lib/engine/uno_x_engine.dart`) owning all rules: 116-card deck, 7-card deal, opening Wild/action skipping, normal matching, Case A & B drawing, Wild, strict Wild +4, cross-colour `+2` stacking & Last-Chance Draw (`PLAY`/`KEEP`), `Skip`, `Reverse` (with 2p behaviour), `Skip Everyone`, clock-driven UNO window (`2500 ms`) & 2-card penalty, continuous ranking, `SpectatorEligible`, and discard-pile recycling.
- **Stage 2 Minimal Engine Compatibility Addition:** Added `GameConfig.allCpuSimulation({required int cpuCount, List<String>? cpuNames})` to `uno_x/lib/engine/models/game_config.dart` so automated CPU-vs-CPU simulations can populate 2–4 `PlayerKind.cpu` seats without altering user-facing `GameConfig(...)` or `GameConfig.standard(...)` validation.

### Stage 2 (New)
- **CPU Strategy & Fair Information (`uno_x/lib/cpu/`):**
  - Restricted `CpuDecisionContext` built strictly from `PlayerPerspectiveSnapshot`, engine legal actions, and sanitized `PublicPlayRecord`s (never accesses hidden opponent hands or draw-pile order).
  - Three parameterized `CpuStrategyProfile` tiers (`easy`, `medium`, `hard`) evaluated across `ThreatEvaluator`, `ColourEvaluator`, `CardEvaluator`, `PlusTwoEvaluator`, and `CpuStrategyEngine`.
  - Complete decision coverage across all `GamePhase`s including Wild/+4 colour choice, Case A/B draw choices, `+2` stacking / accept / Last-Chance (`PLAY` vs `KEEP`), `Skip`, `Reverse`, `Skip Everyone`, and automatic CPU UNO.
- **Difficulty Assignment (`CpuDifficultyAssigner`):**
  - `ManualCpuAssignment`, `BalancedRandomCpuAssignment`, and `CustomDistributionCpuAssignment` with strict `CpuProbabilityDistribution` validation (`0–100`, finite, sum `100.0 ± 1e-4`, no silent normalization).
- **Thinking-Delay & Diagnostics:**
  - `CpuThinkingPolicy` returns `ThinkingDelayRequest` (`400–1800 ms`, `scaledBy(speedMultiplier)` for Stage 3 spectator `1×–4×`), with zero `Future.delayed` in core strategy.
  - Optional `CpuDecisionTrace` when `includeDiagnostics: true` (never logs hidden hands/deck).
- **Stage 3 Integration Contract (`CpuMatchController`):**
  - `CpuMatchController.startMatch(...)`, `isCpuTurnPending`, `isHumanTurnPending`, `humanSnapshot()`, `decideNextCpuStep()`, `applyCpuDecision(...)`, `stepCpuOnce()`.

## 6. Verification Results
- **Stage 1 Baseline (pre-Stage 2):** `flutter analyze` (`No issues found!`), `flutter test` (`45` passed, `0` failed).
- **Stage 2 Final (in `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x`):**
  - `dart format .` → `Formatted 58 files (0 changed) in 0.26 seconds.`
  - `flutter analyze` → `No issues found! (ran in 2.9s)`
  - `flutter test -r expanded` → `00:13 +63: All tests passed!` (`63` passed: `17` new CPU/simulation tests across 6 files + `45` engine tests including `1` new `allCpuSimulation` test + `1` existing `widget_test.dart`; `0` failed, `0` skipped).
  - **Simulations (`test/cpu/simulation_and_tuning_test.dart`):**
    - Easy-only (30): `30/30` completed (`avgTurns=133.4`), `0` stalled, `0` invalid
    - Medium-only (30): `30/30` completed (`avgTurns=80.9`), `0` stalled, `0` invalid
    - Hard-only (30): `30/30` completed (`avgTurns=74.4`), `0` stalled, `0` invalid
    - Mixed 3p/4p (60): `60/60` completed (`avgTurns=100.8`), wins `{cpu_1(Hard): 22, cpu_2(Med): 19, cpu_4(Med, 30 games): 10, cpu_3(Easy): 9}`
    - Matched-deal 2p Head-to-Head (100 deals each): `Hard vs Easy = 67/100`, `Medium vs Easy = 72/100`, `Hard vs Medium = 42/100`.

## 7. Known Bugs, Limitations & Unresolved Decisions
1. **Unresolved Rule — First-Player Selection Policy:** Isolated behind `FirstPlayerPolicy` (`ProvisionalFirstPlayerPolicy` default). Must be finalized by user.
2. **Unresolved Rule — Insufficient Recyclable Cards for Penalty/Draw:** Isolated behind `InsufficientCardsPolicy` (`UnresolvedInsufficientCardsPolicy`). Must be finalized by user.
3. **1v1 Hard vs Medium Parity:** In strict fair-information 2-player matches, Hard (`42/100`) and Medium (`58/100`) remain close due to UNO deal variance and Medium's slight unpredictability, while Hard leads 3–4p mixed play (`22` vs `19` vs `9`) and beats Easy `67/100`.
4. **Pre-existing Git Working Tree:** Original files moved into `Prompts & Rules/` prior to Stage 1 remain unstaged.

## 8. Exact Next Tasks (Stage 3)
1. Enforce landscape-left / landscape-right orientation and configure app theme/assets.
2. Build main menu, setup screen (2–4 players, manual/balanced/custom CPU difficulty config without showing difficulties during gameplay), and settings screen.
3. Build custom-drawn Flutter widgets/`CustomPainter` card faces for all 116 UNO X cards (including circular single-arrow `Skip Everyone`) and dark premium table layout.
4. Integrate `CpuMatchController` + `UnoGameEngine` (`humanSnapshot()`, `legalActionsForPlayer('human')`, `submitAction(...)`, `checkUnoTimeout()`), dimmed contextual overlays (Wild colour, `+2` challenge, Last-Chance `PLAY`/`KEEP`, Case A draw play/keep, `WATCH`/`LEAVE`, exit confirmation), hidden-timer UNO trigger, and `GameEvent`-driven animations + spectator `1×–4×` speed scaling.

## 9. Instructions for Continuing in a New Antigravity Conversation
1. Open a new Antigravity conversation in `D:\Happy_Coding\My_Code_In_Github\UNO_X`.
2. Read `docs/PROJECT_STATUS.md`, `docs/UI_UX_SPECIFICATION.md`, `docs/TECHNICAL_ARCHITECTURE.md`, `docs/CPU_AI_SPECIFICATION.md`, and `docs/phase_reports/STAGE_02_REPORT.md` first.
3. Run `flutter analyze` and `flutter test` inside `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x` to confirm the `63`-test baseline passes.
4. Run **UNO X Stage 3 — Complete UI/UX, Gameplay Table & Animations**.
