# UNO X --- STAGE 1 MASTER PROMPT

## Foundation, Domain Architecture & Complete Game Engine

**Prompt type:** Standalone implementation specification for Google
Antigravity\
**Project:** UNO X\
**Stage:** 1 of 5\
**Platform:** Android (Flutter)\
**Language:** Dart\
**Gameplay:** Offline, one human player versus 1--3 CPU opponents\
**Orientation:** Landscape left and landscape right\
**Primary deliverable:** A complete, independently testable game engine
with a stable integration API for later stages.

------------------------------------------------------------------------

# Instructions for using this prompt

1.  Open the existing UNO X project workspace in Google Antigravity.
2.  Start a new conversation if desired.
3.  Copy the complete section between **PROMPT START** and **PROMPT
    END** into Antigravity.
4.  Allow Antigravity to inspect, implement, test and document Stage 1.
5.  Do not start Stage 2 until Stage 1 acceptance criteria are
    satisfied.
6.  Keep using the same workspace folder for all five stages. Later
    stages will recover project context from persistent documentation,
    not from this conversation.

This prompt is intentionally self-contained. Antigravity must not
require access to previous chat messages to understand the product or
implement Stage 1.

------------------------------------------------------------------------

# PROMPT START

# UNO X --- STAGE 1

# FOUNDATION, DOMAIN ARCHITECTURE & COMPLETE GAME ENGINE

You are acting as a **senior Flutter/Dart software architect, card-game
engine engineer, domain-model designer and automated test engineer**.

Your assignment is to implement **Stage 1 of UNO X**, a custom offline
Android card game. This stage establishes the project's technical
foundation and implements the complete game engine for all finalized
rules.

This is a real software project. Do not create a superficial prototype,
mock game, static screen collection or fake implementation. The game
engine must be correct, modular, deterministic when testing, and ready
for later integration with CPU intelligence and Flutter UI.

The five development stages may be performed in separate Antigravity
conversations. Therefore, persistent workspace documentation and an
explicit handoff are mandatory.

------------------------------------------------------------------------

# 1. WORKSPACE DISCOVERY --- DO THIS FIRST

Before creating, deleting, moving or editing files:

1.  Inspect the entire current workspace.
2.  Identify the actual root of the UNO X project.
3.  Check whether a Flutter project already exists.
4.  Inspect `pubspec.yaml`, `lib/`, `test/`, `android/`, assets,
    configuration and existing documentation.
5.  Search for user-provided UNO X rule documents, card reference images
    and other project material.
6.  Read relevant documents fully. Do not infer unseen contents from
    filenames.
7.  Record the installed Flutter and Dart versions and available Android
    tooling.
8.  Identify existing code that can be reused safely.
9.  Do not overwrite or delete useful files merely to impose a new
    folder structure.
10. If the workspace is empty, initialize the Flutter project **in the
    current workspace**, not inside an unnecessary second nested
    directory.

If the project already contains code, assess its state before deciding
whether to extend, repair or refactor it. Prefer incremental, safe
changes.

## 1.1 Persistent project documentation

Create or update these files in the same workspace:

``` text
docs/
├── UNO_X_MASTER_SPECIFICATION.md
├── GAME_RULES.md
├── UI_UX_SPECIFICATION.md
├── TECHNICAL_ARCHITECTURE.md
├── DEVELOPMENT_ROADMAP.md
├── PROJECT_STATUS.md
└── phase_reports/
    └── STAGE_01_REPORT.md
```

If folders do not exist, create them.

These documents are the permanent source of truth for future Antigravity
conversations.

### `UNO_X_MASTER_SPECIFICATION.md`

Describe the product, platform, scope, offline requirement, game modes,
design direction and five-stage development plan.

### `GAME_RULES.md`

Record all finalized game rules from this prompt accurately. Preserve
terminology and examples. Put unresolved decisions in a clearly marked
section. Do not silently decide them.

### `UI_UX_SPECIFICATION.md`

Record the agreed UI/UX requirements for future stages, even though the
full UI is not implemented in Stage 1.

### `TECHNICAL_ARCHITECTURE.md`

Document the architecture actually implemented, dependencies, module
responsibilities, state model, engine APIs, event contracts and test
approach.

### `DEVELOPMENT_ROADMAP.md`

Record the five stages: 1. Foundation, domain architecture and complete
game engine. 2. CPU intelligence and strategic AI. 3. Complete UI/UX,
gameplay table and animations. 4. Integration, testing, quality
assurance and polish. 5. Final Android release and APK.

### `PROJECT_STATUS.md`

This is the most important continuity file. It must always record: -
Project root. - Current stage and status. - Flutter/Dart versions. -
Implemented features. - Architecture and important file paths. -
Dependencies and versions. - Commands actually run. - Actual
test/analyzer results. - Known bugs and limitations. - Unresolved user
decisions. - Exact next tasks. - Instructions for a new Antigravity
conversation to continue Stage 2.

