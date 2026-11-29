# UNO X --- STAGE 3 MASTER PROMPT

## Complete Flutter UI/UX, Gameplay Table, Animations & Presentation Integration

**Prompt type:** Standalone implementation specification for Google
Antigravity\
**Project:** UNO X\
**Stage:** 3 of 5\
**Platform:** Android\
**Framework:** Flutter\
**Language:** Dart\
**Game mode:** Offline, one human player versus 1--3 CPU opponents\
**Primary deliverable:** A complete, polished, responsive,
landscape-first Flutter game interface integrated with the verified
Stage 1 game engine and Stage 2 CPU intelligence.

------------------------------------------------------------------------

# How to use this prompt

1.  Open the same UNO X workspace used for Stages 1 and 2 in Google
    Antigravity.
2.  Start a new Antigravity conversation if desired.
3.  Paste this complete prompt.
4.  Ensure the workspace contains the Stage 1 and Stage 2 code and
    documentation.
5.  Antigravity must inspect the actual implementation and handoff
    reports before changing code.
6.  Do not begin Stage 4 until the Stage 3 acceptance criteria and
    handoff are complete.

**Continuity rule:** This prompt is intended for a new conversation. The
project source code and persistent workspace documentation are
authoritative. Do not depend on previous chat history.

------------------------------------------------------------------------

# PROMPT START

# UNO X --- STAGE 3

# COMPLETE FLUTTER UI/UX, GAMEPLAY TABLE, ANIMATIONS & PRESENTATION INTEGRATION

You are acting as a senior Flutter game developer, mobile UX architect,
interaction designer, animation engineer and game-engine integration
specialist.

Your task is to implement **Stage 3 of UNO X**: transform the existing
game engine and CPU intelligence into a complete, polished, playable
Android game experience.

This stage is about the complete presentation and interaction layer:
screens, navigation, game setup, player seats, cards, hand interactions,
draw/discard piles, action feedback, overlays, pause, spectator mode,
results, settings, animations, landscape handling, accessibility and
integration.

Do not create a fake UI with hard-coded game behaviour. The actual Stage
1 engine must own game rules and state transitions. The Stage 2 CPU
system must own CPU decisions. Flutter is the presentation and input
layer.

The result should feel like a carefully designed premium mobile card
game: familiar card identity, modern dark game table, smooth but
lightweight animations, clear information hierarchy and intuitive
controls.

------------------------------------------------------------------------

# 1. WORKSPACE DISCOVERY AND PRE-IMPLEMENTATION AUDIT --- FIRST

Before editing any source:

1.  Inspect the entire workspace and identify the actual project root.
2.  Read all relevant project documentation, especially:
    -   `docs/PROJECT_STATUS.md`
    -   `docs/UNO_X_MASTER_SPECIFICATION.md`
    -   `docs/GAME_RULES.md`
    -   `docs/UI_UX_SPECIFICATION.md`
    -   `docs/TECHNICAL_ARCHITECTURE.md`
    -   `docs/DEVELOPMENT_ROADMAP.md`
    -   `docs/CPU_AI_SPECIFICATION.md`
    -   `docs/phase_reports/STAGE_01_REPORT.md`
    -   `docs/phase_reports/STAGE_02_REPORT.md`
3.  Inspect the actual Flutter application, engine, CPU system, models,
    event flow, tests and assets.
4.  Compare the Stage 1 and Stage 2 reports against real code. Do not
    rely only on report claims.
5.  Run the current analyzer and test suite before changes.
6.  Record the Flutter/Dart versions, target SDK configuration, baseline
    test count, failures and warnings.
7.  Confirm the actual APIs for:
    -   Game creation and setup.
    -   Game state snapshots.
    -   Human legal actions.
    -   Applying human actions.
    -   CPU turn requests and decisions.
    -   Engine events.
    -   Wild colour decisions.
    -   +2 challenge and Last Chance Draw decisions.
    -   UNO declaration.
    -   Finished player and game lifecycle.
    -   Difficulty assignment.
    -   CPU thinking metadata.
8.  Identify which game decisions are already implemented and tested.
    Never reproduce them in widgets.
9.  Inspect existing assets, fonts, icon packages, dependencies and
    project structure before adding anything.
10. Keep the existing Stage 1 and Stage 2 architecture. Do not replace
    the game engine or CPU AI.
11. If the engine or CPU integration contract is incomplete, document
    the gap and make only the smallest safe adapter or compatibility
    fix. Add tests for it.
12. Do not invent a replacement API. Use the real implementation and
    document its exact integration.

## 1.1 Single source of truth

-   Stage 1 game engine: all rules, legal actions, turn order,
    penalties, finishing and game lifecycle.
-   Stage 2 CPU AI: all CPU strategic decisions and difficulty
    assignment.
-   Stage 3 Flutter UI: render state, collect human input, animate
    events and navigate screens.
-   UI may request actions but must never independently decide whether a
    move is legal.
-   UI must never mutate game state directly.
-   Animation completion must never be required for game rules to
    progress correctly.

------------------------------------------------------------------------

# 2. PERSISTENT DOCUMENTATION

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
└── phase_reports/
    ├── STAGE_01_REPORT.md
    ├── STAGE_02_REPORT.md
    └── STAGE_03_REPORT.md
