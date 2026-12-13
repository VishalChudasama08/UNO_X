# UNO KING / UNO Flutter Project — Complete Development Handoff

**Purpose:** Portable handoff for continuing this project in a fresh conversation with ChatGPT, Claude, Gemini, Antigravity, or another AI assistant.

**Workspace:** The user has worked in one workspace containing `uno/`, `uno_x/`, and `uno_web/`.

**Accuracy note:** This document is based on the user's descriptions, Antigravity reports pasted into the conversation, and decisions/prompts made in the conversation. It is not a fresh inspection of the current source tree. Historical implementation reports are not independent verification. Items whose implementation was not confirmed are marked pending or requiring verification.

---

# 1. Project Overview

The overall goal is a polished, offline UNO-style Android card game implemented natively in Flutter.

There are three separate workspace projects:

| Folder | Purpose | Known status |
|---|---|---|
| `uno_web/` | Extracted HTML5 reference game(s), including HTML/CSS/JavaScript, images, sprites and audio | Reference source; user played both candidate games |
| `uno_x/` | Earlier custom UNO-X Flutter project with its own custom rules | Separate project; development was paused while the user pursued a fresh recreation |
| `uno/` | New Flutter project created by Antigravity to recreate the original web game's experience | Main active project in the later conversation |

Do not confuse these projects or modify one when the task targets another.

The intended direction:

1. Recreate the original UNO game experience in native Flutter.
2. Establish a stable, understandable and maintainable foundation.
3. Then evolve it with custom rules and features, including the user's UNO-X mode.
4. Keep Classic/original gameplay and custom UNO-X rules clearly separated.

The user's stated starting goal was: **“the original UNO game experience recreated in native Flutter.”** They want a faithful recreation of the reference's screens, gameplay controls, visual behaviour, animations, sounds and effects—not merely a game inspired by it.

# 2. Main Product Goals

- Native Flutter application for Android.
- Offline gameplay; no backend or online multiplayer requirement.
- CPU opponents.
- Support the reference/game's player-count options.
- Preserve reference game flow, screens, rules, scoring, controls and match progression.
- Use the extracted reference source as the behavioural source of truth; do not assume generic UNO rules if source code can be inspected.
- The user explicitly chose literal asset reuse for the new `uno` project: original images, sprites, audio and other assets.
- Add the user's custom UNO-X mode after the original experience is established.

## Two intended modes

- **Classic:** recreate the original reference game's standard experience and rules.
- **UNO-X / Special:** the user's custom mode developed in the earlier UNO-X project.

The user has said that UNO-X remains to be integrated into the newer game. Antigravity previously reported a dual-engine implementation in `uno/`, but the user later described the full UNO-X mode as still remaining in the broader project plan. Therefore, the exact completeness and parity of UNO-X in `uno/` must be checked against the original `uno_x` source. Do not claim it is complete without inspection and tests.

# 3. Reference Game Discovery

The extracted workspace contains two distinct HTML5 games.

## Candidate A — `uno_web/uno_vertical/`

- Entry: `uno_web/uno_vertical/index.html`
- Display name observed: “Four Colors”.
- Portrait/vertical-oriented game; user confirmed it plays in portrait.
- Sources Antigravity identified:
  - `js/game.js`
  - `js/canvas.js`
  - `js/sound.js`
  - `assets/`
  - `assets/themes1/`
  - `assets/sounds/` with 21 MP3 files.
- Antigravity described a 108-card Classic deck, Classic/Special selector, 2–4 players, configurable 100–500 point goal, single-tap card play, CreateJS/TweenMax animations and Proton/Tween effects.

## Candidate B — `uno_web/uno_vertical/uno/`

- Entry: `uno_web/uno_vertical/uno/index.html`
- Display name observed: “4 COLORS MULTIPLAYER”.
- Landscape-oriented; user must rotate the phone to play.
- Sources Antigravity identified:
  - `uno/js/main.js`
  - `uno/js/CLang.js`
  - `uno/sprites/`
  - `uno/sounds/` with 8 OGG files.
- Antigravity described a 1920×1080 landscape game, 2–4 players, 250-point target, Howler.js audio and animated sprite-sheet overlays.

The user personally opened and played both games. They explained Candidate A is vertical, Candidate B requires phone rotation, and that the actual gameplay is similar while visuals, images and animations differ.

## Reference selection

The user wanted the new `uno` Flutter app to reproduce the original game as closely as possible and decided to provide the extracted `uno_web` ZIP to Antigravity.

The conversation does not preserve an explicit final declaration that Candidate A alone is the source for every rule, asset and effect. Candidate A was the main portrait/phone-first reference. Before changing source rules or asset mapping, inspect the current project docs and source to confirm which candidate was selected during implementation.

