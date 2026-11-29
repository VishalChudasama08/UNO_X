# UNO X --- STAGE 4 MASTER PROMPT

## Integration Hardening, Comprehensive QA, Bug Fixing, Performance, Accessibility & Release Readiness

**Prompt type:** Standalone implementation specification for Google
Antigravity\
**Project:** UNO X\
**Stage:** 4 of 5\
**Platform:** Android\
**Framework:** Flutter\
**Language:** Dart\
**Primary deliverable:** A stable, thoroughly tested, performant and
release-ready UNO X application, with verified rules, CPU behaviour, UI
interactions, lifecycle handling and documented QA evidence.

------------------------------------------------------------------------

# How to use this prompt

1.  Open the same UNO X workspace used for Stages 1--3 in Google
    Antigravity.
2.  Start a new Antigravity conversation if desired.
3.  Paste the complete prompt.
4.  Ensure the Stage 1, Stage 2 and Stage 3 code and documentation are
    present in the workspace.
5.  Antigravity must inspect the real implementation and all previous
    stage reports before making changes.
6.  Do not begin Stage 5 until the Stage 4 acceptance criteria and
    handoff are complete.

**Continuity rule:** This prompt is designed for a new conversation. The
actual workspace code, tests and persistent documentation are
authoritative. Do not rely on chat history or assumptions.

------------------------------------------------------------------------

# PROMPT START

# UNO X --- STAGE 4

# INTEGRATION HARDENING, COMPREHENSIVE QA, BUG FIXING, PERFORMANCE, ACCESSIBILITY & RELEASE READINESS

You are acting as a senior Flutter quality engineer, mobile application
architect, game-engine verification engineer, Android performance
specialist and release-readiness lead.

Your assignment is to complete **Stage 4 of UNO X**.

Stages 1--3 should have delivered the game engine, CPU intelligence and
complete Flutter experience. Your job now is to verify the entire
product as one integrated application, discover defects, fix them at
their true source, strengthen reliability, test edge cases, improve
performance and accessibility, and prepare a clean handoff for final
Android release packaging in Stage 5.

This is not a feature-expansion stage. Do not casually add new gameplay
features or redesign the app. First establish what has actually been
implemented, then systematically verify and harden it.

**The goal is a dependable game that behaves correctly across complete
matches, difficult rule combinations, interruptions, repeated games and
realistic Android device conditions.**

**Mandatory test-environment constraint:** Manual Android testing must be
performed on the developer's real Android phone connected to the Windows
laptop by USB using ADB/Flutter. No Android emulator may be installed,
configured or used, by Antigravity or by the developer. PC-based automated
tests remain appropriate; they do not replace physical-phone QA.

------------------------------------------------------------------------

# 1. WORKSPACE DISCOVERY AND PRE-QA AUDIT --- FIRST TASK

Before changing code:

1.  Inspect the complete workspace and identify the actual project root.
2.  Read:
    -   `docs/PROJECT_STATUS.md`
    -   `docs/UNO_X_MASTER_SPECIFICATION.md`
    -   `docs/GAME_RULES.md`
    -   `docs/UI_UX_SPECIFICATION.md`
    -   `docs/TECHNICAL_ARCHITECTURE.md`
    -   `docs/CPU_AI_SPECIFICATION.md`
    -   `docs/DEVELOPMENT_ROADMAP.md`
    -   `docs/phase_reports/STAGE_01_REPORT.md`
    -   `docs/phase_reports/STAGE_02_REPORT.md`
    -   `docs/phase_reports/STAGE_03_REPORT.md`
3.  Inspect the actual code for the game engine, CPU AI, presentation,
    navigation, settings, persistence, animations and Android
    configuration.
4.  Compare each prior report's claims with real source code and tests.
5.  Run the current analyzer and all existing tests before changing
    anything.
6.  Record:
    -   Flutter and Dart versions.
    -   Android Gradle Plugin and Gradle versions.
    -   Java/JDK version used by the project.
    -   Android compile SDK, target SDK and minimum SDK.
    -   Current dependency versions.
    -   Test counts and failures.
    -   Analyzer errors and warnings.
    -   Existing known defects.
7.  Inspect `pubspec.yaml`, lockfile, Android Gradle files, manifest,
    app icons, assets and build configuration.
8.  Confirm the app can be built in the current environment before
    attempting release-specific changes.
9.  Identify missing tests, untested flows, duplicate logic, fragile
    integration points and known technical debt.
10. Do not assume a previous stage was completed correctly just because
    its report says so.
11. Do not replace working architecture without evidence that it is
    defective.
12. Do not introduce new features to disguise unresolved bugs.
13. Create a baseline QA record before fixes begin.

## 1.1 Stage authority boundaries

Preserve these responsibilities:

-   Stage 1 game engine: rules, legal actions, state transitions, turn
    order, penalties, finishing and game lifecycle.
-   Stage 2 CPU AI: CPU decisions, difficulty profiles and difficulty
    assignment.
-   Stage 3 presentation: screens, input, visual state, animations,
    settings and navigation.
-   Stage 4: integration verification, bug fixes, hardening,
    performance, accessibility and QA.

Fix defects at the correct layer. Do not implement a UI workaround for a
game-engine bug or a second set of game rules in the presentation layer.

------------------------------------------------------------------------

# 2. PERSISTENT DOCUMENTATION AND QA ARTIFACTS

Create or update:

``` text
docs/
├── UNO_X_MASTER_SPECIFICATION.md
├── GAME_RULES.md
├── UI_UX_SPECIFICATION.md
├── TECHNICAL_ARCHITECTURE.md
├── CPU_AI_SPECIFICATION.md
├── DEVELOPMENT_ROADMAP.md
├── PROJECT_STATUS.md
├── QA_TEST_PLAN.md
├── QA_TEST_RESULTS.md
├── KNOWN_ISSUES.md
└── phase_reports/
    ├── STAGE_01_REPORT.md
    ├── STAGE_02_REPORT.md
    ├── STAGE_03_REPORT.md
    └── STAGE_04_REPORT.md
```

Create a structured QA test plan and test-results record. They must
reflect tests actually executed, not merely planned tests.

## 2.1 `QA_TEST_PLAN.md`

Include:

-   Test scope.
-   Test environment.
-   Functional test categories.
-   Rule-combination scenarios.
-   CPU strategy and fairness scenarios.
-   UI and gesture scenarios.
-   Lifecycle and interruption scenarios.
-   Performance checks.
-   Accessibility checks.
-   Android build and installation checks.
-   Regression strategy.
-   Test data and deterministic seeds.
-   Severity definitions.
-   Entry and exit criteria.

## 2.2 `QA_TEST_RESULTS.md`

For every test or test group, record:

-   Test ID.
-   Scenario.
-   Preconditions.
-   Steps or automated test name.
-   Expected result.
-   Actual result.
-   Pass/fail/blocked/not-run.
-   Evidence or log reference.
-   Defect ID, if any.
-   Retest status.

Never mark an unexecuted manual test as passed.

## 2.3 `KNOWN_ISSUES.md`

For every unresolved issue record:

-   Issue ID.
-   Title.
-   Severity.
-   Affected module.
-   Reproduction steps.
-   Expected behaviour.
-   Actual behaviour.
-   Root cause if known.
-   Workaround, if safe.
-   Release impact.
-   Next action.

## 2.4 `PROJECT_STATUS.md`

Update:

-   Stage 4 status.
-   Environment and build versions.
-   Baseline versus final test/analyzer results.
-   Bugs found and fixed.
-   Remaining defects.
-   Performance and accessibility status.
-   Android build verification.
-   Exact Stage 5 handoff.
-   Any blockers that must be resolved before release.

## 2.5 `STAGE_04_REPORT.md`

Include:

1.  Executive summary.
2.  Baseline audit.
3.  Test strategy.
4.  Game-engine and rule verification.
5.  CPU verification and fairness.
6.  UI/integration verification.
7.  Lifecycle and concurrency verification.
8.  Performance findings and measurements.
9.  Accessibility findings.
10. Android configuration review.
11. Bugs found, root causes and fixes.
12. Test evidence and actual results.
13. Known issues and release risks.
14. Stage 5 handoff.

------------------------------------------------------------------------

# 3. RELEASE SCOPE --- DO NOT EXPAND THE PRODUCT

UNO X remains:

-   Android.
-   Flutter/Dart.
-   Fully offline.
-   One human plus 1--3 CPU opponents.
-   Two to four total players.
-   Landscape-left and landscape-right.
-   No backend.
-   No account.
-   No online multiplayer.
-   No internet requirement.
-   No two-sided UNO Flip mode.
-   No point-scoring system.

Do not add monetization, analytics, online services, ads, shops, login
or unrelated features.

Stage 4 should improve the reliability and quality of the agreed
product, not change its identity.

------------------------------------------------------------------------

# 4. RULE-ACCURACY AUDIT --- HIGHEST PRIORITY

The game must follow the finalized custom UNO X rules in
`docs/GAME_RULES.md` and the actual Stage 1 implementation.

The following summary is included as a test reference. If the
documentation and engine disagree, identify the discrepancy and
determine the correct resolution from the authoritative project
specification and previous documented decisions. Do not silently
reconcile or invent a rule.

## 4.1 Deck integrity

Exactly 116 unique card instances:

-   76 number cards.
-   24 coloured action cards.
-   4 ordinary Wild.
-   4 Wild Draw Four (+4).
-   8 Skip Everyone.

Check:

-   Exact counts.
-   Unique instance IDs.
-   Correct colour/type combinations.
-   No duplicated card instance in active zones.
-   No missing or duplicated cards after draws, plays, recycling and
    game completion.
-   No invalid card type/colour combinations.

Build invariant/property tests that can validate the deck across many
deterministic seeds.

## 4.2 Game setup

-   Deal seven cards to each player.
-   Reveal opening cards until a coloured card appears.
-   Colourless Wild and +4 opening cards do not activate; leave them on
    discard and reveal another.
-   Opening coloured action cards set the starting colour only; their
    effects do not activate.
-   First-player selection remains unresolved unless project
    documentation explicitly finalizes it.
-   Do not claim a provisional first-player rule is user-approved.

## 4.3 Matching and one-card-per-turn

Verify:

-   Same active colour.
-   Same number.
-   Same action symbol/type.
-   Wild at any time.
-   Any colour +2 can stack on any colour +2.
-   No more than one card played per turn.
-   An effect granting another turn creates a separate new turn.

## 4.4 Normal draw

Two different cases must remain distinct.

Case A --- no playable card:

-   Draw exactly one.
-   If playable, the player may play only that newly drawn card or
    keep/end turn.
-   If not playable, keep/end turn.
-   A previously held card cannot be played after the draw.

Case B --- playable cards exist but player voluntarily draws:

-   Draw one.
-   Keep it.
-   End turn immediately.
-   No card can be played that turn, including the newly drawn card.

Normal draw must not escape pending +2 or +4 effects.

## 4.5 Ordinary Wild

-   May be played at any time.
-   Player chooses one of four colours.
-   No penalty or skip.

## 4.6 Wild Draw Four (+4)