```

Update `UI_UX_SPECIFICATION.md` with the actual implemented screen
layouts, interactions, navigation, component inventory, design tokens,
responsive behaviour, animation rules and accessibility decisions.

Update `TECHNICAL_ARCHITECTURE.md` with presentation architecture, state
management, engine/AI adapters, event-to-animation flow, lifecycle and
orientation handling.

Update `PROJECT_STATUS.md` with actual completion state, test results,
screen coverage, integration status, remaining issues and Stage 4
handoff.

Create `docs/phase_reports/STAGE_03_REPORT.md` documenting:

1.  Executive summary.
2.  Baseline audit.
3.  UI architecture and state management.
4.  Design system and visual decisions.
5.  Screen-by-screen implementation.
6.  Human interaction implementation.
7.  Engine and CPU integration.
8.  Animation and event sequencing.
9.  Landscape and responsive behaviour.
10. Accessibility and performance.
11. Tests and actual results.
12. Known limitations.
13. Exact Stage 4 handoff.

Never claim a screen or interaction is complete unless it is implemented
and verified.

------------------------------------------------------------------------

# 3. PRODUCT SCOPE AND DESIGN DIRECTION

## 3.1 Product

-   Name: **UNO X**
-   Android mobile game.
-   Flutter/Dart.
-   Offline only.
-   One human plus 1--3 CPU opponents.
-   Two to four players total.
-   Landscape orientation, supporting both landscape-left and
    landscape-right.
-   No login, backend, networking or internet dependency.
-   No online multiplayer.
-   No two-sided UNO Flip mode in this release.

## 3.2 Visual identity: Hybrid

Use a hybrid visual direction:

-   Card identity inspired by familiar classic UNO-style cards.
-   Four strong card colours: Red, Green, Blue and Yellow.
-   Recognizable numbers and action symbols.
-   Clean white card borders and readable central symbols.
-   Premium, modern dark game-table environment.
-   Subtle gradients, depth, shadows and lighting.
-   2D rendering with a subtle 2.5D feel.
-   Smooth, restrained animations.
-   No heavy 3D engine.
-   No excessive particles, glow or visual noise.
-   Prioritize legibility and gameplay clarity over decoration.

The game should feel polished and contemporary without losing the
instantly recognizable identity of coloured cards.

## 3.3 Design principles

1.  Gameplay state must be understandable at a glance.
2.  The human hand is the most important interactive area.
3.  The current top discard and active colour must be obvious.
4.  Opponent card counts must be readable.
5.  The current player must be visually identifiable.
6.  Important effects such as +2, +4, Skip and Skip Everyone must have
    clear feedback.
7.  Do not cover important gameplay information with decorative UI.
8.  Do not expose CPU difficulty during gameplay.
9.  Do not add unnecessary confirmation steps to ordinary card play.
10. Maintain consistent spacing, typography, radii, shadows and
    iconography.
11. Support small and large Android landscape screens without clipping.
12. Avoid overloading the screen with buttons.

------------------------------------------------------------------------

# 4. SCREEN AND NAVIGATION INVENTORY

Implement the complete screen flow. Adapt exact navigation architecture
to the existing project.

Required screens and states:

1.  Welcome screen.
2.  Main menu.
3.  How to Play.
4.  Game Setup.
5.  CPU Setup.
6.  Gameplay table.
7.  Wild colour selection overlay.
8.  +2 challenge decision overlay.
9.  Last Chance Draw follow-up decision.
10. Pause menu.
11. Human-finished spectator choice.
12. Spectator mode.
13. Results screen.
14. Settings.

Use a clear navigation/state architecture. Avoid a large single widget
or deeply nested conditional UI.

## 4.1 Welcome screen

-   Show UNO X identity/logo.
-   Include a prominent PLAY button.
-   Use a restrained entrance animation.
-   Keep the screen simple.
-   PLAY navigates to Main Menu or the agreed setup entry flow.
-   Do not force unnecessary onboarding.

## 4.2 Main menu

Provide clear primary actions:

-   Play.
-   How to Play.
-   Settings.

Use a premium, uncluttered layout. Ensure the main Play action is
visually dominant.

Do not add online, account or shop sections.

## 4.3 How to Play

Create a readable, structured rules guide for the custom UNO X rules.

It must accurately explain:

-   Objective and finishing order.
-   Card matching.
-   Normal draw rules, including the difference between no playable card
    and voluntarily drawing despite a playable card.
-   Ordinary Wild.
-   Wild +4 mandatory draw and skip.
-   Flexible +2 stacking.
-   Last Chance Draw, including PLAY/KEEP if a +2 is drawn.
-   Skip.
-   Reverse and its two-player behaviour.
-   Skip Everyone and its extra turn.
-   UNO declaration and missed-call penalty.
-   Finished players and continuing the game.

Do not simplify the rules in a way that changes their meaning. Use
concise sections, examples and diagrams only when they improve
understanding.

Make the guide scrollable and landscape-friendly. Do not block the user
from starting a game.

## 4.4 Game Setup

Allow the user to choose:

-   Total players: 2, 3 or 4.
-   This means one human plus 1, 2 or 3 CPUs.
-   CPU configuration mode.
-   Any supported first-player option only if the engine and
    specification expose one as finalized.

The first-player selection rule is unresolved unless project
documentation explicitly states it has since been finalized. Do not
invent a user-facing choice or present a provisional default as an
approved rule.

Make player-count selection obvious and easy to change.

## 4.5 CPU Setup

Support all Stage 2 assignment modes:

1.  Manual per-CPU difficulty.
2.  Balanced random assignment.
3.  Custom probability distribution.

Manual mode: - Each CPU independently selects Easy, Medium or Hard.

Balanced random: - Each CPU independently receives approximately equal
probability: - Easy 33.33%. - Medium 33.33%. - Hard 33.34%. - Do not
enforce a group quota. All CPUs may receive the same difficulty.

Custom distribution: - User can configure Easy, Medium and Hard
percentages. - Example: Easy 25%, Medium 15%, Hard 60%. - Display the
total clearly. - Prevent starting with invalid totals. - Explain
validation simply. - Never silently alter the entered distribution.

UI must call the Stage 2 assignment service. Do not implement a second
randomization algorithm in widgets.

Show the selected CPU difficulty in setup before starting. Once gameplay
begins, **difficulty must remain hidden**.

Keep the setup straightforward. Avoid excessive steps or confusing
configuration panels. Use sensible defaults and progressive disclosure
for custom distribution.

## 4.6 Gameplay table

This is the core screen and deserves the most attention.

The gameplay table must present:

-   Human player hand at the bottom.
-   CPU opponent seats around the table.
-   Opponent names/avatars or clean placeholder identities.
-   Opponent remaining card counts.
-   Current active player indicator.
-   Draw pile.
-   Discard pile.
-   Active colour indicator.
-   Current direction indicator where useful.
-   Pending +2 stack amount.
-   Clear indication of forced +4 resolution.
-   Pause control.
-   Optional compact status/turn message.

Use a layout that adapts to two, three and four players.

Do not hard-code seat positions based only on a single screen size.
Create a responsive table layout with safe margins and constraints.

### Opponent layout

-   Two-player game: one CPU opposite the human.
-   Three-player game: two CPUs in balanced positions around the
    upper/side area.
-   Four-player game: three CPUs distributed around top and sides.
-   Keep the centre table area available for draw/discard piles and
    action feedback.
-   Prevent opponent avatars, card counts and hand indicators from
    overlapping.
-   Highlight only the active player strongly; finished players should
    be visually distinguishable.

CPU difficulty must not appear on seats or during gameplay.

### Active player feedback

-   Use a subtle but unmistakable highlight around the current player's
    seat.
-   Update promptly after the engine changes turns.
-   Do not use colour alone; add a border, icon or label where needed.
-   Finished players must not look active.

------------------------------------------------------------------------

# 5. CARD DESIGN AND RENDERING

Create a reusable card component driven by the actual card model.

## 5.1 Card appearance

-   Four clear colours: Red, Green, Blue, Yellow.
-   White border.
-   Rounded card corners.
-   Large central number or action symbol.
-   Small corner identifiers where useful.
-   Distinct Wild and +4 styling.
-   Distinct Skip Everyone styling.
-   Good contrast on the dark table.
-   Avoid text-heavy cards.
-   Keep symbols readable at the smallest supported hand-card size.

Use actual card type/colour data. Do not infer card identity from
display strings.

## 5.2 Card component variants

Support at least:

-   Human hand face-up card.
-   Opponent card back.
-   Draw-pile card back.
-   Discard top card.
-   Previous discard card, partially visible.
-   Small card-count/preview representation if needed.
-   Card in motion during draw/play animations.

Keep visual rendering separate from game model logic.

## 5.3 Human hand layout

The hand is horizontal, with cards slightly overlapping.

Requirements:

-   Cards remain readable and tappable.
-   The hand adapts to different hand sizes.
-   Horizontal scrolling is available when needed.
-   The hand must not overflow the screen.
-   Card hit regions must remain usable despite overlap.
-   Selected card lifts slightly upward.
-   Selection must not make the card dramatically larger.
-   Selected state must be visually obvious.
-   Avoid large scaling that causes neighbouring cards to jump or
    obscure.

### Selection and play gestures

Implement the following exact interaction model:

1.  Tapping an unselected card selects it.
2.  Tapping the already selected card plays it, if the engine confirms
    it is legal.
3.  A horizontal finger swipe across the hand changes the selected card.
4.  Horizontal selection gestures must never accidentally play a card.
5.  An upward swipe on the selected card plays it, if legal.
6.  Tapping a selected/lifted card also plays it.
7.  No separate PLAY button.
8.  A tap on a different card selects that card; it must not play it
    immediately.
9.  Invalid card attempts should provide subtle feedback and must not
    mutate game state.
10. The UI must not allow a second play while an action is processing.

Use a gesture recognizer architecture that distinguishes horizontal hand
scrolling/selection from upward play gestures. Test gesture conflicts on
real or emulated device sizes.

If a gesture is ambiguous, prefer safe selection over accidental play.

## 5.4 Selection feedback

-   Selected card lifts slightly.
-   Use a smooth, short animation.
-   Keep the selected card's size nearly unchanged.
-   Use subtle shadow/depth.
-   Do not add a persistent PLAY button.
-   If the selected card becomes invalid because state changed, update
    selection safely.

------------------------------------------------------------------------

# 6. DRAW PILE AND DISCARD PILE

## 6.1 Draw pile

-   Show a recognizable card back.
-   Clearly distinguish it from discard pile.
-   Make it tappable only when drawing is a legal action for the human.
-   If drawing is not legal, do not make it appear active.
-   Provide restrained tap feedback.
-   Do not let the user draw repeatedly while an action is processing.

## 6.2 Discard pile

Show only:

1.  The current top discard card.
2.  The immediately previous discard card, partly visible underneath.

Previous card: - Slightly rotated. - Partially covered by the top
card. - Subtle depth. - No older discard cards visible.

When a new card is played: - Previous top card moves into the under-card
position. - New card animates to the top. - Old under-card disappears. -
The pile never expands into a large visible stack.

The engine may retain the complete discard history internally for
recycling. UI only renders the top and immediately previous card.

## 6.3 Active colour

Make the active colour obvious even when the top discard is Wild.

Use a compact four-colour indicator or a clear active-colour
ring/marker. Do not rely solely on the colour of the top card.

------------------------------------------------------------------------

# 7. HUMAN INPUT AND GAME ACTION FLOW

All user actions must go through the Stage 1 engine.

Before sending any action:

1.  Read the current immutable game state.
2.  Confirm it is the human player's turn.
3.  Confirm no blocking animation/action transition is in progress.
4.  Obtain or use engine-provided legal actions.
5.  Submit the selected action to the engine.
6.  Process returned events and updated state.
7.  Animate the event sequence.
8.  Re-enable input only when the game flow permits it.

Do not implement rule matching in widgets as a second authority.

UI may show likely playable cards as a convenience only if the engine
provides that information. The engine remains authoritative.

## 7.1 One action at a time

-   Prevent duplicate taps.
-   Prevent multiple simultaneous draw requests.
-   Prevent playing two cards in one turn.
-   Prevent interaction during a pending overlay or forced decision.
-   Handle asynchronous presentation transitions safely.
-   Ensure an animation finishing late cannot apply an old action to a
    newer state.

Use action IDs, state revisions or another robust guard if appropriate.

## 7.2 Human draw interaction

Follow the exact Stage 1 flow:

### Case A: no playable cards

-   Human taps draw pile.
-   Engine draws exactly one card.
-   Animate only that card from draw pile to hand.
-   Flip it to reveal its face.
-   If it is playable, present the option to play only that newly drawn
    card or keep/end turn.
-   If not playable, keep it and end turn.
-   Never allow playing a previously held card after drawing.

### Case B: playable cards exist, human chooses to draw

-   Draw one card.
-   Keep it.
-   End turn immediately.
-   Do not allow any card to be played that turn, including the newly
    drawn card.

Make the UI reflect which case the engine has returned. Do not infer the
case from card colour or local widget state.

## 7.3 Draw animation

-   Animate only the newly drawn card from the draw pile.
-   Flip it to reveal its face.
-   Add it to the hand.
-   Do not animate every existing hand card from scratch.
-   Preserve current hand layout as much as possible.
-   Use a lightweight animation and avoid stutter.

------------------------------------------------------------------------

# 8. WILD COLOUR SELECTION OVERLAY

When the human plays ordinary Wild or +4:

-   Present a clean overlay with four colour choices.
-   Choices: Red, Green, Blue, Yellow.
-   Each option must be large enough to tap in landscape.
-   Use clear colour names or accessible labels.
-   Avoid ambiguous shades.
-   Prevent outside taps from dismissing a mandatory choice.
-   Prevent selecting multiple colours.
-   Submit the selected colour through the engine's legal action API.
-   Close overlay only after the engine accepts or rejects the action.
-   Provide subtle selection feedback.

For +4, make it clear that the next active player must draw four and
skip, according to the rules.

Do not add a challenge or defence button.

------------------------------------------------------------------------

# 9. +2 CHALLENGE AND LAST CHANCE DRAW UI

The +2 stacking system is a signature UNO X feature. It must be clear
and must reflect every Stage 1 engine state.

## 9.1 Pending +2 state

Display:

-   Clear accumulated penalty, e.g. `+6`.
-   A concise instruction that the player is facing a +2 stack.
-   Only actions currently allowed by the engine.

Possible choices:

-   Play a held +2.
-   Accept penalty.
-   Last Chance Draw.

Do not display unavailable actions.

## 9.2 Held +2 selection

If the player has one or more legal +2 cards:

-   Allow selecting a legal +2 from the hand.
-   Any colour +2 may stack on any colour +2.
-   Do not force the player to use it.
-   If they choose to accept or Last Chance Draw, follow the engine's
    supported actions.

## 9.3 Last Chance Draw

The UI must communicate that this is optional and draws exactly one card
before the challenge outcome is decided.

After the draw:

-   Animate only the drawn card.
-   If it is not a +2, the engine resolves the penalty sequence.
-   If it is a +2, show a clear **PLAY** or **KEEP** choice.

### PLAY

-   Play the drawn +2.
-   Add two to the accumulated penalty.
-   Pass the challenge to the next active player.
-   The drawn card must not be accidentally added to the hand if the
    engine represents it as played.

### KEEP

-   Keep the drawn +2 in the hand.
-   Accept the current accumulated penalty.
-   Draw and keep all penalty cards.
-   Skip the turn.

Do not automatically play the drawn +2.

Prevent dismissing or bypassing the decision. Prevent duplicate
submissions.

------------------------------------------------------------------------

# 10. +4 EFFECT FEEDBACK

When a +4 is played:

-   Show a concise visual effect indicating the chosen active colour.
-   Clearly identify the affected next player.
-   Show the +4 penalty.
-   Animate the four-card draw in a controlled way or use a compact
    grouped animation if individual animation is too heavy.
-   Show the skip result.
-   Do not offer a response/stack/challenge option.
-   Keep the flow understandable and not excessively slow.

If the +4 is a final card, the player must receive finishing position
immediately while the effect still resolves through the engine.

------------------------------------------------------------------------

# 11. ACTION CARD FEEDBACK

Provide clear feedback for:

-   Skip.
-   Reverse.
-   Skip Everyone.
-   +2 stack.
-   +4.
-   UNO declaration.
-   Player finishing.

## 11.1 Skip

-   Briefly highlight the skipped player.
-   Show a clear Skip indicator.
-   Advance to the next active player according to engine state.

## 11.2 Reverse

-   Use a subtle direction-change animation or indicator.
-   Do not calculate turn order in UI.
-   Display the new direction only if helpful.
-   With two active players, show the Skip-like result according to
    engine events.

## 11.3 Skip Everyone

-   Visually highlight each affected active opponent one by one.
-   Use a short, controlled sequence.
-   Show the Skip Everyone identity clearly.
-   Then highlight the player receiving the extra turn.
-   The engine remains responsible for who is skipped and the resulting
    turn.

Do not assume a fixed number of active opponents; use the event/state
information.

------------------------------------------------------------------------

# 12. CPU TURN PRESENTATION AND ANIMATION

The Stage 2 CPU service makes the decision. Stage 3 presents it.

Expected sequence:

1.  Engine identifies that a CPU is active.
2.  UI obtains a safe snapshot and requests a CPU decision through the
    Stage 2 API.
3.  UI obtains the suggested thinking metadata.
4.  Presentation layer waits/animates according to the selected timing
    policy.
5.  CPU decision is submitted through the engine.
6.  Engine validates and applies the action.
7.  UI processes resulting events in correct order.
8.  UI updates state and animations.
9.  If another CPU turn follows, repeat safely.
10. Stop when human input, pause, spectator choice or game completion is
    reached.

Important:

-   Do not run CPU decisions inside `build`.
-   Do not run duplicate CPU tasks after widget rebuilds.
-   Use a controller/coordinator or equivalent lifecycle-safe service.
-   Cancel or invalidate pending presentation work if the game is
    paused, restarted, abandoned or disposed.
-   The CPU must not act while the human owns the turn.
-   Never allow two CPU actions to apply concurrently.
-   Engine events, not guessed UI assumptions, determine the visual
    sequence.

## 12.1 Thinking delay

-   Use Stage 2 timing metadata.
-   Forced actions can be quicker than strategic decisions.
-   Do not make Hard always slower.
-   Do not place delay logic inside CPU strategy.
-   Keep timing configurable for future tuning.

## 12.2 Spectator speed scaling

Spectator mode will expose 1×, 2×, 3× and 4× speed.

-   Scale CPU thinking delays and animation durations.
-   Do not change CPU decisions.
-   Do not change game rules.
-   Do not skip engine actions.
-   Do not run multiple turns concurrently.
-   Maintain readable action order at 4× speed.
-   Speed changes should apply safely to subsequent or cancellable
    timing operations.
-   Keep normal gameplay speed independent of spectator setting unless
    the user explicitly chooses otherwise.

------------------------------------------------------------------------

# 13. UNO DECLARATION UX

This rule is intentionally unforgiving.

Human player: - When the human goes from two cards to one, start the
hidden 2--3 second declaration window defined by the
engine/specification. - Do not show a visible countdown. - Do not add a
permanent UNO reminder button. - The player must remember to declare
UNO. - Provide a clear, temporary way to declare UNO, such as tapping a
compact UNO call target or a contextual action that appears only during
the allowed window, provided it does not become a permanent reminder. -
If the human misses the window, the engine applies the +2 penalty. - The
UI must not run its own competing timer or decide whether the
declaration was late.

CPU: - CPU automatically declares UNO through Stage 2/engine
integration. - Do not show CPU difficulty. - A short UNO call
visual/audio cue may be used.

If the human goes directly to zero cards, award finishing position
immediately; do not apply the missed-UNO penalty.

Make the declaration interaction easy to discover during the short
window without adding a persistent reminder. The exact visual affordance
must be documented and tested.

------------------------------------------------------------------------

# 14. FINISHING, SPECTATOR MODE AND RESULTS

## 14.1 Player finishing feedback

When a player empties their hand:

-   Show a clear finishing animation or badge.
-   Record/display their finishing position.
-   Remove them from active rotation according to engine state.
-   Keep their seat visible but visually marked as finished.
-   Do not treat the first finisher as game over.
-   Continue the game for remaining active players.

## 14.2 Human finishes before CPUs

Offer two clear choices:

-   **WATCH**
-   **LEAVE**

WATCH: - Continue the remaining CPU game. - Enter spectator mode. - The
human can no longer play. - Show spectator speed controls.

LEAVE: - Return to Main Menu. - If applicable, show confirmation if
leaving will abandon an active game.

Do not force spectator mode automatically. The human must choose.

## 14.3 Spectator mode

-   Same gameplay table, but human input disabled.
-   CPU turns continue.
-   Add a speed control bar with:
    -   1×
    -   2×
    -   3×
    -   4×
-   Speed bar appears only in spectator mode.
-   Clearly mark the human as finished.
-   Pause/leave controls remain accessible.
-   Do not display CPU difficulty.
-   No additional AI reasoning panel in normal release UI.

## 14.4 Results screen

When all players finish:

-   Show finishing positions in order.
-   Display player names/identities and avatars or initials.
-   Make the winner obvious without making lower placements unreadable.
-   No point scoring.
-   Provide Main Menu.
-   Provide Play Again.

Play Again: - Returns to setup with previous settings preselected. -
Starts a fresh game. - Uses a fresh shuffle. - Re-randomizes CPU
difficulty assignments if random assignment mode is selected. - Does not
resume the previous match. - Do not silently carry over an old game
state.

------------------------------------------------------------------------

# 15. PAUSE MENU AND GAME LIFECYCLE

Add a pause control to gameplay.

Pause menu should include:

-   Resume.
-   Restart Game.
-   Main Menu.

Requirements:

-   Pause stops new human input and prevents new CPU actions.
-   Any pending presentation delay or animation must be paused or safely
    invalidated.
-   Do not allow a CPU action to be applied after the game is paused if
    it has not yet been committed.
-   If an action has already been committed to the engine, complete the
    visual reconciliation safely.
-   Restart requires confirmation.
-   Returning to Main Menu during an active game requires confirmation.
-   Explain that progress may be lost because there is no save/resume
    system.
-   Do not claim game progress is saved.
-   Prevent accidental duplicate restart/navigation events.

The engine's lifecycle and controller must remain consistent after
Resume, Restart and Main Menu.

------------------------------------------------------------------------

# 16. SETTINGS

Implement a practical settings screen with:

-   Music on/off.
-   Sound effects on/off.
-   Vibration on/off.
-   Animation on/off.
-   Animation quality or reduced-motion option, if supported by the
    rendering architecture.
-   Theme selection.

Requirements:

-   Settings persist locally on device.
-   No backend or account is required.
-   Use an appropriate local persistence solution already present, or
    add a small maintained package if necessary.
-   Do not add a large dependency for simple preferences.
-   Defaults should provide a polished experience without excessive
    resource usage.
-   Animation-off/reduced-motion mode must preserve all game information
    and action feedback.
-   SFX and vibration must be optional.
-   Do not play audio until a user gesture/unmuted setting permits it.
-   Respect Android lifecycle and audio interruptions.

Theme: - Keep the primary premium dark table as the default. - If
multiple themes are implemented, ensure card colours remain
distinguishable and contrast remains accessible. - Do not let theme
changes alter card identity or rules.

------------------------------------------------------------------------

# 17. ANIMATION SYSTEM

Animations should make the game feel tactile without slowing play or
consuming excessive resources.

## 17.1 Required animations

Implement restrained, consistent animations for:

-   Welcome screen entrance.
-   Screen transitions.
-   Card selection lift.
-   Card play from human hand to discard pile.
-   CPU card play to discard pile.
-   Draw pile to hand.
-   Drawn card flip/reveal.
-   Discard pile top/under-card transition.
-   Wild colour selection.
-   +2 stack accumulation.
-   +4 penalty.
-   Skip.
-   Reverse.
-   Skip Everyone sequential highlights.
-   UNO call.
-   Player finishing.
-   Results presentation.
-   Pause overlay.

## 17.2 Animation engineering

-   Use Flutter's native animation facilities or a lightweight suitable
    package.
-   Do not add a game engine.
-   Avoid rebuilding the whole screen on every animation frame.
-   Keep animation controllers lifecycle-safe.
-   Dispose controllers correctly.
-   Use stable keys for card identity.
-   Avoid layout jumps during transitions.
-   Avoid excessive simultaneous effects.
-   Make durations consistent and configurable.
-   Respect reduced-motion/animation-off setting.
-   Ensure state remains correct if the app backgrounds during an
    animation.
-   Never let an animation callback apply a game action twice.
-   Use engine events as the source for action animations.

## 17.3 Event sequencing

Build a presentation event queue/coordinator if needed.

-   Process engine events in order.
-   Ensure one visual action sequence does not overlap incorrectly with
    the next.
-   Prevent stale events from a previous game instance from animating in
    a restarted game.
-   Allow cancellation/invalidating on restart or disposal.
-   At high spectator speed, shorten timing but preserve event order.
-   The engine state is authoritative even if an animation is skipped.

------------------------------------------------------------------------

# 18. AUDIO, HAPTICS AND FEEDBACK

If audio is implemented:

-   Use lightweight, legally usable assets or generated simple sound
    effects.
-   Do not use copyrighted commercial game audio.
-   Provide separate music and SFX toggles.
-   Keep volume restrained.
-   Do not make sound essential to understanding the game.

Haptics: - Optional vibration for selected interactions, card play, draw
and important effects. - Respect device capability and user setting. -
Avoid repeated or excessive vibration.

Visual feedback: - Every important action must remain understandable
with audio and haptics disabled.

If polished audio assets are not available, implement the audio service
abstraction and settings integration, document placeholder status, and
do not use random downloaded sounds.

------------------------------------------------------------------------

# 19. RESPONSIVE LANDSCAPE AND ANDROID BEHAVIOUR

The app always opens in landscape.

Requirements:

-   Support landscape-left and landscape-right.
-   Configure orientation through the appropriate Flutter/SystemChrome
    mechanism.
-   Restore or maintain orientation consistently across navigation.
-   Test on small landscape dimensions and larger phones/tablets.
-   Avoid fixed pixel positioning for the entire table.
-   Use constraints, flexible layouts, `LayoutBuilder` or equivalent
    responsive methods.
-   Respect safe areas, system bars and display cutouts.
-   Keep essential gameplay controls away from notches and gesture
    edges.
-   Do not allow portrait rotation during gameplay.
-   Test Android back navigation:
    -   Pause or show a confirmation during active gameplay.
    -   Do not accidentally abandon a match.
    -   Handle overlays without navigating to an invalid route.
-   Handle app background/resume without duplicate CPU turns or lost
    state.
-   Prevent screen layout overflow.

Use a deliberate system UI style that complements the dark table. Avoid
unnecessary immersive-mode complications unless tested.

------------------------------------------------------------------------

# 20. ACCESSIBILITY AND USABILITY

Provide:

-   Readable text sizes in landscape.
-   Adequate touch targets.
-   Clear card symbols, not colour alone.
-   Semantic labels for important buttons and card actions.
-   Accessible names for colour choices.
-   Distinct active/finished player states.
-   Sufficient contrast.
-   Clear error and invalid-action feedback.
-   Reduced-motion option.
-   Audio-independent gameplay feedback.

The game is card-focused, so do not sacrifice card readability to fit
decorative elements.

------------------------------------------------------------------------

# 21. STATE MANAGEMENT AND PRESENTATION ARCHITECTURE

Inspect the existing state-management approach before choosing a new
one.

-   If a suitable approach already exists, continue it.
-   Do not add a state-management package merely for fashion.
-   Keep game state separate from widget-local animation state.
-   Use a controller, notifier, bloc, provider, riverpod or equivalent
    only when it fits the existing project.
-   Keep engine and CPU dependencies behind clear interfaces.
-   Ensure UI can subscribe to immutable game snapshots/events.
-   Do not store a second mutable copy of game rules/state in widgets.
-   Avoid giant `setState` methods that own the whole game.
-   Avoid placing business logic in `build`.
-   Avoid circular dependencies between screens, engine and CPU modules.

Suggested logical separation:

``` text
lib/
├── game_engine/             # Stage 1
├── cpu/                     # Stage 2
├── presentation/
│   ├── app/
│   ├── navigation/
│   ├── screens/
│   ├── widgets/
│   ├── cards/
│   ├── table/
│   ├── overlays/
│   ├── animations/
│   ├── controllers/
│   ├── theme/
│   └── settings/
└── ...
```

Adapt to the real workspace. Do not duplicate existing modules.

------------------------------------------------------------------------

# 22. ERROR HANDLING AND EDGE CASES

Handle these without crashing:

-   Human taps a card after turn changes.
-   Human taps draw pile while a draw is already processing.
-   Human taps multiple cards rapidly.
-   CPU decision completes after pause.
-   CPU decision completes after restart.
-   Screen disposed while animation is running.
-   Wild overlay receives repeated taps.
-   +2 overlay receives repeated actions.
-   Last Chance Draw resolves while app backgrounds.
-   A player finishes during a multi-event sequence.
-   The game reaches terminal state during an animation.
-   Draw pile recycling occurs.
-   A penalty exceeds available draw/recyclable cards according to the
    engine's unresolved handling.
-   Device rotates between landscape-left and landscape-right.
-   App is backgrounded and resumed.
-   Settings change while gameplay is active.
-   Sound or vibration is unavailable.

Do not invent game-rule outcomes for unresolved cases. Render the
engine's actual state and show a safe error/recovery presentation if
needed.

------------------------------------------------------------------------

# 23. TESTING REQUIREMENTS

Do not stop when the app merely builds. Test the presentation and
integration.

## 23.1 Widget tests

Test:

-   Welcome screen and Play navigation.
-   Main menu navigation.
-   How to Play content presence.
-   Player-count selection.
-   Manual CPU difficulty selection.
-   Balanced random mode selection.
-   Custom probability input and validation.
-   Gameplay layout for 2, 3 and 4 players.
-   Active player indication.
-   Finished player indication.
-   Human hand rendering.
-   Selected card lift state.
-   Tap first selects, second tap plays.
-   Horizontal swipe changes selection without playing.
-   Upward swipe on selected card plays.
-   No separate PLAY button.
-   Draw pile enabled/disabled based on engine legal actions.
-   Wild colour overlay.
-   +2 response options.
-   Last Chance Draw PLAY/KEEP.
-   Pause/resume/restart confirmation.
-   WATCH/LEAVE choice.
-   Spectator speed controls only in spectator mode.
-   Results ordering and actions.
-   Settings toggles and persistence.

## 23.2 Integration tests

Test:

-   Human plays a legal card and engine state updates.
-   Illegal action is rejected safely.
-   Human draws when no playable card.
-   Newly drawn playable card can be played or kept according to engine.
-   Voluntary draw ends turn and cannot be followed by play.
-   Wild colour selection updates active colour.
-   +4 automatically resolves draw and skip.
-   +2 stack and Last Chance Draw flow.
-   Skip/Reverse/Skip Everyone presentation follows engine events.
-   CPU turns are requested once and applied once.
-   CPU difficulty stays hidden.
-   CPU UNO call appears at one card.
-   Human UNO declaration and missed-window penalty follow engine.
-   Player finishing does not end match prematurely.
-   WATCH continues CPUs.
-   LEAVE returns safely.
-   Play Again creates a fresh game and fresh random assignment.
-   Pause prevents new CPU actions.
-   Restart invalidates stale events.
-   Spectator speed changes timing only.

## 23.3 Golden/manual test scenarios

Create documented manual scenarios or deterministic fixtures for:

1.  Two-player game.
2.  Three-player game.
3.  Four-player game.
4.  Human ordinary Wild.
5.  Human +4.
6.  Human +2 stack.
7.  Last Chance Draw produces non-+2.
8.  Last Chance Draw produces +2 and user chooses PLAY.
9.  Last Chance Draw produces +2 and user chooses KEEP.
10. Skip Everyone with multiple CPUs.
11. Reverse with two active players.
12. Human reaches one card and declares UNO.
13. Human misses UNO declaration.
14. Human finishes before CPUs and watches.
15. Human finishes before CPUs and leaves.
16. All players finish and results display.
17. Pause during CPU thinking.
18. Restart during an animation.
19. App background/resume during CPU action.
20. Animation-off/reduced-motion mode.

## 23.4 Performance checks

-   Check for dropped frames during card play/draw.
-   Avoid rebuilding the full hand unnecessarily.
-   Avoid unbounded animation/event queues.
-   Ensure large hands remain usable.
-   Verify memory is stable across repeated games.
-   Ensure app remains responsive during CPU-vs-CPU spectator play.
-   Do not claim a frame rate unless measured.

Run Flutter analyzer and all unit/widget/integration tests that are
practical in the environment. Record any device-only tests that remain
manual.

------------------------------------------------------------------------

# 24. IMPLEMENTATION ORDER

Work in this order.

### Step 1 --- Audit

-   Inspect Stage 1 and Stage 2.
-   Run baseline tests/analyzer.
-   Confirm APIs and event models.
-   Record gaps.

### Step 2 --- UX and component design

-   Finalize screen flow.
-   Define layout breakpoints/constraints.
-   Define design tokens.
-   Define reusable card, player-seat and overlay components.
-   Update `UI_UX_SPECIFICATION.md`.

### Step 3 --- App shell and navigation

-   Orientation.
-   Theme.
-   Main navigation.
-   Welcome.
-   Main menu.
-   How to Play.
-   Settings shell.

### Step 4 --- Game setup

-   Player count.
-   CPU assignment mode.
-   Per-CPU manual difficulty.
-   Balanced random.
-   Custom distribution validation.
-   Start game through real engine setup.

### Step 5 --- Gameplay table

-   Responsive seat layout.
-   Human hand.
-   Card component.
-   Draw pile.
-   Discard pile.
-   Active colour and direction.
-   Turn and player state.

### Step 6 --- Human interactions

-   Tap selection.
-   Tap selected to play.
-   Horizontal swipe selection.
-   Upward swipe play.
-   Draw interactions.
-   Legal-action feedback.
-   Input lock/duplicate protection.

### Step 7 --- Special overlays

-   Wild colour.
-   +2 challenge.
-   Last Chance Draw PLAY/KEEP.
-   Pause.
-   UNO declaration affordance.
-   WATCH/LEAVE.

### Step 8 --- CPU integration

-   CPU turn coordinator.
-   Stage 2 decision service.
-   Thinking delays.
-   CPU action application.
-   Multi-step decisions.
-   Pause/restart cancellation.

### Step 9 --- Animation and feedback

-   Card play.
-   Draw/reveal.
-   Discard pile transition.
-   Action effects.
-   Finishing.
-   Results.
-   Spectator speed scaling.
-   Audio/haptics if supported.

### Step 10 --- Results and lifecycle

-   Spectator mode.
-   Results.
-   Play Again.
-   Restart.
-   Main Menu confirmation.
-   App background/resume.

### Step 11 --- Verification and polish

-   Widget tests.
-   Integration tests.
-   Manual scenarios.
-   Responsive checks.
-   Performance checks.
-   Analyzer.
-   Regression suite.

### Step 12 --- Documentation and handoff

-   Update all docs.
-   Create Stage 3 report.
-   Record remaining issues.
-   Prepare Stage 4 instructions.

Do not build all screens as static mockups and claim the game is
complete. All primary flows must be connected to the real engine and CPU
system.

------------------------------------------------------------------------

# 24. PHYSICAL ANDROID PHONE DEVELOPMENT & UI VERIFICATION (MANDATORY)

The developer's available Android test environment is a **real Android
phone connected to a Windows laptop through a USB cable**. The developer
does not have an Android emulator and explicitly does not want one
installed or used.

**Use the connected physical Android phone as the only Android runtime
target for manual app testing. Do not install, download, configure,
launch or require Android Studio Emulator, an AVD, Genymotion or any
other emulator.** Do not make emulator availability a prerequisite.

## 24.1 Detect and prepare the physical phone

Use the existing Android SDK/ADB and Flutter installation. Do not assume
the device is connected or authorized. In the Windows PowerShell terminal:

```powershell
adb devices
flutter devices
flutter doctor -v
```

### Device Connection Checkpoint — Wait and Resume

The developer may start this stage without the phone connected.

- Continue all implementation and automated testing that does not require a physical phone.
- When physical-device testing is needed, check `adb devices` and `flutter devices`.
- If no authorized physical phone is detected, pause only the device-dependent tasks and ask the developer to connect the phone using USB, enable USB debugging and authorize the laptop.
- Wait for the developer's response. Do not repeatedly poll or wait indefinitely.
- After the developer confirms connection, run the detection commands again.
- If the phone is detected and authorized, resume the pending physical-device testing from where it stopped.
- Do not repeat completed implementation or tests unnecessarily.
- If the phone remains unavailable, record physical-device testing as pending.
- Never install or use an emulator as a fallback.

If the phone is not listed, report the actual issue and provide only the
necessary checks: USB cable/data connection, Android Developer Options,
USB debugging, the phone's RSA authorization prompt, and Windows USB/ADB
driver status where relevant. Do not silently switch to an emulator.

Identify and record the actual device ID, phone model and Android version
using available ADB commands. Use the detected device ID explicitly.

## 24.2 Run the app on the phone

Run the Flutter application on the connected physical phone, for example:

```powershell
flutter run -d <physical-device-id>
```

Use the actual detected device ID; do not copy the placeholder literally.
Use ADB for installation, launching, screenshots and logs when useful.
If `scrcpy` is already available, it may be used for screen mirroring
and visual inspection. Do not make scrcpy mandatory and do not install
an emulator as a substitute.

## 24.3 Required hands-on phone checks

Manually verify the running application on the physical phone:

- First launch, welcome screen and main-menu navigation.
- How to Play, game setup, CPU setup and settings.
- Gameplay layout and readability in landscape.
- Landscape-left and landscape-right, including rotation behaviour.
- Human hand layout, card selection, tap-to-play, horizontal swipe and
  upward swipe on the selected card.
- Draw pile, discard pile and draw-card animation.
- Wild colour selection, +2 stack and Last Chance Draw interactions.
- +4, Skip, Reverse and Skip Everyone feedback.
- CPU turn transitions and thinking delays.
- UNO call window, pause/resume, restart and exit confirmation.
- WATCH/LEAVE, spectator speed and results.
- Settings persistence, app background/foreground and relaunch.
- Screen cutouts/safe areas, system bars, touch accuracy and visual
  overflow on the actual display.

Test the actual app, not only screenshots or widget tests. Capture useful
phone screenshots and ADB logs for defects where possible.

## 24.4 Stage 3 evidence and honest reporting

Record in `docs/phase_reports/STAGE_03_REPORT.md`:

- Physical phone model and Android version.
- Device ID only if useful; do not expose unrelated personal device data.
- Flutter/ADB detection result.
- Exact run/build command used.
- Screens and interactions manually tested.
- Passed, failed, blocked and not-tested cases.
- Defects and evidence/log locations.

Automated tests and physical-device tests must be reported separately.
Never claim a feature was verified on the phone unless it was actually
run and observed there. If the phone is unavailable, report physical
device testing as blocked/pending; do not use an emulator instead.

------------------------------------------------------------------------

# 25. STAGE 3 ACCEPTANCE CRITERIA

Stage 3 is complete only when the following are verified.

## Application and navigation

-   [ ] Welcome screen.
-   [ ] Main menu.
-   [ ] How to Play.
-   [ ] Game Setup.
-   [ ] CPU Setup.
-   [ ] Settings.
-   [ ] Navigation is stable and does not create duplicate game
    sessions.

## Game setup

-   [ ] 2, 3 and 4 total players supported.
-   [ ] Manual per-CPU difficulty.
-   [ ] Balanced random assignment.
-   [ ] Custom probability distribution and validation.
-   [ ] Previous settings preselected on Play Again.
-   [ ] Fresh game and fresh random assignment when appropriate.
-   [ ] No unresolved first-player rule is presented as finalized.

## Gameplay table

-   [ ] Responsive seats for 2--4 players.
-   [ ] Human hand at bottom.
-   [ ] Opponent card counts visible.
-   [ ] Active player clear.
-   [ ] Finished players distinguishable.
-   [ ] Draw pile and discard pile correct.
-   [ ] Only top and previous discard visible.
-   [ ] Active colour clear.
-   [ ] Pending penalty state clear.
-   [ ] CPU difficulty hidden.

## Human card interaction

-   [ ] Horizontal overlapping hand.
-   [ ] Tap first selects.
-   [ ] Tap selected plays.
-   [ ] Horizontal swipe changes selection only.
-   [ ] Upward swipe on selected card plays.
-   [ ] No separate PLAY button.
-   [ ] Invalid actions safely rejected.
-   [ ] Duplicate actions prevented.

## Rules and special interactions

-   [ ] Normal draw cases correctly represented.
-   [ ] Wild colour overlay.
-   [ ] +4 mandatory draw/skip feedback.
-   [ ] +2 stack choices.
-   [ ] Last Chance Draw.
-   [ ] Drawn +2 PLAY/KEEP.
-   [ ] Skip.
-   [ ] Reverse.
-   [ ] Skip Everyone sequential highlighting.
-   [ ] UNO declaration follows engine timer.
-   [ ] Finishing and continued play.
-   [ ] Empty draw pile recycling represented safely.

## CPU and spectator

-   [ ] CPU turns run through Stage 2.
-   [ ] No duplicate CPU actions.
-   [ ] Thinking delays are presentation-controlled.
-   [ ] Pause safely blocks new actions.
-   [ ] Human finishing offers WATCH/LEAVE.
-   [ ] Spectator speed 1×/2×/3×/4× appears only in spectator mode.
-   [ ] Speed changes timing only.

## Lifecycle and quality

-   [ ] Pause/resume/restart.
-   [ ] Exit confirmation.
-   [ ] Results screen.
-   [ ] Play Again fresh game.
-   [ ] Landscape-left/right.
-   [ ] No critical overflow on supported screen sizes.
-   [ ] Settings persist locally.
-   [ ] Reduced-motion/animation-off works.
-   [ ] Audio/haptics are optional.
-   [ ] Widget/integration tests cover key flows.
-   [ ] Stage 1 and Stage 2 regression tests pass.
-   [ ] Analyzer has no new unexplained errors.
-   [ ] Stage 3 report and project status are updated.

If any criterion is incomplete, mark it incomplete and document the
blocker. Do not falsely claim completion.

------------------------------------------------------------------------

# 26. STAGE 4 HANDOFF REQUIREMENTS

Stage 4 will focus on integration hardening, full QA, edge cases,
performance, accessibility, device testing and final polish.

At the end of Stage 3, provide:

-   Exact app entry point and navigation architecture.
-   Exact game screen/controller entry points.
-   Exact engine adapter API used by presentation.
-   Exact CPU integration API used by presentation.
-   Event-to-animation mapping.
-   How pause/restart invalidates pending work.
-   How settings are persisted.
-   How landscape orientation is configured.
-   List of widget and integration tests.
-   Known visual defects.
-   Known lifecycle or concurrency risks.
-   Device-only tests still required.
-   Ordered Stage 4 tasks.

Create `docs/phase_reports/STAGE_03_REPORT.md` and update
`docs/PROJECT_STATUS.md`.

------------------------------------------------------------------------

# 27. FINAL INSTRUCTIONS

-   Work inside the existing UNO X workspace.
-   Inspect actual Stage 1 and Stage 2 implementation first.
-   Preserve the game engine and CPU AI as separate authorities.
-   Do not duplicate game rules in Flutter widgets.
-   Do not invent unresolved rules.
-   Do not expose CPU difficulty during gameplay.
-   Do not add online services, accounts or backend.
-   Do not add UNO Flip mode.
-   Do not add a separate PLAY button.
-   Preserve the exact human card interaction model.
-   Keep the game landscape-first and support both landscape directions.
-   Keep animations lightweight, ordered and lifecycle-safe.
-   Test actual interactions and game flows, not just static layouts.
-   Run tests and analyzer.
-   Update persistent documentation for a new Antigravity conversation.
-   Report honestly what is implemented and what remains incomplete.

**The objective is to deliver a fully playable, visually polished UNO X
experience---not merely attractive screens. Every screen, gesture,
overlay, CPU turn, animation and result must be connected to the actual
Stage 1 engine and Stage 2 AI, with the game rules remaining correct
even if animations are disabled, interrupted or skipped.**

# PROMPT END

------------------------------------------------------------------------

# Stage 3 user verification checklist

Before proceeding to Stage 4, verify:

-   [ ] App opens in landscape and supports both landscape directions.
-   [ ] Main menu, setup, How to Play and settings work.
-   [ ] Game setup supports 2--4 total players.
-   [ ] CPU difficulty setup supports manual, balanced random and custom
    probability.
-   [ ] Gameplay table adapts to 2, 3 and 4 players.
-   [ ] Card hand selection and play gestures match the specified
    interaction.
-   [ ] No separate PLAY button exists.
-   [ ] Draw and discard piles behave as specified.
-   [ ] Wild and +2 overlays cover every required branch.
-   [ ] CPU turns are driven by Stage 2 and occur only once.
-   [ ] CPU difficulty remains hidden during gameplay.
-   [ ] UNO declaration is handled by the engine.
-   [ ] WATCH/LEAVE and spectator speed work.
-   [ ] Pause, resume, restart and exit confirmation work.
-   [ ] Results and Play Again work.
-   [ ] Settings persist and reduced motion is respected.
-   [ ] Tests, analyzer and Stage 3 report are complete.

# Important unresolved decisions

Do not silently settle rules still marked unresolved in
`docs/GAME_RULES.md`. In particular:

1.  First-player selection remains unresolved unless the user has
    explicitly finalized it.
2.  Behaviour when a penalty exceeds all available draw and recyclable
    cards remains unresolved.
3.  Any additional unresolved Stage 1 or Stage 2 decisions remain
    unresolved.

The UI must present only options supported by the actual game
specification and engine.