**Do not silently combine Candidate A and Candidate B behaviour.** If assets or effects from both are used, document which elements came from which candidate.

# 4. Classic Rules Audit — Antigravity Findings

Antigravity reported both candidates use a 108-card deck and both actually draw four cards for Wild Draw Four. Candidate B's tutorial text reportedly says “Wild Draw Three”, but its implementation uses four cards.

Reported card point values:
- Number cards 0–9: face value.
- Action cards: 20 points.
- Wild cards: 50 points.

Reported differences:

| Topic | Candidate A | Candidate B |
|---|---|---|
| Opening discard | Excludes Wild Draw Four; applies opening Skip, Reverse, Draw Two or Wild effects | Also applies Wild Draw Four on opening turn |
| Wild Draw Four | Playable anytime, even while holding another playable card | Human player can play it only when no other playable card is held |
| Drawing a playable card | Draw only when no playable card is held; if drawn card is playable, play it; no Keep/Pass choice | Same behaviour reported |
| Missed UNO declaration | CALL window about 1 second; penalty code reportedly commented out, so no +2 penalty | “1” button, about 2 seconds, +2 penalty if missed |
| Goal score | Configurable 100/200/300/400/500 | Fixed 250 |

The user and Antigravity discussed Q1–Q4. Antigravity's later completion summary stated that the implemented Classic engine followed these decisions:

- Q1: exclude Wild Draw Four from opening discard; apply opening Skip, Reverse, Draw Two and Wild effects.
- Q2: Wild Draw Four playable anytime.
- Q3: drawing only when no playable card is held; if drawn card is playable, it must be played immediately; no Keep/Pass.
- Q4: 2000 ms UNO declaration window and +2 penalty on timeout.
- Candidate A configurable target 100–500 points.

**Important discrepancy:** Q4 as reportedly implemented (2000 ms/+2 penalty) differs from Candidate A's reported source behaviour (about 1 second/no penalty). This may be a deliberate product choice or an unresolved mismatch. Inspect `CLASSIC_MODE_RULES.md` and current code to determine intended final behaviour. Do not silently “correct” it.

# 5. Earlier `uno_x` Flutter Project

Before the new `uno` project, the user developed a separate custom UNO-X Flutter project through five major stages.

Reported features:
- Flutter/Dart native implementation.
- Pure-Dart game engine.
- 116-card deck:
  - Four colours: Red, Green, Blue, Yellow.
  - 76 number cards.
  - 24 coloured action cards.
  - 4 ordinary Wild cards.
  - 4 Wild Draw Four cards.
  - 8 Skip Everyone cards.
- Custom rules such as flexible +2 stacking, Last Chance Draw, custom Wild Draw Four handling, Skip Everyone and spectator/finishing-order behaviour.
- CPU AI with Easy/Medium/Hard strategies and configurable CPU assignment.
- Documentation for rules, architecture, UI, CPU and QA.

Docs previously reported:
- `docs/GAME_RULES.md`
- `docs/TECHNICAL_ARCHITECTURE.md`
- `docs/UI_UX_SPECIFICATION.md`
- `docs/CPU_AI_SPECIFICATION.md`
- `docs/KNOWN_ISSUES.md`
- `docs/PROJECT_STATUS.md`
- `docs/QA_TEST_PLAN.md`
- `docs/QA_TEST_RESULTS.md`
- `docs/STAGE_01_REPORT.md` through `STAGE_05_REPORT.md`

The user later paused `uno_x` to create a fresh `uno` project based on the original web game.

The original UNO-X rules must be recovered from the actual `uno_x/docs/GAME_RULES.md` and engine source before porting. This handoff is not a replacement for those source-of-truth files.

# 6. New `uno` Flutter Project — Initial Antigravity Audit

Antigravity reported completing an initial Phase A audit of `uno/` and both reference candidates, with no Flutter/Dart code modified during that audit.

Reported details at that time:
- Root: `uno/`
- Android application ID: `com.example.uno_x` (verify current manifest; this may have changed).
- App name: `UNO X` at that audit point; later visible branding moved toward UNO KING.
- Version: `1.0.0+1`.
- Orientation: `sensorLandscape` at that time.
- Flutter 3.47.7 stable.
- Dart 3.13.5.
- Initially no external runtime package; Flutter SDK and `flutter_lints: ^6.0.0`.
- MainActivity had a SharedPreferences channel.

Reported architecture:
- Engine: `uno/lib/engine/`
  - 116-card deck builder, `UnoGameEngine`, `TurnManager`, `DrawPileManager`, `CardMatcher`, `GameInvariants`, `UnoDeclarationWindow`, sealed `GameAction` and `GameEvent`.