### `STAGE_01_REPORT.md`

Create a detailed Stage 1 completion report with implementation, test
evidence, file map and Stage 2 handoff.

Do not write documentation that claims features exist before they are
implemented and verified.

------------------------------------------------------------------------

# 2. PRODUCT DEFINITION AND SCOPE

## 2.1 Product identity

-   **Product name:** UNO X
-   **Platform:** Android
-   **Framework:** Flutter
-   **Programming language:** Dart
-   **Connectivity:** Fully offline
-   **Players:** 2--4 total
-   **Initial game configuration:** One human player and one to three
    CPU opponents
-   **Game style:** Custom UNO-inspired card game
-   **Orientation:** Landscape left and landscape right
-   **Initial release:** Single-device human-versus-CPU gameplay
-   **Backend:** None required
-   **Online multiplayer:** Not in this release
-   **Two-sided UNO Flip-style mechanic:** Not in this release; it was
    an idea for a possible future version only.

There is no account system, server, online service or internet
dependency for core gameplay.

## 2.2 Visual direction to preserve for later stages

The agreed visual style is **Hybrid**: - Familiar classic UNO-inspired
card identity. - Modern premium app interface. - Dark premium table. -
Four vibrant card colours. - 2D rendering with subtle 2.5D depth,
layering, shadows, highlights and restrained glow. - Smooth card
movement and satisfying animations. - No Unity, Unreal Engine or heavy
3D runtime.

Stage 1 should not implement the full visual interface. It must
establish the domain and engine foundation needed by later UI work.

## 2.3 Scope discipline

Implement only the Stage 1 scope: - Flutter project foundation. - Domain
models. - Exact deck. - Complete finalized game rules. - Turn and
penalty state machine. - Finishing/ranking and continuation. - Domain
events. - Public engine interfaces. - Unit and simulation tests. -
Persistent documentation.

Do not implement the full CPU strategy, final UI, animations, audio,
app-store packaging or release signing in this stage. Those belong to
later stages.

A small command-line/test harness is acceptable if it helps validate the
engine, but do not create fake gameplay UI.

------------------------------------------------------------------------

# 3. TECHNICAL ARCHITECTURE REQUIREMENTS

## 3.1 Core architecture principle

**The game engine must be independent of Flutter UI.**

The domain/game-engine layer must not import: - `package:flutter/...` -
Widget classes. - Animation controllers. - Build contexts. - UI
overlays. - Audio or presentation services.

The engine must be testable using Dart unit tests without rendering
Flutter widgets.

The UI in Stage 3 will submit player actions to the engine and display
the engine's state/events. The UI must not implement its own copy of the
game rules.

## 3.2 Recommended technology

Use: - Flutter and Dart already installed in the environment. - Dart
language features compatible with the installed SDK. - Flutter Test /
Dart Test infrastructure available through the Flutter project. -
Riverpod may be used in later presentation/state layers, but do not add
it to the pure game engine without a real need. - Dependency injection
for random generation and other external behaviours.

Do not add packages simply because they are popular. Check
compatibility, maintenance status, project requirements and whether the
package is actually needed in Stage 1.

## 3.3 Randomness abstraction

Randomness is required for: - Shuffling the deck. - Any random setup
policy chosen for development. - Later CPU difficulty assignment.

Create an injectable random source or equivalent abstraction.

Requirements: - Normal gameplay must use a genuinely randomized
source. - Tests must be able to inject a deterministic seeded source. -
A test seed must reproduce the same shuffle/selection sequence. - Do not
use global randomness directly throughout domain logic. - Keep random
generation isolated and documented.

Do not hard-code a seed for normal gameplay.

## 3.4 State-transition discipline

Use explicit typed actions and validated transitions.

Avoid: - Unstructured string commands for important actions. - Widgets
directly mutating game state. - Hidden mutations spread across unrelated
classes. - Multiple competing sources of truth. - State changes that
cannot be reproduced in tests.

Prefer: - Immutable state snapshots or controlled state updates. -
Explicit action/command types. - Explicit legal-action queries. -
Centralized state transitions. - Structured domain events. - Clear
pending-decision states.

Choose a design appropriate to the existing project; do not
over-engineer with unnecessary layers.

------------------------------------------------------------------------

# 4. DOMAIN MODEL --- DESIGN BEFORE IMPLEMENTING RULES

Create clear domain models for at least the following concepts. Names
may be improved if the meaning remains explicit and documented.

## 4.1 Card colour

Four coloured suits: - Red - Green - Blue - Yellow

Wild cards have no printed colour. The active colour selected after a
Wild is a separate game-state property.

## 4.2 Card type

Represent the distinct types: - Number - Skip - Reverse - Draw Two
(+2) - Wild - Wild Draw Four (+4) - Skip Everyone

Do not merge Skip, Reverse and Skip Everyone into one generic action
type. Their semantics differ.

A number card must carry its numeric value from 0 through 9.

## 4.3 Card instance

