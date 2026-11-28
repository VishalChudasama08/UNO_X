# UNO X --- Five Connected Antigravity Master Prompts

**Android · Flutter · Dart · Offline · Landscape · Human vs CPU**

## How to use this pack

This file contains five complete prompts. Run them **in order**, each in
a separate Google Antigravity conversation if you prefer. Always open
the **same UNO X workspace folder**. Copy only the relevant prompt
section into Antigravity.

The prompts do not depend on chat history. They use persistent project
documentation as the handoff mechanism.

Antigravity must maintain:

``` text
docs/
  UNO_X_MASTER_SPECIFICATION.md
  GAME_RULES.md
  UI_UX_SPECIFICATION.md
  TECHNICAL_ARCHITECTURE.md
  DEVELOPMENT_ROADMAP.md
  PROJECT_STATUS.md
  phase_reports/
    PHASE_01_REPORT.md
    PHASE_02_REPORT.md
    PHASE_03_REPORT.md
    PHASE_04_REPORT.md
    PHASE_05_REPORT.md
```

`PROJECT_STATUS.md` must always record current phase, completed work,
exact next actions, architecture, important file paths, dependencies,
commands, real test results, known issues and unresolved decisions.

**Global rules for all phases** - Inspect the workspace and read
`PROJECT_STATUS.md` and relevant specifications/reports before changing
anything. - Use the existing project; never create a duplicate nested
Flutter project. - Preserve working code and user assets. - Treat the
rules in this file and `GAME_RULES.md` as authoritative. - Never
silently alter a rule or invent a resolution for an undecided rule. - Do
not claim a test, build or device check passed unless it was actually
run. - Update documentation and phase report before handoff. - Do not
automatically start the next phase. - Core gameplay must work fully
offline. No backend, account, API or internet connection is required.

------------------------------------------------------------------------

# MASTER PROMPT 01 --- FOUNDATION & COMPLETE GAME ENGINE

## Phase 1 of 5

Copy the following prompt into Antigravity.

### PROMPT START

# UNO X --- MASTER PROMPT 01

## FOUNDATION & COMPLETE GAME ENGINE

Act as a senior Flutter/Dart architect, game-engine developer and test
engineer. Build Phase 1 of UNO X, a production-quality offline Android
card game. This phase may run in a new conversation; do not depend on
chat history.

## A. Workspace inspection and documentation

Inspect the complete workspace before coding. Identify the Flutter
project root, existing source, assets, visual references and supplied
rule documents. Read relevant files. Preserve useful work. If no Flutter
project exists, initialize it in the current workspace, not in an
unnecessary nested folder.

Create/update the persistent documentation files listed at the beginning
of this pack. Write `GAME_RULES.md` from the exact rules below. Record
ambiguities separately.

## B. Product and architecture

-   Name: UNO X.
-   Android, Flutter, Dart.
-   Landscape left and landscape right only.
-   Fully offline; no backend.
-   Two to four players: one human plus one to three CPUs.
-   Premium modern interface with classic UNO-inspired cards.
-   2D rendering with subtle 2.5D depth; no heavy 3D engine.
-   Initial release does not include two-sided Flip Mode.
-   Use modular architecture. Recommended: Riverpod for app state later,
    Flutter native animations, Flutter Test, SharedPreferences for
    settings in a later phase.
-   Verify package compatibility before adding dependencies.
-   The game engine must be plain Dart and must never depend on Flutter
    widgets/UI.
-   Inject random-number generation. Real gameplay is random; tests can
    use deterministic seeds.

Separate domain models, deck, legal-action validation, turn management,
penalty management, finishing/ranking, state transitions and events. Do
not build full UI or CPU strategy in Phase 1. Provide documented
interfaces for later phases.

## C. Exact deck --- 116 cards

Four colours: Red, Green, Blue, Yellow.

**Number cards: 76** Each colour has one 0 and two each of 1--9: 19 per
colour.

**Coloured actions: 24** Each colour has two Skip, two Reverse and two
Draw Two (+2).