- CPU: `uno/lib/cpu/`
  - Easy/Medium/Hard strategies, manual/balanced-random/custom probability assignment, `ThinkingDelayRequest`, `CpuMatchController`.
- Presentation: `uno/lib/presentation/`
  - Welcome, main menu, game setup, How to Play, gameplay, results, settings screens.
  - Wild colour, +2 challenge, last-chance decision, normal draw decision, pause and spectator overlays.
  - CustomPainter card symbols.
  - FeedbackService with haptics and system click sound; music toggle initially a placeholder.

Historical baseline verification:
- `flutter analyze`: no issues.
- `flutter test`: 91 passed, 0 failed, 0 skipped.
- No Android phone was attached during that initial audit; only Windows, Chrome and Edge appeared.

These are historical results, not guaranteed current results.

# 7. New `uno` Project — Dual-Mode and Redesign Work Reported as Completed

Antigravity later reported implementing a major redesign and dual-mode architecture.

## 7.1 Dual-mode architecture reported

Reported components:
- `UnoSessionEngine`.
- `ClassicGameEngine`.
- `ClassicDeckBuilder`.
- `ClassicScoring`.
- Preserved custom `UnoGameEngine`.
- Shared `session_engine.dart` interface consumed by CPU match controller and game session controller.
- Mode selection and mode-aware help.

Classic implementation reported:
- 108-card deck, no Skip Everyone cards.
- Q1–Q4 behaviour listed in Section 4.
- Cumulative point scoring.
- Multi-round progression.
- Configurable target 100/200/300/400/500.

UNO-X implementation reported as preserved:
- 116 cards.
- 8 Skip Everyone cards.
- Flexible +2 stacking.
- Last-Chance Draw.
- Ordinal rankings.
- Spectator mode.
- 2500 ms UNO window.

The user later confirmed playing both modes with one CPU and said the new game was good compared with the older one. However, full parity with the old `uno_x` engine is not established by that statement.

## 7.2 Native visual redesign reported

Antigravity reported:
- Portrait-first orientation, responsive landscape support.
- Royal Cobalt default theme.
- Obsidian Slate and Emerald Felt selectable themes.
- Flutter CustomPainter card faces and backs.
- Redesigned welcome, menu, setup, help, gameplay, results and overlays.
- Four-quadrant active-colour wheel.
- Single-tap legal card play, press-down lift, horizontal drag/scroll safety, upward swipe play, invalid-tap shake and blocked-draw feedback.
- Action effect banner, discard flight/landing animation, colour ripple, draw-pile and UNO cues.
- Reduced-motion setting.

This report predates the user's later decision to use original web assets literally in the new `uno` project. Do not assume the earlier “zero copied images/sprites” requirement remains current.

## 7.3 Audio work reported

Antigravity reported:
- `audioplayers: ^6.1.0`.
- 14 synthesized WAV assets under `uno/assets/audio/`.
- AudioPlayersBackend and test-safe NoOpAudioBackend.
- Independent persisted music and SFX volumes.
- Haptics.
- Kotlin incremental build setting.

Inspect current files before assuming this is still the audio implementation.

## 7.4 Verification reported

Antigravity reported:
- `flutter analyze`: no issues.
- `flutter test`: 107 passed, 0 failed, 0 skipped.
- Physical device RMX2001, Android 11 API 30, connected over USB/ADB.
- Debug APKs installed and launched.
- Classic UNO and UNO-X Custom portrait modes tested.
- Settings screen inspected.
- No Flutter, AndroidRuntime or AudioPlayers errors in logcat.
- Audio focus gain confirmed.
- Project docs and reports updated.

These are Antigravity's reported results at that time. They have not been independently rerun for this handoff.

# 8. Important Gameplay Bug — UNO Declaration During Colour Selection

The user found this bug:

1. Human player has two cards: Red 2 and Wild Draw Four.
2. User plays Wild Draw Four.
3. Wild colour selection overlay opens.
4. The player now has one card and must declare UNO.
5. The colour-selection overlay prevents pressing the UNO button.
6. The UNO opportunity is missed.
7. Player receives two penalty cards.
8. With one CPU opponent, turn eventually returns to the user, but the hand has grown unexpectedly.

The user explained that the reference game has more complete interaction feedback:
- Clear turn-direction indicator.
- Clear indication of which player has the current turn.
- Skip-turn feedback.
- A separate decision popup when a drawn card is playable.
- Better contextual hints and controls.

The user realized screenshots of the Flutter app during debugging are not sufficient to reproduce the reference. The original `uno_web` game must be observed during actual play, including transient states and interactions.

## User's proposed observation method

1. Start screen recording.
2. Play a complete game on the original web reference.
3. Save the recording in the Antigravity workspace.
4. Ask Antigravity to inspect it deeply.
5. Observe screens, transitions, popups, turn indicators, draw/play flow, animations, effects and sounds.
6. Recreate that experience in Flutter.