Every physical card in the deck must have a unique instance identifier.

Two cards may have identical colour and type but must still be
distinguishable as separate physical instances.

A card model should represent: - Unique ID. - Card type. - Optional
printed colour. - Optional number value.

Validate invalid combinations, such as a number card without a number or
a colourless ordinary action card where the deck specification requires
a colour.

## 4.4 Player

Represent: - Stable player ID. - Display name. - Player kind: human or
CPU. - Hand of card instances. - Active/finished status. - Finishing
position, when finished. - UNO declaration state where needed.

Do not store CPU difficulty as public gameplay information. Stage 2 will
own difficulty assignment and keep it hidden from the human-facing game
state.

## 4.5 Game configuration

Represent: - Total player count (2--4). - One human player. - One to
three CPU players. - Player IDs/names as needed. - Random source or
injected dependencies separately from serializable configuration.

Do not implement CPU strategy in this stage.

## 4.6 Game state

The state must represent all information necessary to continue a game
correctly: - Players and their hands. - Draw pile. - Discard pile. -
Active colour. - Current rotation direction. - Current player
identity/index. - Current turn phase. - Pending +2 challenge and
accumulated penalty. - Pending +4 effect/resolution. - Pending Wild
colour choice, if the engine models it as a decision phase. - Normal
draw decision state, including whether the player may play only the
newly drawn card. - UNO declaration window/status. - Finished players
and finishing order. - Game completion status. - Spectator
eligibility/transition information if needed by the application layer.

Do not let finished players remain eligible for active turns.

## 4.7 Pending decision types

Represent player decisions explicitly. Examples: - Choose Wild colour. -
Choose normal-draw outcome (play newly drawn card or keep/end turn). -
Resolve +2 challenge. - Resolve last-chance drawn +2 (PLAY or KEEP). -
Declare UNO during the valid window.

Do not encode a pending decision merely as a loosely formatted string.

------------------------------------------------------------------------

# 5. EXACT DECK COMPOSITION --- 116 CARDS

The deck contains exactly **116 physical card instances**.

## 5.1 Number cards --- 76

For each of Red, Green, Blue and Yellow: - One 0. - Two 1s. - Two 2s. -
Two 3s. - Two 4s. - Two 5s. - Two 6s. - Two 7s. - Two 8s. - Two 9s.

This is 19 number cards per colour and 76 total.

## 5.2 Coloured action cards --- 24

For each of the four colours: - Two Skip. - Two Reverse. - Two Draw Two
(+2).

That is six action cards per colour and 24 total.

## 5.3 Wild cards --- 8

-   Four ordinary Wild cards.
-   Four Wild Draw Four (+4) cards.

Ordinary Wild and Wild +4 are separate types. The ordinary all-colour
visual is not a +4.

## 5.4 Custom Skip Everyone --- 8

-   Two Red Skip Everyone.
-   Two Green Skip Everyone.
-   Two Blue Skip Everyone.
-   Two Yellow Skip Everyone.

Its symbol must be distinct in later UI design from normal Skip and
Reverse.

## 5.5 Deck validation

The deck builder must produce: - Exactly 116 cards. - Exactly 27
coloured cards per colour. - Exactly 8 colourless Wild cards (4 Wild + 4
Wild +4). - Correct quantity of every card type. - Unique instance
IDs. - No invalid colour/type/value combinations.

Add a dedicated deck-composition test suite. Do not rely only on a
total-count assertion.

------------------------------------------------------------------------

# 6. INITIAL GAME SETUP

When a new game starts:

1.  Validate that there are 2--4 total players.
2.  Ensure exactly one human player and one to three CPUs.
3.  Build a fresh 116-card deck.
4.  Shuffle using the injected random source.
5.  Deal exactly seven cards to each player.
6.  Reveal opening cards from the draw pile until a coloured card is
    found.
7.  If the revealed card is a colourless Wild or Wild +4, put it on the
    discard pile without activating any effect and reveal another card.
8.  The first coloured card becomes the opening discard and establishes
    the active colour.
9.  If that opening coloured card is Skip, Reverse, +2 or Skip Everyone,
    do not activate its action. Only its colour establishes the starting
    colour.
10. Initialize turn order and game state.

## 6.1 First-player selection --- unresolved

The user has not finalized how the first player is selected.

Do not silently establish a permanent rule. Isolate first-player
selection behind a policy/interface so it can be changed without
rewriting the engine.

For development/testing, choose a clearly documented provisional default
that is easy to replace. Clearly label it provisional in `GAME_RULES.md`
and `PROJECT_STATUS.md`.

Do not claim the user approved that default.

------------------------------------------------------------------------

# 7. AUTHORITATIVE GAME RULES

These are the rules to implement. Preserve their exact meaning.

## 7.1 Normal card matching

A card is playable if it matches: - The active colour, OR - The number
or action type/symbol of the top discard card.

Examples: - Red 5 → Green 5: valid. - Red 5 → Red 8: valid. - Red Skip →
Green Skip: valid. - Blue Reverse → Yellow Reverse: valid.