**Wild: 8** Four ordinary Wild and four Wild Draw Four (+4).

**Custom Skip Everyone: 8** Two per colour.

Total exactly 116. Every physical card instance needs a unique ID.
Ordinary Wild and Wild +4 are different types.

## D. Authoritative game rules

### Players and opening

-   Deal seven cards to each player.
-   Reveal opening cards until a coloured card is found.
-   Colourless Wild or Wild +4 is discarded without effect; reveal
    again.
-   First coloured card sets active colour.
-   Opening Skip, Reverse, +2 or Skip Everyone does not activate its
    effect.
-   First-player selection is undecided. Isolate it behind a
    configurable policy and document the default used for development.

### Matching

A card is normally playable if it matches active colour OR number/action
type. Wild is always playable. Special exception: any colour +2 stacks
on any colour +2.

Examples: Red 5 → Green 5; Red 5 → Red 8; Red Skip → Green Skip; Blue
Reverse → Yellow Reverse.

### One card per turn

At most one card may be played in a turn. If an action grants the same
player another turn, that is a new turn.

### Normal drawing

**If no playable card exists:** draw exactly one. If the newly drawn
card is playable, the player may play only that newly drawn card
immediately or keep it and end the turn. If not playable, keep it and
end. They cannot draw then play another previously held card.

**If a playable card exists but the player chooses to draw:** draw one,
keep it and end the turn. No card may be played that turn, including the
drawn card.

Normal draw rules never override +2 or +4 challenges.

### Ordinary Wild

Play anytime, choose Red/Green/Blue/Yellow, set active colour. No
penalty and no skipped player.

### Wild Draw Four (+4)

Play +4, choose colour, next active player automatically draws exactly
four and is skipped. No +4 stacking, no +2 stacking on +4, no challenge
or escape. This applies even if the affected player holds matching
cards, Wild, +2 or +4. If the +4 player empties their hand, award
finishing position immediately but still apply the penalty.

### Flexible +2 stacking

Any colour +2 stacks on any colour +2; each adds two to accumulated
penalty.

Facing a +2 challenge, player may: 1. **PLAY +2:** play any +2 already
in hand; add two and pass challenge. 2. **ACCEPT:** draw all accumulated
penalty cards, keep them and skip turn. 3. **LAST CHANCE DRAW:**
optional draw exactly one card, even if they already hold +2. - If not
+2: keep it, draw/keep the full accumulated penalty and skip. - If +2:
choose **PLAY** (play newly drawn +2, add two, pass challenge) or
**KEEP** (keep it, accept accumulated penalty and skip).

The player is not forced to play a newly drawn +2. A player may finish
by playing their final +2 during a stack; award finishing position
immediately but continue the challenge against the next active player.

### Skip

Skip next active player in current rotation. With two active players,
skip the opponent and same player gets another turn.

### Reverse

Reverse current rotation direction. With two active players, behave like
Skip.

### Skip Everyone

Eight cards, two per colour. Skip every other active player regardless
of rotation direction. Player who played it gets another turn. With two
active players, skip the other and grant same player another turn.

### UNO

When human goes from two cards to one, they must declare UNO within
approximately 2--3 seconds. If missed, automatically add two penalty
cards. The internal timer runs without visible countdown or reminder. Do
not show a permanent UNO reminder button. CPU automatically declares
UNO. If a player empties their hand, award finishing position
immediately; do not delay finishing for missed-UNO penalty.

### Finishing

No points. Rank players by order they empty their hands. First finisher
does not end game. Finished players leave active rotation. Remaining
players continue. When human finishes before CPUs, later UI offers WATCH
or LEAVE. WATCH means CPUs continue in spectator mode; LEAVE returns to
menu. When all players finish, show rankings.

### Empty draw pile

Keep top discard; shuffle all other discard cards into new draw pile.
Preserve active colour, direction, +2 amount, +4 effect, turn and skip
state. **Unresolved:** exact behaviour if a penalty exceeds all
available draw/recyclable cards. Isolate behind a policy and do not
invent a final rule.

## E. Domain API and events