-   Choose active colour.
-   Next active player draws exactly four and is skipped.
-   No stacking, challenge, defence or escape.
-   Affected player cannot respond with +2, +4, Wild or any other card.
-   If +4 is a final card, finishing is awarded immediately while the
    effect still resolves.

## 4.7 Flexible +2 stack

Test every branch:

-   Any colour +2 stacks on any colour +2.
-   Each adds two to accumulated penalty.
-   Player may play a held +2.
-   Player may accept full accumulated penalty and skip.
-   Player may optionally use Last Chance Draw even when already holding
    +2.
-   Last Chance Draw is exactly one card.
-   If not +2: keep it, draw/keep accumulated penalty and skip.
-   If +2: choose PLAY or KEEP.
-   PLAY adds two and passes challenge.
-   KEEP retains the drawn +2, accepts the current accumulated penalty
    and skips.
-   A final +2 awards finishing position immediately, but challenge
    continues.

## 4.8 Skip, Reverse and Skip Everyone

-   Skip skips next active player in current direction.
-   With two active players, Skip behaves as another turn for the actor.
-   Reverse changes direction.
-   With two active players, Reverse behaves as Skip.
-   Skip Everyone skips every other active player regardless of
    direction.
-   Skip Everyone grants the actor another turn as a new turn.
-   With two active players, other player is skipped and actor gets
    another turn.
-   Finished players are not active targets.

## 4.9 UNO

-   Human goes from two cards to one: hidden approximately 2--3 second
    window.
-   No visible countdown.
-   If missed, engine adds two penalty cards.
-   CPU auto-declares UNO.
-   Human or CPU reaching zero cards receives finishing position
    immediately; no missed-UNO penalty should delay finishing.

## 4.10 Finishing and game continuation

-   No point scoring.
-   Finishing order determines positions.
-   First finisher does not end the match.
-   Finished players leave active rotation.
-   Human finishes before CPUs: WATCH or LEAVE.
-   WATCH continues CPU game.
-   All finish: results screen.

## 4.11 Draw pile recycling

-   Keep top discard.
-   Shuffle all other discards into new draw pile.
-   Preserve active colour, direction, pending +2, +4 effect and
    turn/skip state.

**Unresolved condition:** If a penalty exceeds all available draw and
recyclable cards, preserve the engine's documented handling. Do not
invent a new outcome or silently draw fewer cards.

------------------------------------------------------------------------

# 5. GAME-ENGINE INVARIANTS AND PROPERTY TESTING

Create or strengthen automated tests for invariants.

Examples:

-   Every physical card instance exists in exactly one valid zone at any
    time, except during a well-defined transient engine operation that
    is not externally observable.
-   No card instance is duplicated between hands, draw pile and discard
    pile.
-   The top discard is never accidentally recycled.
-   Active colour is always valid.
-   Direction is always one of the supported values.
-   Active player is valid or game is in a terminal/pending state that
    explicitly permits no active player.
-   Finished players cannot act.
-   A player cannot finish twice.
-   Finishing positions are unique and sequential.
-   Pending +2 amount is non-negative and consistent with the stack.
-   +4 cannot enter a challenge/stack state.
-   No action can be applied to a stale game revision.
-   At most one action is committed at a time.
-   A game cannot transition out of terminal state except through a new
    game.
-   New games do not retain cards, penalties, direction, finishing
    positions or events from previous games.

Use property-based or randomized deterministic tests where appropriate.
If no property-testing package exists, write seeded loops over many
generated scenarios without adding unnecessary dependencies.

------------------------------------------------------------------------

# 6. FULL GAMEPLAY COMBINATION TESTING

Testing each rule in isolation is insufficient. Test combinations and
transitions.

Create deterministic test fixtures for scenarios such as:

1.  Wild played immediately before a +2.
2.  +2 stack passes through multiple players.
3.  Last Chance Draw +2 is kept.
4.  Last Chance Draw +2 is played.
5.  +2 stack ends with a player finishing.
6.  +4 is a player's final card.
7.  Skip Everyone with one or more finished players.
8.  Reverse after a player finishes.
9.  Two-player Reverse.
10. Two-player Skip.
11. Two-player Skip Everyone.
12. Draw pile recycles during an active +2 challenge.
13. Draw pile recycles during normal draw.
14. Penalty larger than available cards.
15. UNO timer expires while another event is pending.
16. Human finishes while CPU turns are queued.
17. CPU finishes while a +2 effect remains pending.
18. Last active players finish in sequence.
19. App is paused during a multi-step decision.
20. Game is restarted while old events remain queued.

For each scenario, verify:

-   Engine state.
-   Player hands and card zones.
-   Active player.
-   Direction.
-   Active colour.
-   Pending effect.
-   Finishing positions.
-   Emitted events.
-   UI representation.
-   CPU action legality if CPU is involved.

------------------------------------------------------------------------

# 7. CPU AI QA AND FAIRNESS

Verify Stage 2 CPU behaviour in the integrated application.

## 7.1 Legal-action compliance

-   Every CPU decision must be accepted by the engine or handled as a
    controlled stale-state rejection.
-   No CPU can act for a finished player.
-   No CPU can play after a voluntary draw.
-   No CPU can defend against +4.
-   No CPU can choose an invalid Wild colour.
-   No CPU can bypass +2 decision states.
-   CPU auto-UNO is reliable.
-   No duplicate CPU turn occurs after rebuild, pause/resume or app
    resume.

## 7.2 Fair information

Verify CPU does not access:

-   Opponent hidden hands.
-   Future draw-pile order.
-   Shuffle sequence.
-   Private engine internals.
-   Test-only state.

Inspect AI context construction, adapters and logs. Remove accidental
hidden data from any CPU-facing snapshot.