Wild may be played regardless of colour.

Special exception: any colour +2 may stack on any colour +2.

The engine must expose a reliable legal-play query. It must validate
every submitted play even if a caller incorrectly believes a card is
playable.

## 7.2 One card per turn

A player may play at most one card in a single turn.

An action may grant the same player another turn. That is a separate new
turn. It does not permit a second card in the original turn.

Track turn boundaries explicitly enough to prevent accidental multi-card
plays.

## 7.3 Normal draw --- two distinct cases

### Case A: player has no playable card

1.  Draw exactly one card.
2.  If the newly drawn card is playable, the player may immediately play
    **only that newly drawn card**, or keep it and end the turn.
3.  If it is not playable, keep it and end the turn.
4.  The player cannot draw and then play a different card that was
    already in their hand.

### Case B: player has at least one playable card but chooses to draw

1.  Draw exactly one card.
2.  Keep it.
3.  End the turn immediately.
4.  The player cannot play any card during that turn, including the
    newly drawn card.

Normal drawing rules never override a pending +2 or +4 challenge.

The engine must remember the identity of the newly drawn card in Case A
so the player cannot substitute a previously held card.

## 7.4 Ordinary Wild

-   Playable regardless of active colour.
-   Player chooses Red, Green, Blue or Yellow.
-   Chosen colour becomes active.
-   No penalty.
-   No skipped player.
-   Next player may play another Wild if available; otherwise normal
    matching/drawing rules apply.

The engine must not advance past the colour-selection decision before
the colour is chosen.

## 7.5 Wild Draw Four (+4)

1.  Player plays +4.
2.  Player chooses the active colour.
3.  The next active player automatically draws exactly four cards.
4.  That affected player's turn is skipped.
5.  The following active player continues.

Strict rules: - No +4 stacking. - No +2 stacking on +4. - No
challenge. - No defence. - No escape. - Even if the affected player
holds a matching card, Wild, +2 or +4, they must draw four and skip.

If the player empties their hand by playing the final +4: - Award their
finishing position immediately. - Still apply the +4 effect to the next
active player. - Continue with the next eligible active player after the
penalty/skip resolution.

Represent the pending +4 effect clearly so a player finishing does not
accidentally cancel the penalty.

## 7.6 Flexible +2 stacking

Any colour +2 may stack on any colour +2.

Every played +2 adds two to the accumulated penalty.

When a player faces a +2 challenge, there are three options.

### Option A --- PLAY +2 already in hand

-   The player may play any +2 already in their hand, regardless of
    colour.
-   Add two to the accumulated penalty.
-   Pass the challenge to the next active player.
-   Do not draw the accumulated penalty yet.

### Option B --- ACCEPT PENALTY

-   Draw all accumulated penalty cards.
-   Keep them in hand.
-   Skip the player's turn.
-   Continue to the next active player.

### Option C --- LAST CHANCE DRAW

-   This is optional.
-   The player may draw exactly one card even if they already have a +2
    in hand.
-   If the drawn card is not +2:
    -   Keep the drawn card.
    -   Draw and keep the entire accumulated penalty.
    -   Skip the turn.
-   If the drawn card is +2:
    -   Offer a choice between PLAY and KEEP.
    -   PLAY: play the newly drawn +2, add two to the accumulated
        penalty and pass the challenge.
    -   KEEP: keep the drawn +2, accept/draw the accumulated penalty and
        skip the turn.

The player must be able to choose PLAY or KEEP after drawing a +2. Do
not automatically force the play.

### Finishing during a +2 stack

A player may play their final card as a +2 during a stack: - Immediately
award their finishing position. - Remove them from active rotation. -
Continue the +2 challenge to the next eligible active player. - Do not
cancel the accumulated penalty because the previous player finished.

The engine must correctly find the next eligible active player after
removing a finisher.

## 7.7 Skip

-   Skip the next active player in the current rotation.
-   With two active players, the other player is skipped and the same
    player receives another turn.
-   The additional turn is a new turn.

## 7.8 Reverse

-   Reverse the current rotation direction.
-   Example: P1 → P2 → P3 → P4 becomes P1 → P4 → P3 → P2.
-   With two active players, Reverse behaves like Skip: the opponent is
    skipped and the same player receives another turn.
-   Handle removal of finished players correctly in either direction.

## 7.9 Skip Everyone

-   Eight cards total, two per colour.
-   Skip every other active player, regardless of current rotation
    direction.
-   The player who played Skip Everyone gets another turn.
-   With two active players, the other player is skipped and the same
    player gets another turn.
-   Finished players are already out of active play and must not be
    treated as skipped active players.

The future UI will show affected opponents one by one, but the engine
must expose enough structured information/events to represent the effect
without depending on animation timing.

## 7.10 UNO declaration

-   When the human plays a card and goes from two cards to one, they
    must declare UNO.