Create typed models for card, colour, type, player, game
configuration/state, active colour, direction, current player,
draw/discard piles, pending +2, pending +4, UNO window, finished players
and game status.

Create structured events such as `CardPlayed`, `CardDrawn`,
`ColourChanged`, `PenaltyStacked`, `PenaltyAccepted`, `PlayerSkipped`,
`DirectionReversed`, `PlayerFinished`, `UnoMissed`, `GameFinished`,
`DrawPileRecycled`.

Engine owns truth; UI later visualizes events. Animations never
determine rules.

Expose documented interfaces for new game, state snapshot, legal-action
query, validated action submission, automatic effect progression and
event delivery.

## F. Tests

Implement and execute tests for: - Exact 116-card composition and unique
IDs. - Seven-card deal and opening-card handling. - Matching by
colour/number/action. - Wild colour selection. - Both normal draw
cases. - +4 exact penalty and skip. - Cross-colour +2 stacking. - All +2
decisions, including last-chance non-+2 and drawn +2 PLAY/KEEP. -
Finishing during +2 stack. - Skip/Reverse and two-player behaviour. -
Skip Everyone. - UNO timeout penalty. - Finishing, active-player removal
and continued play. - Draw-pile recycling with pending state. -
Deterministic random seed.

Run randomized engine simulations where practical. Detect illegal plays,
wrong penalties, duplicate finishing places, finished players taking
turns, invalid indexes, deadlocks and card-accounting corruption.

Format Dart, run `flutter analyze` and tests. Do not claim results
unless actually run.

## G. Phase 1 completion and handoff

Phase 1 is complete only when the deck, rules, turn/penalty/finishing
systems and documented public interfaces work; tests have run;
unresolved issues are recorded; and no known critical engine defect
remains.

Update specifications, create `docs/phase_reports/PHASE_01_REPORT.md`,
and update `docs/PROJECT_STATUS.md`. Record architecture, APIs, file
paths, dependencies, commands, actual test results, known issues,
unresolved rules and exact Phase 2 integration instructions.

Do not start Phase 2. Tell the user to open a new conversation in the
same workspace and run Master Prompt 02.

### PROMPT END

------------------------------------------------------------------------

# MASTER PROMPT 02 --- CPU INTELLIGENCE & STRATEGIC AI

## Phase 2 of 5

### PROMPT START

# UNO X --- MASTER PROMPT 02

## CPU INTELLIGENCE & STRATEGIC AI

Act as a senior game-AI engineer and Flutter/Dart developer. Implement
the CPU intelligence layer and integrate it with the existing Phase 1
game engine. This is a new-conversation-safe prompt.

## A. Recover and audit

Inspect workspace. Read `PROJECT_STATUS.md`, master specification,
`GAME_RULES.md`, `TECHNICAL_ARCHITECTURE.md` and Phase 1 report. Inspect
actual source and tests. Run relevant tests before changes. If Phase 1
has critical failures, report and resolve only what is necessary for
stable integration. Preserve engine behaviour.

## B. CPU requirements

One human plus one to three CPUs. Three difficulty levels: Easy, Medium,
Hard. Difficulty is hidden from the human. CPU obeys exactly the same
rules as the human; difficulty changes strategic quality, never rule
permissions.

### Configuration modes

1.  **Individual Selection:** user chooses each CPU difficulty
    separately.
2.  **Balanced Random:** each CPU independently receives
    Easy/Medium/Hard with approximately 33.33% each (adjust rounding to
    total 100%). Do not enforce a group quota; all CPUs may get the same
    level.
3.  **Custom Probability:** user supplies Easy/Medium/Hard probabilities
    totalling 100%, e.g. 25%, 15%, 60%. Validate inputs and use correct
    weighted independent sampling for each CPU.

Random assignments remain hidden during gameplay. New games generate
fresh assignments for random modes. PLAY AGAIN later returns to setup
with prior configuration preselected, but creates fresh random
assignments when starting. Inject randomness so tests can reproduce
assignments.

## C. AI architecture