The user considers this more accurate than relying only on screenshots or source-code inspection.

This project should combine source inspection with real gameplay observation and a feature-by-feature parity checklist.

# 9. Literal Asset Reuse Decision

The user explicitly selected:

> Literal asset reuse: Reuse original images, sprites, audio and other assets.

They wanted the new Flutter project to reproduce the web game as closely as possible, including pages, animations, sounds, effects, images and sprites.

A prompt was created asking Antigravity to create a new Flutter project named `uno` in the existing workspace, using the provided `uno_web` ZIP.

Important:
- This asset-reuse decision applies to the new `uno` project.
- Do not automatically apply the old “do not copy images/sprites” constraint from an earlier redesign prompt.
- The user's choice does not itself establish ownership or redistribution rights. Before publishing, document asset provenance and verify relevant licensing/permission.
- For local development, preserve original assets and document mappings unless the user requests otherwise.

# 10. UI Changes Requested for the New `uno` Project

The user provided screenshots of the web-style pages and annotated gameplay screenshots. A focused Antigravity prompt was created for these changes.

## 10.1 Home page
- Change `FOUR COLORS` to `UNO GAMES`.
- Keep background, four coloured buttons, PLAY button, layout, animations and visual style.

## 10.2 Second page
- Keep player-count selector.
- Keep goal-points selector.
- Keep Next button.
- Remove Classic/Special selector from this page.
- Keep/move How to Play access to the third page.

## 10.3 Third page
- Remove randomly displayed card (e.g. Green 8) and its left/right arrows.
- Add Classic/Special selector here.
- Keep Start and How to Play buttons.
- Preserve blue background, panel style and visual language.

Before removing Green 8 and arrows, the user requested a tiny inspection prompt to determine whether they have any gameplay purpose. Antigravity was asked to inspect:
- Whether the card is decorative/random or affects setup/gameplay.
- What left/right arrow callbacks do.
- Whether selection affects starting deck, initial discard or rules.
- Do not modify code before reporting.

The result of this inspection is not recorded. Verify before assuming it is safe to remove the feature.

## 10.4 Mode-specific How to Play
- Classic selected: show only Classic rules.
- Special selected: show Classic rules plus additional Special rules.
- Update when selected mode changes.
- Do not mix custom rules into Classic help.

## 10.5 Gameplay card back
- Replace `theme_front.png` artwork with `uno_card_back_side.png`.
- Replacement file was placed in the same directory as `theme_front.png`.
- Use original PNG directly; preserve transparency/aspect ratio.
- Apply consistently to relevant card backs.

## 10.6 Turn direction arrow
- Replace `item_arrow.png` with `item_arrow_sigle_small.png`.
- New PNG was placed in same directory.
- Match placement marked in annotated screenshot.
- Correctly communicate current direction.
- Do not alter turn/reverse rules.

## 10.7 Active colour indicator
- Move active-colour indicator from above central piles to the marked position below the central draw/discard piles.
- Preserve behaviour and update whenever active colour changes.

## 10.8 Live card counts
Show live counts for:
- Draw pile.
- Discard pile.
- Every player's hand.

Place pile counts near the corresponding pile and player counts near existing PTS labels. Keep score points separate from card counts. Use actual engine state and update after draws, plays, penalties, recycling and other hand changes.

## 10.9 Final results screen
The user wants:
- Winner clearly identified.
- Winner name and final points.
- Every other player's name and final points.
- Actual finishing order if available.
- Winner visually highlighted.
- Actual player names and scoring data.
- Support all configured player counts.

## 10.10 Intermediate round-results banner
The user clarified that another results-looking screenshot was an intermediate round result, not final match results.

Requirements:
- Clearly show round completion.
- Show round winner.
- Show points earned in that round.
- Show each player's updated cumulative match score.
- Show configured goal score (e.g. 300 PTS).
- Indicate another round follows.
- Provide Continue/Next Round action.
- Compact layout consistent with blue theme.
- Distinguish round points from cumulative points.
- Keep this separate from final match-results screen.

# 11. Gameplay Layout and Android Navigation Changes Requested

The user provided more screenshots with red and green annotations and requested a focused prompt.

## 11.1 Compact gameplay header

Current issue: large empty region between game header and top player's cards.

Requested header:
- Use `logo_p.png`, but show only the logo mark, not “FOUR COLORS” text/artwork.
- Game title: `UNO KING`.
- Smaller information line showing selected configuration, e.g. `4 Players | Classic | 100 PTS`.
- Settings icon on right.
- Compact header.
- Begin gameplay components immediately below with a small gap.
- Remove the unnecessary marked empty region.
- Use recovered vertical space to improve bottom player's hand area.
- Responsive across Android screen sizes.

