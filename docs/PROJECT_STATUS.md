# UNO X — Project Status (Continuity Source of Truth)

## 1. Project Roots & Locations
- **Workspace / Git Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X`
- **Flutter Project Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x`
- **Documentation Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\docs`
- **Stage 1 Completion Report:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\docs\phase_reports\STAGE_01_REPORT.md`
- **Prompts & Rulebook:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\Prompts & Rules\`

## 2. Current Stage & Status
- **Current Stage:** Stage 1 — Foundation, Domain Architecture & Complete Game Engine
- **Status:** **COMPLETE & VERIFIED**
- **Next Stage:** Stage 2 — CPU Intelligence & Strategic AI (not started)

## 3. Environment & Tooling Versions
- **Flutter:** `3.47.7` (channel `stable`, revision `abaf9c5237`)
- **Dart:** `3.13.5` (stable, `windows_x64`)
- **Android Toolchain:** Android SDK `36.1.0`, Platform `android-36.1`, build-tools `36.1.0`, OpenJDK `21.0.10`, all Android licenses accepted (via `flutter doctor -v`)
- **Note:** `flutter doctor -v` reported Visual Studio (Windows C++ desktop toolchain) not installed, which does not affect Android or pure-Dart/Flutter test execution.

## 4. Dependencies & Versions (`uno_x/pubspec.yaml`)
- `environment.sdk`: `^3.13.5`
- `dependencies`:
  - `flutter`: SDK
  - `cupertino_icons`: `^1.0.8` (existing template default; not imported by `lib/engine/`)
- `dev_dependencies`:
  - `flutter_test`: SDK
  - `flutter_lints`: `^6.0.0`
- **Engine External Dependencies:** None. `lib/engine/` uses pure Dart only.

## 5. Implemented Features (Stage 1)
- Pure-Dart, Flutter-UI-independent game engine under `uno_x/lib/engine/` (barrel export: `package:uno_x/engine/uno_x_engine.dart`).
- Exact 116-card deck (`DeckBuilder.buildStandardDeck()` + `DeckBuilder.validateDeck()`):
  - 76 number cards (`0` ×1, `1–9` ×2 per colour)
  - 24 normal coloured action cards (`Skip`, `Reverse`, `+2` ×2 per colour)
  - 8 custom `Skip Everyone` cards (×2 per colour)
  - 4 ordinary `Wild` + 4 `Wild Draw Four (+4)` cards
  - 27 coloured cards per colour (108 total) + 8 colourless Wild cards = 116 unique `UnoCard` instances.
- Initial setup & 7-card deal for 2–4 players (`GameConfig`: 1 human + 1–3 CPUs), skipping opening colourless Wild/+4 and non-activating opening coloured action cards.
- Normal card matching (`CardMatcher`) and one-card-per-turn enforcement.
- Both Normal Draw rules: Case A (no playable card → draw 1, play only newly drawn card or keep) and Case B (playable card held → draw 1, keep, immediate turn end).
- Ordinary `Wild` (4-colour choice, no skip, no penalty) and strict `Wild Draw Four (+4)` (colour choice, mandatory +4 draw and skip, no stacking/challenge/escape, immediate finish on final `+4` while still applying penalty).
- Flexible `+2` stacking across all colours (`PlayHeldPlusTwoAction`, `AcceptPlusTwoPenaltyAction`, `LastChanceDrawAction`, `PlayLastChancePlusTwoAction`, `KeepLastChancePlusTwoAndAcceptAction`, plus finishing during a `+2` stack).
- `Skip`, `Reverse` (including 2-player Skip-equivalent behaviour), and custom `Skip Everyone` (direction-independent skip of all other active players + separate new turn).
- Clock-driven internal UNO declaration window (`UnoDeclarationWindow`, default `2500 ms` via `GameClock`, `DeclareUnoAction`, `checkUnoTimeout()`, CPU automatic UNO declaration, immediate finish on final card).
- Continuous ranking (`finishedOrder`), finished-player exclusion (`TurnManager`), `SpectatorEligible` detection when human finishes with >= 2 active CPUs remaining, and automatic last-rank assignment when only 1 active player remains.
- Automatic discard-pile recycling (`DrawPileManager`) preserving `topDiscard`, `activeColour`, `direction`, pending `+2`/`+4`, and turn state.
- Typed domain actions (`GameAction`), structured results (`ActionResult`), 25 typed domain events (`GameEvent`), safe perspective snapshots (`PlayerPerspectiveSnapshot`), and invariant verifier (`GameInvariants.check`).

## 6. Architecture & Important File Paths
- `uno_x/lib/engine/uno_x_engine.dart` — Public barrel export.
- `uno_x/lib/engine/game_engine.dart` — `UnoGameEngine` state machine & public API.
- `uno_x/lib/engine/models/` — `card_colour.dart`, `card_type.dart`, `uno_card.dart`, `player.dart`, `turn_direction.dart`, `game_config.dart`, `game_phase.dart`, `game_state.dart`.
- `uno_x/lib/engine/abstractions/` — `random_source.dart`, `game_clock.dart`, `first_player_policy.dart`, `insufficient_cards_policy.dart`.
- `uno_x/lib/engine/deck/deck_builder.dart` — 116-card deck builder & validator.
- `uno_x/lib/engine/rules/` — `card_matcher.dart`, `turn_manager.dart`, `draw_pile_manager.dart`, `game_invariants.dart`.
- `uno_x/lib/engine/actions/` — `game_action.dart`, `action_result.dart`.
- `uno_x/lib/engine/events/game_event.dart` — Sealed `GameEvent` hierarchy.
- `uno_x/test/engine/` — 11 test files + `test_helpers.dart`.
- `uno_x/lib/main.dart` & `uno_x/test/widget_test.dart` — Unmodified Flutter template entry point & smoke test (kept intact for Stage 3).

## 7. Commands Actually Run & Verified Results
Run in `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x`:
1. `dart format .` → `Formatted 36 files (0 changed) in 0.18 seconds.`
2. `flutter analyze` → `No issues found! (ran in 3.6s)`
3. `flutter test` → `00:08 +45: All tests passed!` (44 engine tests across 11 files, including a 60-game deterministic simulation test, plus 1 existing `widget_test.dart` smoke test; 0 skipped, 0 failed).

## 8. Known Bugs & Limitations
- **Pre-existing git working-tree note (not created by Stage 1):** Before Stage 1 edits began, `git status` showed the original root rulebook/prompt `.txt`/`.md` files had been moved into `Prompts & Rules/` by the user without being staged. Stage 1 left git history untouched.
- **No known critical engine bugs.**
- **Scope exclusions (by design for Stage 1):** No CPU intelligence, no gameplay UI, no animations, no audio, no save/resume persistence, no Android release signing.

## 9. Unresolved User Decisions (Do Not Silently Finalize)
1. **First-player selection policy:** Currently isolated behind `FirstPlayerPolicy` using `ProvisionalFirstPlayerPolicy` (seat 0) as a temporary development default. Must be confirmed by user before release.
2. **Insufficient cards for a penalty/draw:** Currently isolated behind `InsufficientCardsPolicy` using `UnresolvedInsufficientCardsPolicy`, which aborts atomically, preserves full game state & 116-card invariant, emits `InsufficientPenaltyCards`, and returns `ActionStatus.unresolvedInsufficientCards`. Must be confirmed by user before release.
3. **Future-stage UI/App decisions (Rulebook Part 19):** Difficulty presets, Quick Play vs. Custom Game, names/avatars, table/card-back themes, audio assets, settings layout, save/resume behaviour.

## 10. Exact Next Tasks (Stage 2)
1. Implement strategic CPU decision profiles and difficulty configuration in a dedicated Stage 2 module (e.g., `uno_x/lib/cpu/`), consuming `UnoGameEngine.snapshotForPlayer(cpuId)`, `UnoGameEngine.legalActionsForPlayer(cpuId)`, and `UnoGameEngine.submitAction(...)` without duplicating rule logic.
2. Implement fair information boundaries (CPU inspects only `PlayerPerspectiveSnapshot`, never opponents' private hands).
3. Implement strategic scoring/selection across normal turns, Case A/B draw decisions, Wild colour selection, +2 stacking / accept / last-chance / PLAY-vs-KEEP, Skip/Reverse/Skip Everyone targeting, and randomized thinking delay (`0.4s–1.8s`) via injectable delay/random abstractions.
4. Add deterministic Stage 2 AI unit and match-simulation tests.

## 11. Instructions for Continuing in a New Antigravity Conversation
1. Open a new Antigravity conversation in `D:\Happy_Coding\My_Code_In_Github\UNO_X`.
2. Read `docs/PROJECT_STATUS.md`, `docs/TECHNICAL_ARCHITECTURE.md`, `docs/GAME_RULES.md`, and `docs/phase_reports/STAGE_01_REPORT.md` first.
3. Run `flutter analyze` and `flutter test` inside `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x` to confirm the 45-test baseline passes.
4. Run **UNO X Stage 2 — CPU Intelligence & Strategic AI**.