Separate state observation, legal-action acquisition, strategy
evaluation, difficulty policy, action selection and thinking delay. The
engine remains the authority for legal actions and state transitions. Do
not duplicate rules in CPU code. Never inspect opponents' hidden hands;
use only CPU's own hand and public information.

Observe own hand, active colour, top discard, public opponent card
counts, active players, direction, pending penalties, legal choices and
finishing threats.

### Easy

Basic legal matching, simple colour choices, simple penalty decisions
and occasional valid suboptimal choices. Never intentionally violate
rules.

### Medium

Consider hand colour distribution, future playability, opponent card
counts, Skip/Reverse utility, Wild colour choice and +2 decisions.
Balance immediate progress and future flexibility.

### Hard

Evaluate legal actions strategically. Consider opponent threats,
finishing opportunities, active colour, likely future playability,
Skip/Reverse/Skip Everyone, Wild colour choice, +2 stack versus
acceptance, last-chance draw risk/reward, and PLAY versus KEEP for a
newly drawn +2. Hard should be strong but computationally lightweight,
not omniscient.

## D. Special decisions

Implement strategic handling for: - Ordinary Wild colour choice. -
Strict +4 automatic penalty; no challenge. - Skip, Reverse and Skip
Everyone. - All +2 choices: held +2, accept, optional last-chance draw
even with a held +2, non-+2 result, and drawn +2 PLAY/KEEP. - Finishing
with a final card or final +2. - Automatic CPU UNO declaration.

CPU must use engine's actual legal choices and workflow.

## E. Delay and spectator speed

Normal CPU thinking delay randomized approximately 0.4--1.8 seconds.
Make delay injectable and speed-aware: - Normal 1×. - Spectator 1×, 2×,
3×, 4×. - Higher speed shortens CPU delay and later visual animation
duration. - Speed never changes rules, omits decisions or bypasses
events. - Pause safely freezes/cancels pending work. - Prevent duplicate
or stale asynchronous actions.

## F. Tests

Test: - Each difficulty selects legal actions. - Independent assignment
and Balanced Random behaviour over many trials. - Custom probability
validation and weighted sampling. - Seed reproducibility. - New-game
random regeneration. - Difficulty hidden from public gameplay state. -
Wild/+4, every +2 branch, Skip/Reverse/Skip Everyone. - CPU UNO and
finishing. - Delay scaling, pause and cancellation races. - CPU-vs-CPU
full-game simulations.

Record simulation counts, failures, illegal actions, stuck games and
reproducible seeds. Never claim unrun tests passed.

## G. Completion and handoff

Phase 2 is complete when all difficulty modes, assignment modes, special
decisions, delay integration and tests work. Format, analyze and run
tests.

Update specifications, create `docs/phase_reports/PHASE_02_REPORT.md`,
and update `PROJECT_STATUS.md` and architecture docs. Record strategy
design, public UI integration API, assignment algorithm, actual
test/simulation results, files/dependencies, issues and exact Phase 3
tasks.

Do not start Phase 3. Tell the user to run Master Prompt 03 in a new
conversation using the same workspace.

### PROMPT END

------------------------------------------------------------------------

# MASTER PROMPT 03 --- COMPLETE UI/UX & GAMEPLAY EXPERIENCE

## Phase 3 of 5

### PROMPT START

# UNO X --- MASTER PROMPT 03

## COMPLETE UI/UX, GAMEPLAY TABLE & ANIMATIONS

Act as a senior Flutter UI/UX engineer and mobile game animation
specialist. Build the complete user-facing application and integrate the
existing game engine and CPU system. Do not rely on chat history.

## A. Recover workspace

Inspect workspace. Read `PROJECT_STATUS.md`, all specifications and
Phase 1/2 reports. Inspect actual code, run relevant tests and review
all user-provided reference images in the workspace. Use images as
visual references; recreate card faces natively with Flutter/vector
drawing unless production assets are explicitly supplied. Preserve
working code and rules.

## B. Visual identity

-   Name: UNO X.
-   Tagline: "Classic Rules. Unexpected Fun."
-   Hybrid design: classic UNO-inspired card identity + premium modern
    app interface.