## 11.2 Side-player hand safe area

Problem: Player 2 and Player 4 may hold many cards. Their cards can overlap Player 1's bottom hand or Player 3's top hand.

Requested:
- Define safe vertical area between top and bottom player card/label boundaries.
- Keep left/right player cards completely inside.
- Dynamically reduce card dimensions and/or overlap spacing as hand count increases.
- Preserve readability where possible.
- Apply to both side players.
- Use responsive constraints such as LayoutBuilder and calculated dimensions; no hardcoded phone-only values.

## 11.3 Bottom human hand expansion

Requested:
- Use horizontal area between inner boundaries of Player 2 and Player 4 card regions.
- Allow human hand to expand across that available width.
- Few cards: comfortable size/spacing.
- Many cards: progressively increase overlap and reduce card width as needed.
- Keep all cards visible and playable.
- Preserve single-tap play and animations.
- Do not overlap side players.
- Responsive to screen size and card count.

## 11.4 Android Back gesture and match preservation

Problem:
- Android edge-swipe Back closes app immediately.
- Reopening starts a new game; active match is lost.

Requested:
- Proper Flutter navigation handling such as `PopScope`.
- During gameplay, pause or ask confirmation instead of silently discarding match.
- Resume returns to exact same game state.
- Confirmed exit follows existing flow.
- Handle background/foreground, app switching, phone calls, Android pause/recreation.
- Persist actual engine state, not screenshot/UI state.
- Restore at least:
  - game mode
  - player configuration and names
  - every player's hand
  - draw/discard pile contents
  - active player and turn direction
  - active colour
  - scores and round/match progress
  - UNO declaration state and pending penalties
  - all other data required for valid continuation
- Save at safe transitions and lifecycle changes.
- Avoid restoring half-finished animation as inconsistent state.
- Setup/options screens navigate back normally.
- Main menu may show exit confirmation.

Do not claim this works until restoration has been tested after process interruption, not merely after opening a pause dialog.

# 12. CPU Intelligence Percentage Feature — Requested, Not Confirmed Implemented

The user requested an individual CPU intelligence feature on the third screen where game mode is selected.

Desired UI:
- Expandable dropdown labelled `CPU INTELLIGENCE`.
- One independent control per CPU.
- Each row shows CPU name, current percentage and horizontal slider.
- Range 0–100%.
- Slider similar to volume controls in settings.
- Percentage updates immediately.
- Dynamic controls:
  - 2-player match: 1 CPU.
  - 3-player match: 2 CPUs.
  - 4-player match: 3 CPUs.
- Player-count changes add/remove controls.
- CPU values are independent.
- UI fits phone screens and does not obscure Start or How to Play.
- Preserve setup values across navigation and save preferred values locally if appropriate.

## 12.1 Genuine intelligence, not a cosmetic slider

The user clarified that the project did not previously have intelligence percentages and wants the actual CPU intelligence system implemented first, then the UI.

Suggested bands in the prompt:

| Percentage | Intended behaviour |
|---|---|
| 0% | Very weak, mostly random legal choices |
| 25% | Basic decisions with occasional mistakes |
| 50% | Moderate/simple strategy |
| 75% | Strong game-state-aware decisions |
| 100% | Strongest practical available strategy |

Influence decisions such as:
- Playable card selection.
- Preserving valuable action cards.
- Wild colour choice.
- Use of Draw Two/Wild Draw Four.
- Response to opponents near winning.
- Hand reduction.
- Use of visible game state.

The user explicitly requested fair gameplay: the CPU must not see hidden opponent cards or future deck contents. Higher intelligence must not mean cheating.

At lower levels, introduce controlled imperfect decisions, but never illegal actions. All CPUs must use the same legal-action validation as the human player.

Different percentages should produce meaningfully different behaviour over multiple controlled matches, not merely different delays or displayed values.

Each CPU should be independently configurable, e.g. Player 2 25%, Player 3 75%, Player 4 100%.

Tests should cover legal decisions at all percentages, independent values, changing one CPU without affecting another, dynamic player controls, propagation to match creation, deterministic RNG injection and no regressions in Classic/Special.

**Status:** A detailed Antigravity prompt was generated, but the user has not reported that this feature has been implemented. Treat it as pending until source inspection confirms otherwise.

# 13. Repository Description

A short GitHub description was suggested:

> A native Flutter UNO card game featuring Classic and Special modes, original game assets, animations, sound effects, offline gameplay, and individually configurable CPU intelligence.

Suggested GitHub topics:
- `flutter`
- `dart`
- `uno-game`
- `card-game`
- `offline-game`
- `android-game`
- `cpu-ai`