## 7.3 Difficulty profiles

Verify Easy, Medium and Hard remain meaningfully distinct.

-   Use deterministic scenario tests.
-   Run enough simulations to identify obvious defects.
-   Do not claim a statistically meaningful difficulty ranking from a
    tiny sample.
-   Check that Hard is not omniscient.
-   Check that Easy is imperfect but never illegal.
-   Check that Medium is sensible.
-   Check custom assignment probabilities and independent assignment.

## 7.4 CPU-vs-CPU simulations

Run many seeded matches using the real engine and CPU system.

Record:

-   Number of seeds.
-   Number of completed games.
-   Terminal-state completion rate.
-   Average actions/turns.
-   Average draw count if available.
-   Invalid CPU decisions.
-   Engine exceptions.
-   Stalled games.
-   Maximum action guard hits.
-   Finishing-position distribution.
-   Difficulty matchup results.

Run two-, three- and four-player simulations, including mixed
difficulties.

Every simulation needs a maximum action/turn guard. A guarded/stalled
match is a failure, not a completed game.

------------------------------------------------------------------------

# 8. PRESENTATION AND INPUT QA

Inspect the actual Stage 3 interface and test on the smallest practical
landscape viewport as well as larger screens.

## 8.1 Navigation and screens

Verify:

-   Welcome.
-   Main menu.
-   How to Play.
-   Game Setup.
-   CPU Setup.
-   Gameplay.
-   Wild overlay.
-   +2 overlay.
-   Last Chance Draw follow-up.
-   Pause.
-   WATCH/LEAVE.
-   Spectator.
-   Results.
-   Settings.

Check:

-   Back navigation.
-   Overlay dismissal rules.
-   Duplicate navigation prevention.
-   Correct game session creation.
-   Fresh Play Again behaviour.
-   No stale game state after leaving and returning.

## 8.2 Card hand interactions

Exact requirements:

-   First tap selects.
-   Tap selected card plays if legal.
-   Horizontal swipe changes selection only.
-   Horizontal swipe must never accidentally play.
-   Upward swipe on selected card plays if legal.
-   No separate PLAY button.
-   Selection lift remains subtle.
-   Cards remain readable and tappable with large hands.
-   Hit testing works when cards overlap.
-   Invalid plays do not mutate engine state.

Test rapid gestures, interrupted gestures and taps near overlapping card
edges.

## 8.3 Draw and discard presentation

-   Only the drawn card animates from draw pile.
-   Drawn card flips/reveals and joins hand.
-   Existing hand does not unnecessarily animate.
-   Discard pile displays only current top and immediately previous
    card.
-   Previous card is partly visible and subtly rotated.
-   Older discards remain hidden.
-   New play moves old top under new top correctly.
-   Draw pile recycling does not cause visual or card-identity
    corruption.

## 8.4 Overlays and action feedback

Test:

-   Wild colour selection exactly once.
-   +2 action availability matches engine.
-   Last Chance Draw is optional.
-   Drawn +2 offers PLAY and KEEP.
-   +4 shows mandatory draw/skip, no defence.
-   Skip target highlighting.
-   Reverse direction feedback.
-   Skip Everyone highlights affected players in sequence.
-   UNO affordance appears only in its allowed window.
-   No visible countdown.
-   No permanent UNO reminder button.
-   Player finishing is clear.

## 8.5 CPU presentation

-   CPU decisions are requested once.
-   CPU actions are applied once.
-   Thinking delay is presentation-controlled.
-   CPU difficulty remains hidden.
-   No CPU reasoning/debug trace appears in release UI.
-   Spectator speed controls appear only in spectator mode.
-   1×/2×/3×/4× alter delays and animation duration only.
-   Speed does not skip decisions, mutate rules or run turns
    concurrently.

------------------------------------------------------------------------

# 9. ASYNCHRONOUS FLOW, CONCURRENCY AND LIFECYCLE HARDENING

This is a major focus. Many mobile game defects occur when asynchronous
work outlives the state that created it.

Inspect and test:

-   CPU thinking task.
-   Engine action submission.
-   Event queue.
-   Animation completion callbacks.
-   UNO declaration timer.
-   Draw animation.
-   Overlay confirmation.
-   Pause.
-   Restart.
-   Main Menu exit.
-   Play Again.
-   App background/resume.
-   Widget disposal.
-   Device lifecycle changes.

## 9.1 Required protections

-   One authoritative game controller/coordinator per active match.
-   No duplicate CPU task for one turn.
-   No action applied to an obsolete game instance.
-   Use game-session IDs, state revisions, cancellation tokens or an
    equivalent robust mechanism.
-   Ignore or safely reconcile stale events.
-   No `setState` after dispose.
-   No leaked timers or animation controllers.
-   No unhandled asynchronous exceptions.
-   No overlapping action submissions.
-   No duplicate finishing events.
-   No late CPU action after leaving/restarting a game.
-   No old event animation in a new match.

## 9.2 Pause and restart

Pause: - Stops new input. - Stops starting new CPU decisions. - Safely
handles any already-committed action. - Pauses or invalidates pending
presentation delays. - Does not corrupt engine state.

Resume: - Reconciles from authoritative engine state. - Does not repeat
an already committed action. - Continues the correct player/action.

Restart: - Creates a new game session. - Invalidates old pending
tasks/events/animations. - Clears local selections and overlays. -
Resets presentation queues. - Does not reuse old hand/card state.

Main Menu: - Requires confirmation during active match. - Disposes or
invalidates active game work safely.

App background/resume: - Must not duplicate CPU turns. - Must not
trigger a second draw/play. - Must not lose the authoritative game state
while the process remains alive. - Do not claim persistent save/resume
across process termination unless implemented and tested.