-   The declaration window lasts approximately 2--3 seconds.
-   If the human misses the window, automatically add two penalty cards.
-   The timer is internal. Do not show a visible countdown or permanent
    reminder.
-   The human must remember to declare UNO.
-   CPU players automatically declare UNO when they reach one card.
-   If a player empties their hand, award their finishing position
    immediately. Do not delay finishing for a missed-UNO penalty.

### UNO interaction/API requirement

The engine must expose a clear declaration action that the later UI can
invoke during the valid time window. It must also expose a timeout
transition.

Do not implement a visible reminder or countdown in Stage 1. The exact
discoverable human gesture/control will be designed in Stage 3, while
preserving the agreed hidden-reminder behaviour.

Use an injectable clock/timer abstraction or a deterministic
time-advance API so timeout behaviour can be tested without sleeping for
real seconds.

Avoid real timer callbacks inside pure domain logic if a clock-driven
state transition is more testable. Document the chosen approach.

## 7.11 Finishing and game continuation

-   There is no points/scoring system.
-   Rank players in the order they empty their hands.
-   The first player to finish does not end the game.
-   A finished player leaves active rotation.
-   A finished player cannot take further turns or receive a turn
    decision.
-   Remaining active players continue.
-   When the human finishes while CPUs remain, the application later
    offers WATCH or LEAVE.
-   WATCH means spectator mode and CPUs continue automatically.
-   LEAVE returns to the main menu.
-   When all players finish, the game ends and results are produced.

The engine must expose clear state indicating: - Which players have
finished. - Their finishing positions. - Which players remain active. -
Whether the game is complete. - Whether the human has finished while
CPUs remain.

Do not let the engine depend on a Flutter route or screen.

## 7.12 Empty draw pile and recycling

When the draw pile is empty: 1. Keep the top discard card. 2. Take all
other discard cards. 3. Shuffle those cards into a new draw pile. 4.
Continue the current action.

Preserve: - Active colour. - Rotation direction. - Pending +2
accumulated amount. - Pending +4 effect. - Current turn/skip
resolution. - Any other pending decision state.

### Insufficient cards for a penalty --- unresolved

The exact rule for a penalty that requires more cards than can be
obtained from the draw pile plus recyclable discard cards has not been
decided.

Do not invent a final rule or silently draw fewer cards. Isolate this
condition behind a clearly named policy/result, preserve state safely,
and document that the user must decide the intended behaviour before
final release.

The engine should not enter a corrupted or infinite state if this
condition occurs.

------------------------------------------------------------------------

# 8. TURN ORDER AND ACTIVE PLAYER MANAGEMENT

This is a critical part of the engine.

Implement a centralized turn manager that: - Tracks
clockwise/counterclockwise direction. - Finds the next eligible active
player. - Skips finished players. - Handles two-player Skip and Reverse
correctly. - Handles Skip Everyone independently of direction. -
Supports extra turns as new turns. - Preserves pending penalties while a
player finishes. - Never returns a finished player as current player.

Do not scatter player-index arithmetic throughout card handlers.

Use player identity or stable IDs where possible. Avoid relying on list
indexes that can become invalid when players finish.

Add tests for rotation with 2, 3 and 4 players, both directions, and
after one or more players have finished.

------------------------------------------------------------------------

# 9. GAME STATE MACHINE AND VALID ACTIONS

Create explicit game phases/states sufficient to prevent invalid
actions.

Possible states include: - Game setup / initial deal. - Awaiting normal
player action. - Awaiting normal drawn-card decision. - Awaiting Wild
colour selection. - Awaiting +2 challenge decision. - Awaiting
last-chance drawn +2 PLAY/KEEP decision. - Awaiting UNO declaration or
timeout. - Resolving automatic action/penalty. - Player finished. - Game
complete.

Use names appropriate to the actual implementation.

For every state, define: - Which player owns the decision. - Which
actions are legal. - Which actions are forbidden. - How the state
advances. - What happens if an action is submitted twice or after the
state has changed.

The engine must reject invalid or stale actions safely and predictably.

Expose a query such as `legalActionsForCurrentPlayer()` or an equivalent
typed API. The UI can use it to decide which controls to display, but
the engine must still validate submitted actions.

For a pending +2 challenge, the legal choices must reflect the actual
hand and state: - PLAY_HELD_PLUS_TWO only if a +2 is held. -
ACCEPT_PENALTY. - LAST_CHANCE_DRAW.

After a Last Chance Draw: - If drawn card is +2: PLAY_DRAWN_PLUS_TWO or
KEEP_DRAWN_PLUS_TWO_AND_ACCEPT. - If not +2: apply the defined non-+2
path without offering an invalid choice.

Do not permit normal draw/play while a +2 or +4 effect is pending.

------------------------------------------------------------------------

# 10. DOMAIN EVENTS --- UI MUST NOT OWN GAME LOGIC

Create typed domain events to describe meaningful state changes. At
minimum consider:

-   GameStarted
-   CardsDealt
-   OpeningCardRevealed
-   TurnStarted
-   CardPlayed
-   CardDrawn
-   DrawnCardPlayable
-   ColourChanged
-   WildEffectResolved
-   PlusTwoStacked
-   PlusTwoAccepted
-   LastChanceDrawTaken
-   LastChancePlusTwoDecisionRequired
-   PlusFourApplied
-   PlayerSkipped
-   DirectionReversed
-   SkipEveryoneApplied
-   UnoDeclarationOpened
-   UnoDeclared
-   UnoMissed
-   PlayerFinished
-   DrawPileRecycled
-   InsufficientPenaltyCards
-   SpectatorEligible
-   GameFinished

You may refine event names and payloads, but events must be typed and
documented.

Rules: - The engine changes state and emits events. - The later UI
subscribes to events and animates them. - Animation completion must not
be required for a game rule to execute. - Do not let an animation
callback decide who plays next. - Events should include enough
information for presentation, such as player ID, card instance, amount,
affected player IDs and relevant state. - Avoid events that expose
private CPU hands to the human-facing UI.

Document event ordering for compound effects such as final +4, final +2
and Skip Everyone.

------------------------------------------------------------------------

# 11. PUBLIC ENGINE API FOR LATER STAGES

Create a clean, stable interface that Stage 2 CPU and Stage 3 UI can
consume.

At minimum, provide equivalent capabilities for:

1.  Create a new game from validated configuration.
2.  Read a safe game-state snapshot.
3.  Query current player.
4.  Query legal actions for the current player.
5.  Submit a typed player action.
6.  Resolve automatic effects.
7.  Choose a Wild colour.
8.  Submit a normal drawn-card decision.
9.  Resolve +2 challenge decisions.
10. Resolve Last Chance Draw result.
11. Declare UNO during the valid window.
12. Advance/check UNO timeout using injected time.
13. Read finishing order.
14. Determine whether game is complete.
15. Determine whether human is finished and spectator choice is
    relevant.
16. Receive/consume domain events.

The exact API shape is your architectural decision, but: - It must be
typed. - It must be documented. - It must reject illegal actions. - It
must not expose mutable internal collections. - It must be usable
without Flutter widgets. - It must be stable enough for later stages.

Provide an adapter/controller boundary if useful, but keep domain rules
independent.

------------------------------------------------------------------------

# 12. ERROR HANDLING AND INVARIANTS

Define and validate important invariants, including:

-   Total physical cards across hands, draw pile and discard pile
    remains consistent, except when a card is explicitly in a
    well-defined transition.
-   No card instance ID appears in two places simultaneously.
-   No card disappears during draw, play, penalty or recycling.
-   Active colour is always valid when the game awaits a normal
    colour-matching action.
-   A colourless Wild cannot accidentally be treated as a coloured card.
-   Pending +2 amount is positive while a +2 challenge exists.
-   Pending +4 state cannot be combined with a +2 stack.
-   Finished players have a unique finishing position.
-   Finished players are not active.
-   Current player is active whenever a player decision is expected.
-   No normal action is accepted while a mandatory decision is pending.
-   A turn cannot play more than one card.
-   Stale/double-submitted actions cannot apply twice.

Create invariant-checking helpers suitable for tests/debug builds. Do
not add expensive validation to every production frame if it is not
needed.

Return structured action results/errors rather than relying on uncaught
exceptions for expected invalid user actions.

------------------------------------------------------------------------

# 13. TESTING PLAN --- REQUIRED

Testing is a major deliverable, not an optional final check.

Write tests in organized files under `test/`. Use deterministic random
seeds and fake/injected time where appropriate.

## 13.1 Deck tests

-   Exactly 116 cards.
-   Correct number cards per colour.
-   Correct Skip/Reverse/+2 counts per colour.
-   Four ordinary Wild.
-   Four Wild +4.
-   Two Skip Everyone per colour.
-   Exactly 27 coloured cards per colour.
-   Unique IDs.
-   Valid card fields.

## 13.2 Setup tests

-   Two, three and four players accepted.
-   Invalid player counts rejected.
-   Exactly one human and correct CPU count.
-   Seven cards dealt to every player.
-   Opening colourless Wild skipped as starting effect.
-   Opening +4 skipped as starting effect.
-   Opening coloured action does not activate.
-   Active colour set correctly.
-   First-player policy is isolated and testable.

## 13.3 Matching tests

-   Same colour.
-   Same number different colour.
-   Same action different colour.
-   Mismatched colour/number rejected.
-   Wild accepted.
-   +2 cross-colour stack accepted only during pending +2.
-   Invalid action type rejected.

## 13.4 Normal draw tests

-   No playable card → draw one.
-   Newly drawn playable card can be played.
-   Newly drawn playable card can be kept.
-   Newly drawn unplayable card is kept and turn ends.
-   Cannot play a previously held card after Case A draw.
-   Player with a playable card chooses draw → draw one and end.
-   Cannot play drawn card in Case B.
-   Cannot draw normally during +2/+4 pending effect.