The description mentions CPU intelligence, but that feature was only requested in the recorded conversation. Verify implementation before claiming it as an existing feature in formal project documentation. If not implemented, adjust the description to avoid overstating capabilities.

# 14. Developer Environment and Testing Constraints

The user develops on Windows 11 using Google Antigravity and tests Flutter apps on a real Android phone.

Known environment:
- ASUS Vivobook Go 15.
- Intel N305.
- 8 GB RAM.
- Windows 11.
- Flutter 3.47.7 and Dart 3.13.5 were reported for the new project.
- Android Studio/SDK and Flutter tools installed on D: drive.
- Real Android phone: realme 6 / RMX2001, Android 11 API 30.
- Physical testing over USB/ADB.
- The user does **not** want an Android emulator installed or used.

Typical commands:

```powershell
flutter analyze
flutter test
adb devices
flutter devices
```

Run on actual device:

```powershell
flutter run -d <device-id>
```

Use the actual device ID from `flutter devices`; never invent it.

The user may disconnect the phone (e.g. to take a call). Check device availability before physical testing. If unavailable, continue source analysis and automated tests, then request reconnection when device testing is needed. Never fall back to an emulator.

# 15. User's Preferred AI/Engineering Workflow

The user uses Antigravity to implement code and ChatGPT/other AI assistants to plan, inspect, prompt and reason about architecture.

Important preferences:

1. Inspect current code and docs before changing anything.
2. Use the actual reference. Inspect HTML/CSS/JS and play the reference; do not guess from screenshots alone.
3. Use screenshots and recordings. The user annotates screenshots with red/green/pink boxes to communicate exact layout requirements.
4. Work in focused phases: audit, plan, implement, test.
5. Preserve working behaviour. Do not rewrite a working game engine just to add a UI feature.
6. Test both modes. Shared presentation/session changes can affect Classic and Special/UNO-X.
7. Use the real Android phone. No emulator.
8. Keep offline support. Do not add backend requirements.
9. Report tests honestly. Distinguish static analysis, unit tests, widget tests, integration tests and real-device manual tests.
10. Update docs: status, architecture, rules, test plan, test results and change report.
11. Avoid unrelated redesigns.
12. Use real game-state values. Never hardcode scores, hand counts, player names or pile counts.
13. Classic rules must come from the selected reference; UNO-X rules must come from original UNO-X docs and engine.
14. Do not conflate modes. Keep rules isolated and share presentation only where appropriate.
15. Significant features need tests that prove behaviour, not just UI rendering.

The user likes detailed technical prompts for substantial Antigravity work, but concise prompts for small tasks. The user prefers practical, step-by-step pacing.

# 16. Recommended Professional Software Engineering Approach

This is a proposed engineering direction, not a claim that the current project already meets every item.

## 16.1 Establish the real repository state

Before work:
- Inspect `uno/`, `uno_x/`, `uno_web/`.
- Inspect Git status, current branch and recent commits.
- Inspect docs, tests, dependencies, Flutter/Dart versions, Android manifest/application ID and assets.
- Identify current entry points and architecture.
- Confirm which historical tasks have actually been completed.

Create an architecture map from actual files. Do not assume historical paths are still exact.

## 16.2 Separate domain logic from Flutter presentation

Recommended logical boundaries:

- **Domain:** card models, players, rules, actions, events, scoring, turn logic, match progression.
- **Application/session:** use cases, session orchestration, mode selection, persistence coordination.
- **Infrastructure:** local persistence, audio, preferences, asset loading and platform integration.
- **Presentation:** Flutter screens, widgets, overlays, animations and controllers/view models.

Game engines should not depend on Flutter widgets or BuildContext. Keep game rules testable in pure Dart.

## 16.3 Isolate Classic and UNO-X rules

Recommended approach:
- Share card/player primitives only where semantics genuinely match.
- Keep separate Classic and UNO-X rule engines or strategies.
- Use explicit mode configuration.
- Share a session contract only for operations both modes genuinely support.
- Avoid scattered `if (isClassic)` conditionals across UI and engine.
- Keep help, scoring and results mode-aware.
- Add tests proving one mode cannot accidentally apply the other's rules.

Do not force both modes into one generic rules engine if that makes rules ambiguous or fragile.

## 16.4 Deterministic tests

Inject random number generation or a seed into:
- Deck shuffling.
- CPU choices.
- Random starting player/card selection.
- Probabilistic intelligence behaviour.

This makes tests repeatable and bugs easier to reproduce.

## 16.5 Explicit game state

Represent and validate:
- Current player.
- Direction.
- Active colour.
- Hands.
- Draw/discard piles.
- Pending effects.
- UNO declaration state/deadline.
- Round and match scores.
- Current phase/decision overlay.