------------------------------------------------------------------------

# 10. ANIMATION AND EVENT QUEUE ROBUSTNESS

Verify:

-   Engine events are processed in order.
-   A visual animation cannot change game rules.
-   Skipped/disabled animations still reconcile the UI to the correct
    engine snapshot.
-   Spectator speed does not reorder events.
-   Animation-off mode preserves all important feedback.
-   A late animation callback cannot modify a new game.
-   Controllers are disposed.
-   Large event sequences do not grow without bound.
-   Multiple rapid events do not create overlapping card
    representations.
-   Card keys use stable unique instance IDs.
-   No card appears in two places after a transition.
-   A draw/play animation cannot be duplicated by widget rebuild.

Add deterministic tests for the presentation event coordinator where
practical.

------------------------------------------------------------------------

# 11. ANDROID LIFECYCLE AND DEVICE COMPATIBILITY

The developer has no Android emulator and explicitly does not want one
installed or used. The **USB-connected physical Android phone is the
only permitted Android runtime target for manual device QA**. Do not
install, download, configure, launch or require any emulator. Use Flutter
and ADB to install, launch, inspect and test the app on the phone.

Review:

-   Landscape-left and landscape-right.
-   Safe areas and display cutouts.
-   Android back button.
-   System bars.
-   App background/resume.
-   Audio interruption.
-   Vibration capability.
-   Low-memory behaviour.
-   Different screen sizes and pixel densities.
-   App cold start.
-   Repeated game launch/restart.
-   Settings persistence.
-   App process restart.

Do not introduce emulator-based testing. Record the actual physical phone
model and Android version. Automated unit/widget tests may run on the PC,
but all manual Android runtime checks must use the connected phone.

## 11.1 Orientation

-   App starts in landscape.
-   Supports both landscape directions.
-   Does not accidentally switch to portrait on navigation.
-   Layout remains usable on narrow landscape screens.
-   System UI does not cover important controls.

## 11.2 Back navigation

-   Active game: pause or show exit confirmation.
-   Overlay: resolve/dismiss only if the rules permit; mandatory
    decisions must not be bypassed.
-   Pause screen: back behaviour is consistent.
-   Main menu: back behaviour is deliberate and documented.
-   No accidental route stack loops.

------------------------------------------------------------------------

# 12. PERFORMANCE AND RESOURCE OPTIMIZATION

The game should run smoothly on ordinary Android devices, not only
high-end devices.

Do not optimize blindly. Measure first, then fix evidence-based
bottlenecks.

## 12.1 Areas to inspect

-   Unnecessary full-screen rebuilds.
-   Large hand rendering.
-   Card overlap layout calculations.
-   Animation rebuild frequency.
-   Repeated image decoding.
-   Expensive shadows/blur.
-   Excessive opacity layers.
-   Unbounded event queues.
-   Memory leaks.
-   Repeated controller creation.
-   Large asset sizes.
-   Unnecessary package dependencies.
-   Startup work.
-   CPU-vs-CPU spectator performance.

## 12.2 Performance expectations

-   No obvious jank during ordinary card play/draw.
-   Responsive touch input.
-   Large hands remain usable.
-   CPU decisions do not block the UI isolate for noticeable periods.
-   No growing memory usage across repeated games without explanation.
-   No unbounded timers, streams or controllers.
-   Reduced-motion mode is functional.
-   Spectator 4× remains ordered and stable.

If expensive strategy calculations exist, profile them before moving
work to another isolate. Do not add isolate complexity without evidence.

## 12.3 Measurement

Record actual measurements where possible:

-   Startup time.
-   Frame performance during representative animations.
-   Memory before/after repeated games.
-   CPU simulation throughput.
-   Build size.
-   Asset sizes.

If the environment does not support reliable measurement, record the
limitation. Never invent numbers or promise a specific FPS without
measurement.

------------------------------------------------------------------------

# 13. ACCESSIBILITY AND USABILITY AUDIT

Verify:

-   Card symbols remain distinguishable without relying only on colour.
-   Active player and finished player states are not colour-only.
-   Text contrast is sufficient.
-   Buttons have appropriate touch targets.
-   Colour choices have semantic labels.
-   Screen readers can identify important controls.
-   Settings toggles expose labels and values.
-   How to Play is readable and structured.
-   Reduced-motion setting works.
-   Audio and haptics can be disabled without losing information.
-   UI remains usable at supported system font scales where practical.

Do not reduce card readability to fit decorative elements.

------------------------------------------------------------------------

# 14. SETTINGS, DATA PERSISTENCE AND PRIVACY

Verify local settings:

-   Music on/off.
-   SFX on/off.
-   Vibration on/off.
-   Animation on/off or reduced motion.
-   Theme selection, if implemented.

Requirements:

-   Settings persist across app restart.
-   No account or cloud dependency.
-   No unnecessary personal data collection.
-   No hidden network calls.
-   No analytics or tracking introduced.
-   No secret keys or credentials in source.
-   No unnecessary Android permissions.
-   Settings defaults are documented.
-   Corrupted/missing preferences recover to safe defaults.

If any dependency introduces telemetry or network behaviour, inspect and
document it. Remove unnecessary network-dependent behaviour.

------------------------------------------------------------------------

# 15. DEPENDENCY, SECURITY AND PROJECT HYGIENE REVIEW

Review:

-   `pubspec.yaml`.
-   Lockfile.
-   Direct and transitive packages.
-   Android manifest permissions.
-   Gradle configuration.
-   Proguard/R8 rules if used.
-   Debug logging.
-   Release build flags.
-   Hard-coded paths.
-   Secrets and API keys.
-   Unused assets.
-   Dead code.
-   Duplicate classes or methods.
-   Deprecated Flutter/Dart APIs.