## 13.5 Wild and +4 tests

-   Wild can be played.
-   Colour choice is required.
-   Active colour changes after choice.
-   No player is skipped by ordinary Wild.
-   +4 chooses colour.
-   Next active player draws exactly four.
-   Next active player is skipped.
-   No +4 stacking.
-   No +2 stacking on +4.
-   Matching cards do not escape +4.
-   Final +4 awards finish but still applies penalty.

## 13.6 +2 tests

-   Any colour +2 stacks on any colour +2.
-   Each +2 adds exactly two.
-   Held +2 passes challenge.
-   Accept draws exact accumulated amount and skips.
-   Last Chance Draw is allowed even with held +2.
-   Last Chance non-+2 is kept plus full penalty; turn skips.
-   Last Chance +2 offers PLAY and KEEP.
-   PLAY adds two and passes challenge.
-   KEEP retains the drawn +2, accepts penalty and skips.
-   Player is not forced to play drawn +2.
-   Final +2 awards finishing position and challenge continues.
-   Finished player is not selected for the next challenge.

## 13.7 Skip/Reverse/Skip Everyone tests

-   Skip normal rotation.
-   Skip with two active players grants same player another turn.
-   Reverse changes direction.
-   Reverse with two active players behaves like Skip.
-   Skip Everyone skips all other active players.
-   Skip Everyone ignores rotation direction.
-   Skip Everyone grants player another turn.
-   Skip Everyone with two players works.
-   Finished players are excluded.
-   Rotation works after players finish.

## 13.8 UNO tests

-   Human goes from two cards to one: declaration window opens.
-   Declaration inside window succeeds.
-   Timeout adds exactly two cards.
-   Timeout cannot execute twice.
-   Declaration after timeout is rejected.
-   CPU UNO declaration is represented.
-   Final card finishes immediately without missed-UNO penalty delay.
-   Use fake clock/manual time advancement; do not make tests sleep 2--3
    real seconds.

## 13.9 Finishing and game lifecycle tests

-   First finisher gets first position.
-   Second finisher gets second position.
-   Finished player removed from rotation.
-   Remaining players continue.
-   All players finishing ends game.
-   Human finishing while CPUs remain enables spectator eligibility.
-   Finished player cannot act.
-   No duplicate finishing positions.

## 13.10 Draw pile recycling tests

-   Top discard remains.
-   All other discard cards recycled.
-   Recycled cards shuffled.
-   Active colour preserved.
-   Rotation preserved.
-   Pending +2 preserved.
-   Pending +4 preserved.
-   Current action/turn preserved.
-   Insufficient-card condition returns a controlled result and does not
    corrupt state.

## 13.11 Randomized simulations

Where practical, create an engine simulation harness using legal actions
and deterministic seeds. It may use simple random legal-action policies;
do not treat it as the Stage 2 strategic CPU.

Run a meaningful batch of complete games. Check: - No illegal
transition. - No duplicate/missing card IDs. - No duplicate finishing
position. - No finished player takes a turn. - No game becomes
permanently stuck without a documented unresolved condition. - Penalty
values remain correct. - Every game either finishes or hits a clearly
detected/recorded exceptional state.

Record number of simulations, seeds, failures and results. Do not
fabricate a simulation count.

------------------------------------------------------------------------

# 14. CODE QUALITY AND IMPLEMENTATION PROCESS

Use a sensible implementation order:

1.  Inspect and document existing project.
2.  Establish domain folder boundaries.
3.  Implement card models and deck builder.
4.  Implement player/game configuration and state models.
5.  Implement setup/deal/opening-card logic.
6.  Implement legal matching and normal draw.
7.  Implement Wild and +4.
8.  Implement +2 stack and all decisions.
9.  Implement Skip, Reverse and Skip Everyone.
10. Implement UNO declaration timing.
11. Implement finishing, rotation and continuation.
12. Implement draw pile recycling and unresolved-card policy.
13. Implement domain events and public API.
14. Add and run tests throughout; do not postpone all testing until the
    end.
15. Run formatter and static analysis.
16. Review invariants and integration API.
17. Update persistent docs and report.

Quality requirements: - Clear naming. - Small cohesive
classes/functions. - Avoid giant monolithic game-controller files. -
Avoid duplicated rule logic. - Avoid global mutable state. - Avoid
unexplained magic numbers. - Avoid unnecessary dependencies. - No fake
methods returning success without doing work. - No placeholder rule
branches silently pretending to be complete. - No swallowing exceptions
without reporting. - No hard-coded test-only behaviour in production
gameplay. - Comments should explain non-obvious rules and state
transitions, not restate every line.

Run at minimum: - `dart format .` or the appropriate scoped formatting
command. - `flutter analyze`. - `flutter test`.

If the project uses a different test layout or command, document why.
Fix issues caused by this stage. Distinguish pre-existing failures from
newly introduced failures.