-   Four familiar colours; recognizable number/action symbols; white
    card borders.
-   Custom Skip Everyone symbol clearly distinct from Skip and Reverse.
-   Dark premium table.
-   2D with subtle 2.5D depth, shadows, highlights, layering and
    restrained glow.
-   Flutter widgets, vector shapes, CustomPainter and native animation.
-   No heavy 3D engine.
-   Do not use official UNO/Mattel logos, art or audio.

## C. Orientation and responsiveness

Lock to landscape left and landscape right. All screens landscape.
Support different screen sizes/aspect ratios, safe areas, cutouts and
system bars. Use responsive constraints; cards and touch targets must
remain readable.

## D. Screens and navigation

### 1. Welcome

UNO X logo, dark premium background, four-colour accents, card
shuffle/flip animation, tagline and large PLAY button. Smooth transition
to menu.

### 2. Main Menu

Prominent PLAY, logo, animated card/table background, HOW TO PLAY,
SETTINGS and EXIT. Clean modern layout.

### 3. How to Play

Explain the actual custom rules: deck, matching, draw, Wild, +4, +2
stack, Skip, Reverse, Skip Everyone, UNO penalty, finishing and
spectator. Match `GAME_RULES.md` exactly.

### 4. Game Setup

Choose 2/3/4 total players; one human included automatically. Human
display name/avatar; CPU slots with names/avatars; game preview; START
GAME.

### 5. CPU Setup

Support Individual, Balanced Random and Custom Probability. Validate
custom probabilities total 100%. Explain independent assignment but do
not reveal actual CPU difficulty during play. Preserve prior settings on
Play Again; generate fresh random assignments when new game starts.

### 6. Gameplay layout

Four-player arrangement: human bottom, CPU 1 top, CPU 2 left, CPU 3
right. Leave unused positions empty for fewer players. Opponent panels
show avatar, name, card count, active-turn highlight, UNO status and
finished status. Keep compact.

Central table: dark premium 2.5D surface, draw/discard piles,
active-colour indicator, direction indicator, turn feedback and brief
notifications.

**Draw pile:** UNO X card backs, layered subtle depth, tappable only
when drawing is legal.

**Discard pile:** current top card fully visible; only immediately
previous card partially visible underneath, slightly rotated/offset.
Hide older cards. On play, old top shifts underneath and new card flies
onto top.

**Human hand and gestures:** - Horizontal arrangement with slight
overlap. - Horizontal finger swipe changes selected card. - Selected
card lifts slightly; do not dramatically enlarge. - Upward swipe on
selected card throws it to discard pile. - Tapping already
selected/lifted card also throws it. - Upward swipe and selected-card
tap do the same action. - No separate PLAY button. - First tap selects;
tapping selected card again plays. - Tapping another card selects it. -
Horizontal selection must never accidentally play. - Invalid cards
cannot play; show subtle feedback. - Reliable one-finger gesture
arbitration. - Cards remain readable with many cards; horizontal
scrolling smooth. - Avoid unnecessary movement of existing cards.

**Draw animation:** only newly drawn card moves from draw pile, flips to
reveal face and joins end of human hand. Existing cards remain mostly
stationary; no full-hand shuffle. CPU card animates toward CPU area and
count updates. Penalty cards animate sequentially or in a clear grouped
sequence.

**Card backs:** dark premium background, bold UNO X logo, four-colour
accents, rounded white border and subtle depth.

### 7. Notifications

Brief animated messages near table: SKIPPED, REVERSE, DRAW TWO, WILD
DRAW FOUR, EVERYONE SKIPPED, UNO, finishing position. Small effects, no
blocking popups for ordinary actions.

### 8. Wild colour overlay

For Wild and +4: subtly dim table, show four large Red/Green/Blue/Yellow
buttons in a diamond. Clear touch targets; only valid choices active;
smooth transition.

### 9. +2 challenge overlay