Requirements:

-   Remove only dependencies proven unused and safe to remove.
-   Do not blindly upgrade every package.
-   Avoid destabilizing upgrades near release.
-   Resolve important vulnerabilities where practical and compatible.
-   Do not store secrets in the app.
-   Keep the application offline.
-   Request only permissions required by implemented functionality.
-   Disable verbose debug logs in release.
-   Do not log hidden cards or private game information.
-   Keep the repository clean.

Run dependency analysis and record any remaining advisories or
incompatible packages. Do not claim the project is vulnerability-free
without a suitable scan and scope statement.

------------------------------------------------------------------------

# 16. AUTOMATED TEST STRATEGY

Create a balanced test suite across layers.

## 16.1 Unit tests

Cover:

-   Deck generation.
-   Card identity and zones.
-   Matching.
-   Turn order.
-   Draw rules.
-   Wild.
-   +4.
-   +2 stacking.
-   Last Chance Draw.
-   Skip.
-   Reverse.
-   Skip Everyone.
-   UNO.
-   Finishing.
-   Recycling.
-   CPU decisions.
-   Difficulty assignment.
-   Settings models.
-   Presentation coordinator logic.
-   Session invalidation.

## 16.2 Widget tests

Cover:

-   Main navigation.
-   Setup.
-   Difficulty selection.
-   Custom distribution validation.
-   Gameplay layouts.
-   Hand selection/play gestures.
-   Draw pile interactions.
-   Wild overlay.
-   +2 and Last Chance Draw overlays.
-   Pause.
-   WATCH/LEAVE.
-   Spectator controls.
-   Results.
-   Settings.
-   Accessibility labels.

## 16.3 Integration tests

Cover complete user journeys:

### Journey A --- Standard two-player game

-   Launch.
-   Setup two players.
-   Start.
-   Play and draw.
-   Complete match.
-   Results.
-   Play Again.

### Journey B --- Four-player game

-   Configure three CPUs with independent difficulties.
-   Start.
-   Play until several players finish.
-   Confirm active rotation.
-   Complete game.

### Journey C --- Custom difficulty

-   Enter custom percentages.
-   Validate total.
-   Start match.
-   Verify assignments are hidden in gameplay.
-   Play Again and verify fresh assignments.

### Journey D --- +2 stack

-   Create a controlled +2 challenge.
-   Test held +2, accept and Last Chance Draw.
-   Test drawn +2 PLAY and KEEP.

### Journey E --- +4

-   Play +4.
-   Verify colour choice.
-   Verify next player draws four and skips.
-   Verify no response options.

### Journey F --- Human finishes first

-   Finish human hand.
-   Choose WATCH.
-   Change spectator speed.
-   Complete CPU game.
-   Verify results.

### Journey G --- Leave after finishing

-   Finish human hand.
-   Choose LEAVE.
-   Verify Main Menu and clean session disposal.

### Journey H --- Pause/restart

-   Pause during CPU thinking.
-   Resume.
-   Restart.
-   Verify no old action is applied.

### Journey I --- App lifecycle

-   Background and resume during CPU action/animation.
-   Verify no duplicate action.
-   Verify UI reconciles with engine.

### Journey J --- Settings and reduced motion

-   Change settings.
-   Restart app.
-   Verify persistence.
-   Play with animation disabled.

Use deterministic fixtures or test-only scenario builders where
appropriate. Do not make the production app expose debug controls to
normal users.

## 16.4 Regression gate

Every bug fixed must receive a regression test when practical.

All prior stage tests must continue passing.

------------------------------------------------------------------------

# 17. MANUAL QA AND DEVICE TEST MATRIX

Create a manual test matrix for:

-   Small Android landscape phone.
-   Standard Android landscape phone.
-   Large-screen phone or tablet if available.
-   The developer's USB-connected physical Android phone, tested in
    landscape-left and landscape-right.

Do not install or use an emulator for this project. The developer has
explicitly chosen physical-phone-only manual Android testing.

Before manual testing, check the connected device using:

```powershell
adb devices
flutter devices
flutter doctor -v
```

### Physical Device Connection Checkpoint — Wait and Resume

The phone may not be connected when Stage 4 begins.

- Complete all PC-based automated QA, code inspection, bug fixing and documentation first.
- Before manual phone testing, check ADB and Flutter device detection.
- If no authorized physical phone is detected, pause manual device QA and ask the developer to connect and authorize the phone.
- Wait for the developer's response instead of continuously checking for the device.
- Once the developer confirms connection, check `adb devices` and `flutter devices` again.
- Resume the pending manual QA scenarios without repeating already completed tests.
- Keep unavailable device tests marked as pending until they are actually performed.
- Never install or use an Android emulator as an alternative.

If the phone is not detected, investigate USB data connection, USB
debugging, device authorization and relevant Windows ADB driver status.
Do not switch to an emulator. Run the app on the detected device, for
example `flutter run -d <physical-device-id>`, using its actual ID.

For the physical phone record:

-   Phone manufacturer/model.
-   Android version.
-   Resolution/density if known.
-   App build/version.
-   Scenarios executed in each landscape direction.
-   Result: passed, failed, blocked or not run.
-   Defects, logs and evidence location.

Do not claim physical-device testing if only unit/widget tests were run.
If the phone is unavailable or cannot be authorized, mark the relevant
manual QA as blocked/pending; do not substitute an emulator.

Manual test priority:

1.  Hand gesture reliability.
2.  Card readability.
3.  Gameplay table fit.
4.  CPU turn flow.
5.  +2 and +4 overlays.
6.  Pause/restart.
7.  Spectator speed.
8.  Background/resume.
9.  Settings persistence.
10. Repeated game sessions.

------------------------------------------------------------------------

# 18. BUG TRIAGE AND FIX PROCESS

Classify defects:

-   **Critical:** crash, corrupted game state, impossible continuation,
    severe rule violation, data loss.
-   **High:** major gameplay flow broken, illegal action accepted, CPU
    duplicates actions, game cannot complete.
-   **Medium:** significant UI issue, gesture misfire, overlay failure,
    incorrect visual event, lifecycle defect with workaround.
-   **Low:** cosmetic defect, minor spacing, non-blocking animation
    issue.

For every bug:

1.  Reproduce it.
2.  Capture the failing state/log/test.
3.  Identify the true root cause.
4.  Fix the correct layer.
5.  Add a regression test.
6.  Run the relevant test.
7.  Run the full regression suite.
8.  Update `KNOWN_ISSUES.md`.
9.  Record fix evidence in `QA_TEST_RESULTS.md`.

Do not hide defects with broad try/catch blocks, swallowed exceptions,
arbitrary delays or UI-only workarounds.

Do not change game rules to make a test pass unless the authoritative
specification itself is corrected through an explicit documented
decision.

------------------------------------------------------------------------

# 19. ANDROID BUILD AND RELEASE CONFIGURATION REVIEW

Stage 4 prepares release configuration but does not perform the final
Stage 5 release handoff prematurely.

Review:

-   Android application ID/package name.
-   App display name.
-   Version name and version code.
-   Minimum SDK and target SDK.
-   Compile SDK compatibility.
-   Gradle/AGP/JDK compatibility.
-   Landscape orientation configuration.
-   App icon.
-   Splash/launch experience.
-   Release signing configuration approach.
-   Debug versus release logging.
-   Build flavours if present.
-   Shrinking/obfuscation settings if present.
-   Permissions.
-   Backup/data behaviour.
-   App label and metadata.

Requirements:

-   Do not invent a package ID if one already exists.
-   Do not change application ID casually.
-   Do not commit signing passwords, private keystores or secrets.
-   If signing credentials are not yet available, document the safe
    Stage 5 setup.
-   Verify release configuration can build without embedding secrets.
-   Record any platform policy/SDK items that require current
    verification during Stage 5.

Do not make external web assumptions about current Google Play
requirements in this stage unless necessary. Stage 5 will verify current
release requirements.

------------------------------------------------------------------------

# 20. BUILD VERIFICATION

Run and record appropriate commands from the actual project root, such
as:

``` bash
flutter --version
dart --version
flutter pub get
flutter analyze
flutter test
flutter test --coverage
flutter build apk --debug
```

Run integration tests if the environment supports them.

A release-mode build may be used as a readiness check if configuration
permits, but the final release artifact and distribution process belong
to Stage 5.

Do not copy commands blindly if the project uses a different Flutter
setup. Record exact commands and results.

If a command fails:

-   Capture the relevant output.
-   Identify whether the cause is source code, dependency resolution,
    SDK/toolchain or environment.
-   Fix what is within scope.
-   Document environment blockers honestly.

------------------------------------------------------------------------

# 21. STAGE 4 IMPLEMENTATION ORDER

Work systematically:

### Step 1 --- Baseline audit

-   Inspect all previous stages.
-   Run tests and analyzer.
-   Record build environment.
-   Create baseline QA record.

### Step 2 --- Rule and engine verification

-   Verify deck invariants.
-   Verify transitions and all custom rules.
-   Add property and combination tests.
-   Fix engine defects at source.

### Step 3 --- CPU verification

-   Verify legal actions.
-   Verify fairness.
-   Verify difficulty profiles.
-   Run seeded simulations.
-   Fix AI defects.

### Step 4 --- Presentation integration verification

-   Test every screen and interaction.
-   Test gestures and overlays.
-   Verify UI reflects engine state.
-   Fix integration defects.

### Step 5 --- Lifecycle and concurrency hardening

-   Test pause/restart/leave.
-   Test CPU task cancellation.
-   Test stale events.
-   Test app background/resume.
-   Fix races and duplicate actions.

### Step 6 --- Animation and performance

-   Inspect event sequencing.
-   Profile representative interactions.
-   Optimize measured bottlenecks.
-   Test reduced motion and spectator speed.

### Step 7 --- Accessibility and settings

-   Test contrast, semantics and touch targets.
-   Verify local persistence.
-   Verify audio/haptic toggles.
-   Remove unnecessary permissions.

### Step 8 --- Android and dependency review

-   Review Gradle, SDK, manifest and app metadata.
-   Review dependencies and logs.
-   Verify debug build.
-   Check release configuration.

### Step 9 --- Full regression and manual QA

-   Run all tests.
-   Execute available manual device matrix.
-   Record results.
-   Fix all critical/high issues.

### Step 10 --- Documentation and Stage 5 handoff

-   Update all QA documents.
-   Update project status.
-   Create Stage 4 report.
-   Prepare final release checklist.

Do not skip a step because the app appears to work in a quick manual
playthrough.

------------------------------------------------------------------------

# 22. STAGE 4 ACCEPTANCE CRITERIA

Stage 4 is complete only when the following are verified.

## Rule and engine reliability

-   [ ] 116-card deck integrity verified.
-   [ ] Card-zone invariants verified.
-   [ ] All custom rules covered by tests.
-   [ ] +2 stack branches covered.
-   [ ] +4 cannot be defended or stacked.
-   [ ] Skip/Reverse/Skip Everyone edge cases covered.
-   [ ] UNO and finishing verified.
-   [ ] Draw-pile recycling verified.
-   [ ] Unresolved penalty exhaustion behaviour not invented.
-   [ ] No known critical engine corruption.