UI should render authoritative engine state rather than maintaining a second conflicting version.

## 16.6 Safe persistence

Use versioned serialization:
- Schema/version.
- Mode identifier.
- Engine state.
- Match configuration.
- Player identities/names.
- Pending action/declaration state.
- Timestamp if useful.

Validate loaded state. Handle corrupt, missing or incompatible saves gracefully. Save at safe transitions and use reliable/atomic writes where possible.

## 16.7 Animations are presentation, not game logic

Prefer event-driven animations:
- Engine emits event/state transition.
- Presentation animates it.
- Input locking prevents duplicate actions during transitions.
- Animation completion must not invent or change game rules.

## 16.8 Test pyramid

- Pure Dart unit tests for engines, scoring, turn order, legality and CPU strategy.
- Serialization/persistence tests.
- Widget tests for controls, overlays, setup and results.
- Integration tests for complete rounds/matches.
- Real-device manual checks for touch, layout, sound, lifecycle, performance and Android Back.

Passing `flutter analyze` does not prove game logic works. Passing unit tests does not prove parity with the web reference.

## 16.9 Maintainability and code health

Audit:
- Single responsibility.
- Duplicate logic/UI.
- Naming consistency.
- Error handling.
- Async lifecycle safety.
- Resource disposal.
- Audio player lifecycle.
- Asset declaration and unused assets.
- Accessibility and text scaling.
- Responsive layouts.
- Debug-only logging.
- Dependency compatibility.
- Reproducible builds.

Avoid architecture for its own sake. Prefer the smallest maintainable design that solves the actual problem.

# 17. Outstanding Work — Recommended Order

Re-check current source first because some items may have been completed since this conversation.

## Priority 1 — Current-state verification
- Inspect current `uno/` source and docs.
- Confirm project root and Git branch.
- Run `git status`.
- Run `flutter analyze`.
- Run `flutter test`.
- Check phone with `adb devices` and `flutter devices`.
- Identify which tasks in this handoff are implemented.
- Update `docs/PROJECT_STATUS.md` or create it if absent.
- Record actual current results.

## Priority 2 — Reference parity
- Record a full game session from the selected web reference.
- Inspect recording by meaningful state transitions.
- Inspect HTML/CSS/JS to confirm rules and callbacks.
- Create screen/state inventory, control interaction matrix, animation matrix and sound-event matrix.
- Compare Flutter against reference for:
  - Home page.
  - Player setup.
  - Mode selection.
  - How to Play.
  - Initial deal.
  - Normal turns.
  - Draw action.
  - Playable drawn-card decision.
  - Wild colour selection.
  - UNO declaration.
  - Penalty and skip effects.
  - Reverse direction.
  - Round results.
  - Match results.
  - Pause/settings.
- Resolve differences before calling recreation complete.

## Priority 3 — UNO declaration overlay bug
Reproduce:
- Hand: Red 2 + Wild Draw Four.
- Play Wild Draw Four.
- Colour picker opens.
- Player has one card.
- UNO declaration must remain available and usable.

Determine correct timing from reference. Ensure overlay cannot block declaration. Add regression tests.

## Priority 4 — Gameplay layout and feedback
Verify:
- Compact UNO KING header.
- Correct logo crop/use.
- Side-player safe area.
- Dynamic bottom hand width.
- Live card counts.
- Active-colour indicator location.
- Turn-direction arrow.
- Current-player and skip feedback.
- Drawn playable card popup.
- Round-results banner.
- Final match-results table.

Test different Android screen sizes and high hand counts.

## Priority 5 — Android Back and match persistence
- Back gesture behaviour.
- Pause/resume.
- Background/foreground.
- Process death/reopen.
- Phone-call interruption.
- Versioned save/restore.
- Corrupt save handling.
- Match-state integrity tests.

## Priority 6 — CPU intelligence
- Inspect current CPU controller and strategies.
- Design fair intelligence with no hidden information.
- Implement decision evaluation and controlled mistakes.
- Inject deterministic RNG.
- Add per-CPU 0–100% configuration.
- Add third-screen expandable slider.
- Persist preferred configuration.
- Test all percentage bands and combinations.

## Priority 7 — Integrate custom UNO-X mode
- Read original `uno_x/docs/GAME_RULES.md`.
- Inspect original UNO-X engine and CPU implementation.
- Compare with current Special mode in `uno/`.
- Identify missing custom rules and state.
- Port carefully into a separate engine/rules implementation.
- Preserve Classic engine untouched.
- Add mode-isolation tests.
- Add UNO-X-specific help and scoring/results behaviour.
- Test both modes on the real phone.