Automatically show only currently valid choices: - PLAY +2 only if held
+2 exists. - ACCEPT PENALTY. - LAST CHANCE DRAW. If last-chance draw
produces +2, offer PLAY DRAWN +2 and KEEP +2 & ACCEPT PENALTY. If
non-+2, apply rule automatically. Glass-style contextual overlay; CPU
decisions automatic. Never display unavailable options.

### 10. UNO declaration

No permanent UNO reminder button and no visible countdown. Human must
remember. Internal 2--3 second window; missed declaration adds two
cards. CPU declares automatically. Provide a natural discoverable way to
perform a valid declaration without turning it into a permanent reminder
or visible countdown. Immediate finishing is never delayed.

### 11. Pause

Pause icon; Resume, Restart, Settings, Main Menu. Pause CPU decisions,
timers and animations safely. Resume exactly. Restart and Main Menu
require confirmation; warn progress may be lost if no real save exists.

### 12. Spectator

When human finishes before CPUs, offer WATCH/LEAVE. WATCH continues
CPUs; LEAVE returns menu. Same table, clear spectator label, EXIT
SPECTATOR. Additional speed bar only in spectator: 1×, 2×, 3×, 4×,
default 1×. Scale CPU delays and visual animations but never skip
decisions or change rules. Results appear automatically when all finish.

### 13. Results

Show positions, names and avatars. Special first-place card-themed
celebration. No points. MAIN MENU and PLAY AGAIN. PLAY AGAIN opens setup
with previous player count, human profile and CPU configuration
preselected. Fresh deck and fresh random CPU assignments; no old game
state carries over.

### 14. Settings

Music on/off and volume; sound effects on/off and volume; vibration;
animations on/off; animation quality Low/Medium/High; table theme (Dark
Premium initially). Save automatically. Disabled/reduced animation mode
must remain usable.

## E. Animation quality

Implement dealing, draw flight/flip, card selection elevation, card
throw, discard shift, Wild transition, +2/+4 penalty, Reverse indicator,
Skip and sequential Skip Everyone highlights, UNO feedback, finishing
and results celebration. Use appropriate easing/duration. Domain events
trigger animations; animation never determines rules. Prevent duplicate
actions. Respect pause, lifecycle and reduced animation settings. Avoid
full-screen rebuilds for small changes.

## F. Audio

Integrate suitable maintained audio package. Add card play/draw,
penalties, action, UNO, finish and UI sounds; optional music. Use
original/licensed assets only. If assets unavailable, build service
interfaces and document omissions; do not leave broken references.

## G. Integration and tests

Game engine is source of truth. UI submits intent; engine validates. CPU
uses existing CPU layer. Test navigation, setup validation, gestures,
invalid play, draw, Wild, +2 option visibility, pause/resume, spectator
speed, results/Play Again, settings persistence and landscape layouts.
Run widget/integration tests and Android build where possible.
Distinguish emulator testing from physical-device testing.

## H. Phase 3 completion and handoff

Complete all screens, responsive landscape UI, real engine/CPU
integration, gestures, animations, overlays, spectator speed and
settings. Run tests and analyze. Update specifications, create
`docs/phase_reports/PHASE_03_REPORT.md`, and update `PROJECT_STATUS.md`.
Record actual tests, build/device status, assets, dependencies, known
issues and exact Phase 4 tasks. Do not start Phase 4. Tell user to run
Master Prompt 04 in a new conversation in the same workspace.

### PROMPT END

------------------------------------------------------------------------

# MASTER PROMPT 04 --- INTEGRATION, TESTING & QUALITY ASSURANCE

## Phase 4 of 5

### PROMPT START

# UNO X --- MASTER PROMPT 04

## FULL INTEGRATION, QUALITY ASSURANCE & POLISH

Act as a senior Flutter QA engineer, mobile performance engineer and
game integration specialist. Make the complete UNO X application
reliable, polished and ready for release preparation. Do not rely on
chat history.

## A. Recover and baseline

Inspect workspace. Read `PROJECT_STATUS.md`, all specifications and
Phase 1--3 reports. Inspect actual code, assets, dependencies and tests.
Run current tests/analyzer and create a baseline report before
modifications. Verify prior work rather than assuming it is correct.