------------------------------------------------------------------------

# 15. STAGE 1 ACCEPTANCE CRITERIA

Do not declare Stage 1 complete until all applicable criteria are
satisfied:

## Project foundation

-   [ ] Existing workspace inspected and reused.
-   [ ] Flutter project structure is valid.
-   [ ] Project dependencies are minimal and compatible.
-   [ ] Persistent documentation exists.

## Game engine

-   [ ] Exact 116-card deck is implemented and verified.
-   [ ] Seven-card deal works for 2--4 total players.
-   [ ] Opening card logic works.
-   [ ] Normal matching works.
-   [ ] Both normal draw cases work.
-   [ ] Wild works.
-   [ ] Strict +4 works.
-   [ ] Every +2 branch works.
-   [ ] Skip works.
-   [ ] Reverse works.
-   [ ] Skip Everyone works.
-   [ ] UNO declaration/timeout logic works.
-   [ ] Finishing and continued play work.
-   [ ] Draw pile recycling works.
-   [ ] Unresolved insufficient-penalty case is safely isolated and
    documented.
-   [ ] Finished players are removed from active rotation.
-   [ ] Game state invariants are checked.

## Architecture and handoff

-   [ ] Engine is independent of Flutter UI.
-   [ ] Randomness is injectable and deterministic in tests.
-   [ ] Typed actions and domain events exist.
-   [ ] Public API is documented for Stage 2/3.
-   [ ] Tests have actually been executed.
-   [ ] Actual results are recorded.
-   [ ] No known critical engine defect remains.

If an acceptance criterion cannot be met, do not mark it complete.
Explain the blocker, evidence and remaining work.

------------------------------------------------------------------------

# 16. STAGE 1 COMPLETION REPORT AND STAGE 2 HANDOFF

When implementation and verification are complete:

1.  Update `docs/UNO_X_MASTER_SPECIFICATION.md`.
2.  Update `docs/GAME_RULES.md`.
3.  Update `docs/TECHNICAL_ARCHITECTURE.md`.
4.  Update `docs/DEVELOPMENT_ROADMAP.md`.
5.  Update `docs/PROJECT_STATUS.md`.
6.  Create `docs/phase_reports/STAGE_01_REPORT.md`.

The report must include:

### A. Summary

What was actually implemented.

### B. Architecture

-   Folder/module structure.
-   Domain model descriptions.
-   State machine.
-   Turn manager.
-   Penalty manager.
-   Event system.
-   Randomness/time abstractions.

### C. Public interfaces

Provide actual class/type/method names and explain how Stage 2 CPU
will: - Read a safe state snapshot. - Obtain legal decisions. - Submit
an action. - Resolve a pending decision. - Receive results/events.

### D. File map

List important created/modified files and their purpose.

### E. Dependencies and environment

Record Flutter/Dart versions and dependencies actually used.

### F. Verification evidence

Record: - Exact commands run. - Test count and result. - Analyzer
result. - Simulation count, seeds and result. - Tests skipped and why.

### G. Known issues and unresolved decisions

At minimum preserve: 1. First-player selection policy is not finalized.
2. Insufficient recyclable cards for a large penalty is not finalized.
3. Any other issue discovered.

### H. Stage 2 instructions

Explain the exact integration points for CPU intelligence. Stage 2 must
use the real engine and must not duplicate its rules.

Update `PROJECT_STATUS.md` so a new Antigravity conversation can
continue without chat history.

**Do not start Stage 2 in this prompt.**

Finish by providing a concise factual summary: - What was completed. -
What tests actually passed/failed. - Any unresolved issue. - Where the
Stage 1 report is located. - Exact instruction: open a new Antigravity
conversation in the same workspace and run **UNO X Stage 2 --- CPU
Intelligence & Strategic AI**.

# PROMPT END

------------------------------------------------------------------------

# Stage 1 user checklist

After Antigravity finishes, verify that it has: - \[ \] Updated
`docs/PROJECT_STATUS.md`. - \[ \] Created
`docs/phase_reports/STAGE_01_REPORT.md`. - \[ \] Implemented the
116-card deck. - \[ \] Implemented the complete finalized rules. - \[ \]
Run unit tests and `flutter analyze`. - \[ \] Recorded real test
results. - \[ \] Documented unresolved decisions. - \[ \] Provided a
Stage 2 handoff.

**Do not proceed to Stage 2 just because Antigravity says "completed."
Check the report and test evidence first.**

------------------------------------------------------------------------

# Important unresolved decisions --- do not invent

1.  **First-player selection:** the user has not finalized how the first
    player is chosen. Keep it configurable and document any temporary
    development default as provisional.
2.  **Insufficient cards for a penalty:** the user has not finalized
    what happens if the draw pile and recyclable discard cards together
    cannot satisfy a penalty. Isolate this case and request the user's
    decision before final release.
3.  **Two-sided Flip Mode:** this is a possible future concept only. It
    is excluded from the initial UNO X release.