## Priority 8 — Professional engineering audit
Audit architecture, separation of concerns, domain models, state management, CPU strategy, persistence, error handling, tests, performance, resource lifecycle, responsive UI, accessibility, dependencies, documentation and build/release readiness.

Produce prioritized findings:
- Critical defects.
- High-priority maintainability issues.
- Medium-priority improvements.
- Low-priority cleanup.
- No-change recommendations.

Do not automatically perform a large rewrite. Propose a staged remediation plan and preserve working functionality.

# 18. Recommended Repository Documentation

Adapt to existing conventions; do not create empty files just to populate a folder.

```text
uno/
  README.md
  docs/
    PROJECT_STATUS.md
    PRODUCT_REQUIREMENTS.md
    REFERENCE_GAME_ANALYSIS.md
    REFERENCE_CONTROL_SPECIFICATION.md
    CLASSIC_MODE_RULES.md
    UNO_X_MODE_RULES.md
    MODE_ARCHITECTURE.md
    TECHNICAL_ARCHITECTURE.md
    UI_UX_SPECIFICATION.md
    CPU_INTELLIGENCE_SPECIFICATION.md
    AUDIO_DESIGN_SPECIFICATION.md
    SAVE_RESTORE_SPECIFICATION.md
    QA_TEST_PLAN.md
    QA_TEST_RESULTS.md
    KNOWN_ISSUES.md
    CHANGELOG.md
    reports/
```

README should describe:
- What the game is.
- Modes currently implemented.
- Features actually implemented.
- Flutter setup.
- How to run on a real Android device.
- How to run tests.
- Asset provenance/licensing note.
- Current limitations.

Keep documentation synchronized with actual code.

# 19. Instructions for the Next AI Assistant

1. Read this handoff before proposing work.
2. Ask which folder is the target only if the user's request is ambiguous.
3. Do not assume requested/planned features were implemented.
4. Treat Antigravity completion summaries as reported results, not independent verification.
5. Inspect source and docs before editing.
6. Preserve boundaries between `uno`, `uno_x` and `uno_web`.
7. Do not replace reference rules with generic UNO rules.
8. Do not merge Classic and UNO-X behaviour accidentally.
9. Do not remove UI elements until their callbacks and gameplay purpose are inspected.
10. Use annotated screenshots and recordings as concrete requirements.
11. Never use an Android emulator; use the real phone over USB/ADB.
12. Do not claim physical testing if only static analysis/unit tests were run.
13. Never invent test counts, device results, paths or implementation status.
14. Keep offline support unless the user explicitly changes it.
15. Prefer incremental changes and regression tests.
16. Explain important architectural trade-offs in practical language.
17. Antigravity prompts should be specific to the current codebase and require inspection before editing.
18. Keep the user informed about completed work, remaining work and decisions needed.

# 20. Current Status Snapshot

Best-known status from this conversation; not a fresh source inspection.

| Area | Known status |
|---|---|
| Original web reference | Two candidates inspected by user and Antigravity |
| New `uno` Flutter project | Created and significantly developed according to Antigravity reports |
| Classic mode | Reported implemented and tested |
| UNO-X/Special mode in new project | Reported by Antigravity as implemented in dual-engine architecture; parity with original `uno_x` still needs source verification |
| Home/setup/gameplay redesign | Multiple requested changes and implementation reports exist |
| Original asset reuse | Explicitly requested for new `uno` project |
| Replacement assets | Requested: `uno_card_back_side.png`, `item_arrow_sigle_small.png`, `logo_p.png` |
| Final results screen | All-player names and points requested |
| Intermediate round summary | Banner improvement requested |
| UNO declaration during colour popup | Bug identified; fix needs confirmation |
| Responsive side/player hand layout | Requested; implementation needs confirmation |
| Android Back and match restore | Requested; implementation needs confirmation |
| CPU intelligence percentage | Detailed prompt created; implementation not confirmed |
| UNO-X parity with old project | Needs verification and likely further integration |
| Best software engineering audit | Not yet performed in recorded conversation |
| Latest reported tests | Historical report: 107 passed; rerun on current source |
| Real phone | realme 6 / RMX2001, Android 11; normally tested over USB/ADB |

# 21. Product Vision

The desired result is a maintainable, polished, native Flutter UNO game that:
- Feels and behaves like the selected original reference.
- Has reliable and fair CPU opponents.
- Has complete gameplay feedback, animations, sound and effects.
- Works offline.
- Supports different Android phone sizes.
- Preserves matches across interruptions.
- Has clear Classic and custom UNO-X modes with isolated rules.
- Is tested with automated tests and on the user's real Android phone.
- Is documented well enough that another developer or AI can continue without guessing.

**Core principle:** Reproduce the reference accurately first, establish a strong and maintainable engineering foundation, then add custom UNO-X rules and advanced features without compromising the original Classic experience.