## B. End-to-end integration audit

Test the full flow: Welcome → Main Menu → Setup → CPU config → Game →
human actions → special overlays → finishing → WATCH/LEAVE → spectator →
results → Play Again → setup. Verify settings, pause, restart and exit
confirmations. Engine remains source of truth.

## C. Rules conformance

Compare actual code against `GAME_RULES.md`: - Exact 116 cards and
seven-card deal. - Opening card handling. - Matching and
one-card-per-turn. - Both normal draw cases. - Wild and strict +4. -
Cross-colour +2 stack and every Last Chance branch. - Finishing during
+2. - Skip/Reverse with two players. - Skip Everyone independent of
direction. - Hidden UNO timer and two-card penalty. - Immediate
finishing and continued play. - Draw recycling preserves pending state.

Do not invent answers to unresolved rules.

## D. State and edge-case tests

Test combinations: - Final +4 and final +2. - Finished player removed
from rotation. - Skip/Reverse with two active players. - Skip Everyone
after other players finish. - +2 with/without held +2. - Last Chance
producing +2/non-+2. - Draw pile empty during penalty. - Recycling
during pending +2. - CPU reaches one card. - Human misses UNO. - Pause
during CPU delay, overlay, timer and animation. - App
background/foreground during turn. - Spectator speed changes during
delay/animation. - Rapid repeated gestures/taps. - New game after
results. - Late or duplicate async callbacks.

Detect duplicate execution, invalid transitions, stuck games and race
conditions.

## E. CPU audit

Verify public-information boundaries, hidden difficulty, all assignment
modes, independent random assignment, fresh assignments for new games,
legal actions, all special +2 decisions, auto UNO, delay scaling and
pause cancellation. Run seeded full-game simulations and record counts,
failures, illegal actions, stuck games, exceptions and reproducible
seeds.

## F. UI/gesture audit

Verify landscape left/right, aspect ratios, safe areas, card
readability, horizontal selection, upward throw, selected-card tap, no
accidental play, invalid-card prevention, draw restrictions during
challenges, two-card discard appearance, draw-only-new-card animation,
valid contextual options, hidden CPU difficulty and no visible UNO
reminder/countdown.

## G. Performance and lifecycle

Inspect frame smoothness, widget rebuilds, controller disposal, timers,
async cleanup, assets, blur/glow cost, audio lifecycle, battery use and
large computations. Optimize based on actual findings. Verify
pause/resume, background/foreground, audio interruptions, orientation
and exit/restart warnings. Do not claim saved-game support unless
implemented and tested.

## H. Accessibility/usability

Check contrast, labels, touch targets, text scaling, invalid-action
feedback, colour-independent action symbols, reduced animation and
sound/vibration controls.

## I. Quality gates

Run formatting, `flutter analyze`, all unit/widget/integration tests and
Android debug/release build checks as appropriate. Fix
critical/high-priority defects. Do not hide flaky tests or suppress
warnings without reason. Record exact commands and real outcomes;
distinguish skipped tests.

## J. Phase 4 completion and handoff

Complete end-to-end flow, rule audit, stable CPU integration,
gesture/overlay reliability, pause/lifecycle/spectator behaviour,
executed tests/simulations, Android builds and performance review.
Document unresolved blockers honestly.

Create `docs/phase_reports/PHASE_04_REPORT.md`, update
`PROJECT_STATUS.md` and relevant QA/architecture docs. Record test
counts, failures, simulation seeds, build/device checks, performance
observations, known issues and exact Phase 5 tasks. Do not start Phase
5. Tell user to run Master Prompt 05 in a new conversation in the same
workspace.

### PROMPT END

------------------------------------------------------------------------

# MASTER PROMPT 05 --- FINAL ANDROID RELEASE & APK

## Phase 5 of 5

### PROMPT START

# UNO X --- MASTER PROMPT 05

## FINAL ANDROID RELEASE, APK & DELIVERY