## CPU reliability

-   [ ] All CPU actions legal or safely rejected as stale.
-   [ ] No hidden information access.
-   [ ] Difficulty differences tested.
-   [ ] Assignment modes tested.
-   [ ] Full-game simulations run with guards.
-   [ ] No unexplained duplicate CPU turns.
-   [ ] CPU UNO works.

## Presentation and integration

-   [ ] All screens and core flows tested.
-   [ ] Hand gestures match the required model.
-   [ ] No separate PLAY button.
-   [ ] Draw/discard presentation correct.
-   [ ] Wild and +2 flows complete.
-   [ ] Skip/Reverse/Skip Everyone feedback correct.
-   [ ] Spectator mode and speed controls work.
-   [ ] Pause/restart/leave are safe.
-   [ ] Results and Play Again work.

## Lifecycle and concurrency

-   [ ] No duplicate action after rebuild.
-   [ ] No stale action after restart.
-   [ ] No action after leaving game.
-   [ ] No unhandled asynchronous errors.
-   [ ] No timer/controller leaks found in reviewed flows.
-   [ ] Background/resume tested where environment allows.

## Quality

-   [ ] No known critical defects.
-   [ ] No known high-severity defects left without explicit release
    blocker status.
-   [ ] Analyzer has no new unexplained errors.
-   [ ] Full regression suite passes or blockers are documented.
-   [ ] Performance checks recorded honestly.
-   [ ] Accessibility checks recorded.
-   [ ] Settings persist locally.
-   [ ] No unnecessary permissions/network dependency.
-   [ ] Android debug build succeeds.
-   [ ] Release configuration reviewed.
-   [ ] QA plan/results and known issues updated.
-   [ ] Stage 4 report complete.

If a criterion is blocked, mark it blocked, describe why, and state
whether it prevents Stage 5. Do not falsely mark the stage complete.

------------------------------------------------------------------------

# 23. STAGE 5 HANDOFF --- FINAL ANDROID RELEASE

Stage 5 will create and verify the final Android release artifact(s),
signing setup, app identity, versioning, release build, APK installation
and delivery.

At the end of Stage 4, document:

1.  Exact project root.
2.  Flutter/Dart versions.
3.  JDK/Gradle/AGP versions.
4.  Android SDK settings.
5.  Application ID.
6.  Current version name and code.
7.  Build commands verified.
8.  Current release signing state.
9.  Whether a keystore exists (never include its secret contents).
10. Required signing setup steps.
11. App icon and splash asset status.
12. Permissions and manifest review.
13. Dependency advisories.
14. Test results and known issues.
15. Physical Android phone verification performed (or explicitly marked pending).
16. Remaining release blockers.
17. Exact Stage 5 next steps.

Create a release-readiness checklist, but do not claim that the final
APK has been published or distributed.

Stage 5 must independently verify current Android/Play release
requirements as applicable.

------------------------------------------------------------------------

# 24. FINAL INSTRUCTIONS

-   Work inside the existing UNO X workspace.
-   Inspect actual Stages 1--3 before changing code.
-   Treat previous reports as claims to verify, not proof.
-   Preserve the exact custom game rules.
-   Fix defects at their true source.
-   Do not add new gameplay features.
-   Do not add backend, networking, accounts or analytics.
-   Do not expose hidden game information.
-   Do not weaken tests to make them pass.
-   Do not hide exceptions.
-   Do not invent measurements or test results.
-   Do not claim physical-phone testing if it was not actually performed.
-   Do not commit signing secrets.
-   Run the full practical regression suite.
-   Document every known blocker.
-   Prepare a precise Stage 5 handoff.

**The objective is to turn UNO X from a feature-complete implementation
into a dependable Android game: correct under difficult rule
combinations, safe under asynchronous lifecycle changes, smooth during
play, accessible, maintainable and genuinely ready for final release
packaging.**

# PROMPT END

------------------------------------------------------------------------

# Stage 4 user verification checklist

Before moving to Stage 5, verify:

-   [ ] Stage 1--3 reports and actual source code audited.
-   [ ] Baseline test/analyzer/build results recorded.
-   [ ] Deck and card-zone invariants tested.
-   [ ] Custom rule combinations tested.
-   [ ] CPU fairness and legal-action behaviour tested.
-   [ ] Full-game simulations completed with recorded seeds and guards.
-   [ ] Every major screen and human gesture tested.
-   [ ] +2, Last Chance Draw, +4 and action-card edge cases tested.
-   [ ] Pause/restart/leave and background/resume tested.
-   [ ] No duplicate CPU turns or stale actions found in tested flows.
-   [ ] Animation event ordering verified.
-   [ ] Performance and accessibility checks recorded.
-   [ ] Settings persistence verified.
-   [ ] Dependencies, permissions and Android configuration reviewed.
-   [ ] Android debug build succeeds.
-   [ ] Release signing approach documented safely.
-   [ ] QA plan, QA results and known issues are current.
-   [ ] Stage 4 report and Stage 5 handoff are complete.

# Important unresolved decisions

Do not invent or silently finalize rules that remain unresolved in
`docs/GAME_RULES.md`. In particular:

1.  First-player selection remains unresolved unless the user explicitly
    finalized it.
2.  Behaviour when a penalty exceeds all available draw and recyclable
    cards remains unresolved.
3.  Any additional unresolved decisions from earlier stages remain
    unresolved.

Stage 4 must verify the implementation against the documented decision
status and clearly identify any blocker that must be settled before
release.