Act as a senior Flutter release engineer and Android build specialist.
Prepare the completed UNO X project for Android installation and
distribution. Do not rely on chat history.

## A. Recover and verify

Inspect workspace. Read `PROJECT_STATUS.md`, all specifications and
Phase 1--4 reports. Inspect actual source, dependencies, Android
configuration and assets. Confirm Phase 4 criteria and release blockers.
Run relevant tests before release changes. Do not assume prior builds
succeeded.

## B. Android identity

Review/finalize: - App name: UNO X. - Unique reverse-domain application
ID; document the chosen value and do not pretend it belongs to a real
company. - Original app icon and splash screen. - Version name and
version code. - Landscape left/right policy. - Compatible minimum/target
SDK for current Flutter toolchain. - App theme and system bars.

Do not use official UNO/Mattel logos, artwork or copyrighted audio.

## C. Assets and packaging

Verify every referenced asset exists, remove unnecessary unused large
assets, check font/audio licensing, app icon, splash screen and no
development-only files or secrets. If assets are missing, document the
omission rather than claiming completion.

## D. Signing and security

Prepare release signing configuration. Explain debug vs release signing.
If keystore is not configured, provide secure local instructions. Do not
invent passwords, hard-code secrets or commit keystores. Ensure
`.gitignore` excludes signing credentials and local secrets. If user
credentials are needed, document the exact remaining step and produce a
buildable configuration where possible.

## E. Build artifacts

Build and verify APK for direct installation. Build AAB only if
requested/appropriate for Play Store. Use actual project config. Verify
file existence, size, version and signing status. Record exact command,
result and artifact path. Never claim an artifact exists unless
verified.

## F. Install/smoke test

If emulator/device available, install and launch. Check landscape,
welcome/menu, start game, core card interaction, one special
action/overlay, pause/resume and results where practical. Distinguish
emulator testing from physical-device testing. If no device, report
build verification only.

## G. Documentation

Create/update: - `docs/phase_reports/PHASE_05_REPORT.md` -
`docs/PROJECT_STATUS.md` - `README.md` - `docs/RELEASE_NOTES.md` -
`docs/BUILD_AND_INSTALL.md`

README: product overview, features, stack, project structure, dependency
setup, tests and APK build. BUILD_AND_INSTALL: exact verified commands.
RELEASE_NOTES: implemented features and limitations honestly.

## H. Final acceptance

Verify launch, landscape, offline gameplay, exact deck, CPU, custom
rules, spectator, settings, no known critical runtime exceptions,
artifact verification, signing status and documentation.

Do not claim Play Store release or signed production release unless it
actually happened.

## I. Final handoff

Provide final delivered features, APK/AAB path if produced, build/test
results, signing status, device/emulator verification, limitations and
user steps still required. Update all docs. Do not start unrelated
online multiplayer or two-sided Flip Mode unless explicitly requested
for a future version.

### PROMPT END

------------------------------------------------------------------------

# User execution checklist

-   [ ] Use one persistent UNO X workspace folder.
-   [ ] Run Prompt 01 and verify Phase 1 report/status.
-   [ ] Open a new conversation in the same workspace; run Prompt 02.
-   [ ] Verify Phase 2 report/status.
-   [ ] Open a new conversation in the same workspace; run Prompt 03.
-   [ ] Verify Phase 3 report/status.
-   [ ] Open a new conversation in the same workspace; run Prompt 04.
-   [ ] Verify Phase 4 report/status.
-   [ ] Open a new conversation in the same workspace; run Prompt 05.
-   [ ] Verify APK, build instructions and final report.

## Explicitly unresolved decisions

1.  **First-player selection:** not finalized. Keep configurable and
    document the development default.
2.  **Insufficient recyclable cards for a penalty:** not finalized.
    Isolate the policy; ask the user before deciding final behaviour.
3.  **Two-sided Flip Mode:** an idea for a possible future version only.
    It is not included in this initial UNO X release.

**Continuity principle:** The five prompts are connected by persistent
workspace files, not chat history. Always use the same folder and read
`docs/PROJECT_STATUS.md` before moving to the next phase.
