# UNO X --- STAGE 2 MASTER PROMPT

## CPU Intelligence, Strategic Decision-Making & Opponent Behaviour

**Prompt type:** Standalone implementation specification for Google
Antigravity\
**Project:** UNO X\
**Stage:** 2 of 5\
**Platform:** Android (Flutter)\
**Language:** Dart\
**Gameplay:** Offline, one human player versus 1--3 CPU opponents\
**Primary deliverable:** A configurable, testable CPU decision system
that plays the complete UNO X rule set strategically, fairly and
consistently.

------------------------------------------------------------------------

# Instructions for using this prompt

1.  Open the existing UNO X project workspace in Google Antigravity.
2.  Start a new Antigravity conversation if desired.
3.  Paste the complete prompt between **PROMPT START** and **PROMPT
    END**.
4.  Keep using the same workspace folder used for Stage 1.
5.  Antigravity must inspect the actual Stage 1 implementation and its
    reports before changing code.
6.  Do not begin Stage 3 until the Stage 2 acceptance criteria and
    handoff are complete.

This prompt is designed to work in a new conversation. **The workspace
documentation and code are the continuity source, not previous chat
history.**

------------------------------------------------------------------------

# PROMPT START

# UNO X --- STAGE 2

# CPU INTELLIGENCE, STRATEGIC DECISION-MAKING & OPPONENT BEHAVIOUR

You are acting as a senior game-AI engineer, Dart architect,
strategy-game designer and automated test engineer.

Your assignment is to implement **Stage 2 of UNO X**: a complete CPU
intelligence layer that makes one to three computer-controlled opponents
play the game intelligently, credibly and in accordance with the exact
custom rules.

This is not a request to make CPUs randomly throw legal cards. Build a
maintainable decision system with distinct difficulty profiles,
meaningful strategic choices, configurable difficulty probabilities,
fair information boundaries, deterministic testing and a clean
integration contract for the later Flutter UI.

The CPU system must use the Stage 1 game engine as the single authority
for rules. It must never duplicate or bypass rule enforcement.

------------------------------------------------------------------------

# 1. WORKSPACE DISCOVERY AND STAGE 1 VALIDATION --- FIRST TASK

Before editing anything:

1.  Inspect the entire workspace and identify the actual project root.
2.  Read `docs/PROJECT_STATUS.md`, `docs/TECHNICAL_ARCHITECTURE.md`,
    `docs/GAME_RULES.md`, `docs/UNO_X_MASTER_SPECIFICATION.md`,
    `docs/DEVELOPMENT_ROADMAP.md`, and
    `docs/phase_reports/STAGE_01_REPORT.md`.
3.  Inspect the real Stage 1 source code, public game-engine APIs,
    domain models, events, state transitions and tests.
4.  Read the Stage 1 completion report and compare its claims with the
    implementation.
5.  Run the existing analyzer and complete test suite before making
    changes.
6.  Record the actual Flutter/Dart versions, baseline test count,
    baseline failures and warnings.
7.  Identify how the engine represents legal actions, active players,
    current direction, hand contents, pending +2 challenges, forced +4
    effects, UNO state, finished players and game lifecycle.
8.  Identify whether Stage 1 provides deterministic random-number
    injection, a clock abstraction, immutable state snapshots and domain
    events.
9.  Do not assume names, APIs, folders or classes from this prompt
    exist. Adapt to the actual Stage 1 implementation while preserving
    its architecture.
10. If a Stage 1 feature or API is missing, document the gap and decide
    whether a minimal safe compatibility improvement is required. Do not
    silently rewrite the engine.
11. Do not delete or replace working Stage 1 code merely to match a
    preferred architecture.
12. Do not proceed with CPU implementation if the engine cannot reliably
    expose legal actions and apply validated actions. First repair or
    isolate the minimum required engine integration gap, add tests, and
    document the change.

## 1.1 Stage 1 is the authority

The following are non-negotiable:

-   The Stage 1 engine remains the only authority for card legality,
    turn order, penalties, player finishing and state transitions.
-   CPU code chooses among actions exposed by the engine; it does not
    mutate game state directly.
-   CPU code must not invent alternate interpretations of the rules.
-   CPU decisions must be based only on information that a player at the
    table is entitled to know.
-   Every selected action must be validated by the engine before it is
    applied.
-   UI widgets must not contain CPU strategy logic.

If Stage 1's actual public API differs from the expected interface
described here, create a thin adapter rather than forcing a broad engine
refactor.

------------------------------------------------------------------------

# 2. PERSISTENT DOCUMENTATION --- UPDATE CONTINUITY

Create or update these files:

``` text
docs/
├── UNO_X_MASTER_SPECIFICATION.md
├── GAME_RULES.md
├── UI_UX_SPECIFICATION.md
├── TECHNICAL_ARCHITECTURE.md
├── DEVELOPMENT_ROADMAP.md
├── PROJECT_STATUS.md
└── phase_reports/
    ├── STAGE_01_REPORT.md
    └── STAGE_02_REPORT.md
```

Also create a dedicated AI design document:

``` text
docs/CPU_AI_SPECIFICATION.md
```

### `CPU_AI_SPECIFICATION.md`

Document:

-   CPU architecture and module boundaries.
-   Difficulty definitions and actual implemented behaviour.
-   Strategy features and their weights, if a weighted model is used.
-   Information available to a CPU and information deliberately hidden.
-   Decision flow for every action category.
-   Difficulty assignment and probability configuration.
-   Thinking-delay policy and how it is separated from game logic.
-   Randomness and deterministic testing strategy.
-   Known limitations and future extension points.

### `PROJECT_STATUS.md`

Update it with:

-   Current stage and completion status.
-   Actual project root and environment versions.
-   Stage 1 baseline and Stage 2 final analyzer/test results.
-   New files and changed files.
-   CPU decision API and integration contract.
-   Implemented difficulty profiles.
-   How difficulty assignment is configured.
-   Known bugs, limitations and unresolved decisions.
-   Exact next tasks for Stage 3.
-   Any engine compatibility changes made during Stage 2.

### `STAGE_02_REPORT.md`

Include:

1.  Executive summary.
2.  Stage 1 baseline verification.
3.  AI architecture.
4.  Difficulty profiles and their measurable differences.
5.  Strategy and decision rules.
6.  Fair-information policy.
7.  CPU setup and assignment behaviour.
8.  Testing performed and actual results.
9.  Simulation results and observed weaknesses.
10. File map and public APIs.
11. Known limitations and unresolved decisions.
12. Stage 3 handoff instructions.

Do not claim a feature, test or simulation succeeded unless it was
actually run and verified.

------------------------------------------------------------------------

# 3. PRODUCT AND GAME CONTEXT

## 3.1 Product

-   Product name: **UNO X**
-   Flutter/Dart Android game.
-   Fully offline.
-   One human player and one to three CPU opponents.
-   Two to four players total.
-   Landscape left and right.
-   No server, account, internet or online multiplayer dependency.
-   Modern premium presentation will be implemented in Stage 3.
-   Stage 2 focuses on CPU decision-making, not final UI.

## 3.2 Exact deck

The game uses exactly **116 unique card instances**:

-   Four colours: Red, Green, Blue and Yellow.
-   Number cards: 76 total --- per colour one 0 and two each of 1--9.
-   Coloured action cards: 24 total --- per colour two Skip, two Reverse
    and two Draw Two (+2).
-   Ordinary Wild: 4.
-   Wild Draw Four (+4): 4.
-   Custom Skip Everyone: 8 --- two per colour.

Do not create extra cards or alter card counts.

## 3.3 Rule reference

Read `docs/GAME_RULES.md` and the actual Stage 1 engine. The following
summary is included to make this prompt self-contained. If a discrepancy
is found, stop and document it rather than silently choosing a new rule.
The user's finalized rules and verified Stage 1 engine are the baseline.

### Matching

A card is normally playable if it matches the active colour or the top
discard's number/action symbol/type. Wild is playable at any time. Any
colour +2 can stack on any colour +2.

### One card per turn

At most one card is played per turn. An effect that grants the same
player another turn creates a separate new turn.

### Normal draw

-   If the player has no playable card, draw exactly one. If it is
    playable, the player may play only that newly drawn card immediately
    or keep it and end the turn. If it is not playable, keep it and end
    the turn.
-   If the player already has one or more playable cards but chooses to
    draw, the drawn card must be kept and the turn ends immediately. The
    player cannot play any card that turn.
-   A normal draw cannot escape a pending +2 or +4 effect.

### Ordinary Wild

Playable at any time. The player chooses one of the four colours. No
penalty and no skip.

### Wild Draw Four (+4)

The player chooses a colour. The next active player automatically draws
exactly four and is skipped. There is no +4 stacking, +2 stacking,
challenge, defence or escape. This remains true even if the affected
player holds a matching card or a Wild. If +4 is the player's final
card, the player's finishing position is awarded immediately while the
effect still applies to the next active player.

### Flexible +2 stack

-   Any colour +2 stacks on any colour +2.
-   Each +2 adds two to the accumulated penalty.
-   A challenged player may: A. Play a held +2 of any colour, add two
    and pass the challenge. B. Accept the full accumulated penalty, draw
    it, keep the cards and skip the turn. C. Use Last Chance Draw: draw
    exactly one card even if they already hold a +2.
-   If the Last Chance Draw is not a +2, keep it, then draw and keep the
    full accumulated penalty and skip.
-   If it is a +2, the player chooses **PLAY** (play that drawn +2, add
    two and pass the challenge) or **KEEP** (keep it, accept and draw
    the accumulated penalty, then skip).
-   Last Chance Draw is optional, not compulsory.
-   If a player finishes by playing a +2 during the stack, their
    finishing position is awarded immediately, but the challenge
    continues to the next active player.

### Skip, Reverse and Skip Everyone

-   Skip skips the next active player in the current direction.
-   Reverse changes direction. With two active players it behaves like
    Skip.
-   Skip Everyone skips every other active player regardless of
    direction; the player who played it receives another turn as a new
    turn.
-   With two active players, Skip Everyone skips the other player and
    the same player gets another turn.

### UNO

-   A human who goes from two cards to one must declare UNO within
    approximately 2--3 seconds. The timer is hidden. If missed,
    automatically add two penalty cards.
-   CPU players automatically declare UNO when they reach one card.
-   If a player empties their hand, their finishing position is awarded
    immediately; do not delay finishing for an UNO penalty.

### Finishing

-   There is no point scoring.
-   Players are ranked in the order they empty their hands.
-   The first finisher does not end the game.
-   Finished players leave the active rotation and cannot play again.
-   If the human finishes before CPUs, the human can WATCH or LEAVE.
    WATCH continues the CPU game; LEAVE returns to the main menu.
-   All players finishing leads to a results screen.

### Empty draw pile

Keep the top discard. Shuffle all other discard cards into a new draw
pile. Preserve active colour, direction, pending +2 amount, +4 effect
and turn/skip state.

**Unresolved rule:** If a penalty is larger than all available cards in
the draw pile plus recyclable discard cards, do not invent a rule.
Preserve the engine's documented unresolved behaviour and surface the
condition safely. CPU AI must not decide this rule.

------------------------------------------------------------------------

# 4. STAGE 2 SCOPE AND NON-GOALS

## In scope

-   CPU player identification and controller routing.
-   A CPU decision service independent of Flutter widgets.
-   Easy, Medium and Hard difficulty profiles.
-   Meaningfully different strategies by difficulty.
-   CPU action selection for every legal game situation.
-   Strategic colour selection for Wild and +4.
-   Strategic +2 stack decisions, including Last Chance Draw and
    PLAY/KEEP.
-   Tactical use of Skip, Reverse and Skip Everyone.
-   Hand management and endgame awareness.
-   UNO auto-declaration.
-   CPU thinking-delay requests, separated from the rules engine.
-   Per-CPU difficulty selection.
-   Random difficulty assignment.
-   Custom difficulty probability distribution.
-   Deterministic tests and full-game simulations.
-   AI documentation and Stage 3 integration handoff.

## Out of scope

Do not implement:

-   Full final Flutter screens or game table.
-   Final card artwork or animations.
-   Online multiplayer or networking.
-   Backend or accounts.
-   Real-money mechanics, advertisements or analytics.
-   Two-sided UNO Flip mode.
-   A heavy machine-learning model or external AI service.
-   Any strategy that reads hidden opponent cards or future shuffled
    deck order.

Do not add a dependency on internet services. CPU AI must work fully
offline.

------------------------------------------------------------------------

# 5. CPU ARCHITECTURE

Design a modular AI layer that can be tested without rendering Flutter
widgets.

A suggested separation is:

``` text
lib/
├── game_engine/                 # Existing Stage 1 engine
├── cpu/
│   ├── models/
│   │   ├── cpu_difficulty.dart
│   │   ├── cpu_decision.dart
│   │   ├── cpu_context.dart
│   │   └── cpu_profile.dart
│   ├── strategy/
│   │   ├── cpu_strategy.dart
│   │   ├── easy_strategy.dart
│   │   ├── medium_strategy.dart
│   │   ├── hard_strategy.dart
│   │   ├── card_evaluator.dart
│   │   ├── colour_evaluator.dart
│   │   └── threat_evaluator.dart
│   ├── services/
│   │   ├── cpu_decision_service.dart
│   │   ├── cpu_difficulty_assignment.dart
│   │   └── cpu_thinking_policy.dart
│   └── adapters/
│       └── engine_action_adapter.dart
└── ...
```

This is a recommended logical structure, not an instruction to create
unnecessary files. Adapt to the existing Stage 1 structure and
conventions.

## 5.1 Architecture rules

1.  CPU strategy receives an immutable decision snapshot/context.
2.  CPU strategy returns a proposed decision; it does not mutate engine
    state.
3.  The engine validates and applies the chosen action.
4.  CPU code must not import Flutter widgets or depend on
    `BuildContext`.
5.  Thinking delays must be represented as policy data or an injectable
    timing decision, not `Future.delayed` inside core strategy.
6.  Use injected randomness for every stochastic decision.
7.  Tests must be able to seed or replace randomness.
8.  Do not use global random state.
9.  Avoid one enormous method containing all strategy rules.
10. Avoid duplicated strategy implementations for the same game action.
11. Make difficulty profiles explicit and inspectable.
12. Do not let difficulty alter legal actions, deck composition, turn
    order or rule outcomes.

## 5.2 Suggested public contract

Adapt this contract to Stage 1's real types. Do not force exact class
names if an equivalent clean API already exists.

``` dart
abstract interface class CpuDecisionService {
  CpuDecision decide(CpuDecisionContext context);
}

class CpuDecisionContext {
  // Current public game snapshot.
  // Acting CPU's own hand.
  // Engine-provided legal actions.
  // Public opponent hand counts and public game history.
  // Active colour, direction, current discard and pending effects.
  // Difficulty profile.
}

sealed class CpuDecision {
  // Proposed engine action plus optional metadata for diagnostics.
}
```

The final implementation must make it easy for Stage 3 to ask:

-   Which CPU is acting?
-   What is the CPU allowed to do now?
-   What decision did the CPU choose?
-   What colour did it choose for a Wild?
-   Did it choose PLAY or KEEP after a drawn +2?
-   What delay profile should the presentation layer use before showing
    the action?

Keep the engine action itself authoritative. If Stage 1 has a
`LegalAction`, `GameAction`, `PlayerAction` or equivalent type, reuse
it.

------------------------------------------------------------------------

# 6. FAIR INFORMATION BOUNDARIES

CPU players must be fair opponents. They must not cheat.

## 6.1 Information a CPU may use

A CPU may use:

-   Its own complete hand.
-   Current top discard card.
-   Current active colour.
-   Current direction.
-   Public player order and active/finished status.
-   Public opponent card counts.
-   Publicly visible cards played or drawn, if the engine exposes that
    history.
-   Public pending effects and penalty amount.
-   Publicly visible UNO/finished status.
-   Public legal-action list generated by the engine.
-   The CPU's own difficulty profile.
-   Public game history available to all players.

## 6.2 Information a CPU must never use

A CPU must never inspect or infer directly from:

-   Human or other CPU opponents' actual hand contents.
-   Future draw-pile order.
-   Hidden cards in the draw pile.
-   Random seed or shuffle sequence used by the engine.
-   Private test/debug fields.
-   Internal state not exposed to a real player.

Do not pass the full internal mutable engine object to the AI if it
contains hidden information. Construct a restricted decision context or
view model containing only permitted information.

If the engine's public snapshot currently exposes hidden information,
create a safe AI-facing projection. Do not expose private data just
because it is convenient.

## 6.3 Fairness tests

Add tests proving that:

-   Two game states identical in public information and the acting CPU's
    own hand produce the same decision distribution under the same
    random seed, even if hidden opponent hands differ.
-   Changing only the future draw-pile order does not change the CPU's
    decision.
-   CPU logic does not access opponent card lists or hidden deck state.
-   The AI cannot propose an action outside the engine-provided legal
    action set.

------------------------------------------------------------------------

# 7. DIFFICULTY SYSTEM

Implement three distinct difficulty levels: **Easy, Medium and Hard**.

Difficulty must change decision quality and strategic planning, not game
rules.

The actual strategic differences must be measurable in tests or
simulations. Merely changing a random delay or choosing a random legal
card is not a valid difficulty system.

## 7.1 Easy CPU

Personality: casual, less strategic, makes plausible but imperfect
choices.

Expected behaviour:

-   Selects only legal actions.
-   Often chooses a random legal playable card.
-   Sometimes misses a stronger tactical opportunity.
-   Uses action cards without consistently optimizing timing.
-   Chooses Wild colours with a simple heuristic or imperfect
    preference.
-   May choose a less effective +2 response.
-   Does not intentionally make illegal moves.
-   Still understands forced effects and mandatory choices.
-   Does not intentionally stall or break rules.

Easy should feel beatable, but not broken or nonsensical.

## 7.2 Medium CPU

Personality: sensible, balanced and moderately strategic.

Expected behaviour:

-   Prefers cards that leave a more flexible hand.
-   Considers colour concentration when choosing Wild colour.
-   Uses Skip/Reverse/Skip Everyone more thoughtfully.
-   Considers opponent hand counts and immediate threats.
-   Generally preserves powerful cards when there is a clear reason.
-   Handles +2 decisions with a moderate risk/reward heuristic.
-   Makes occasional suboptimal choices to retain a human-feeling level
    of uncertainty.

Medium should be a fair default opponent.

## 7.3 Hard CPU

Personality: highly strategic, tactical and consistent without cheating.

Expected behaviour:

-   Evaluates legal options using multiple strategic factors.
-   Considers immediate and near-term hand flexibility.
-   Uses public opponent hand counts to prioritize threats.
-   Times action cards to disrupt likely imminent finishers.
-   Selects Wild colours based on its hand and public context.
-   Evaluates +2 stack options using penalty size, hand size, available
    +2 cards and public threat information.
-   Uses Last Chance Draw intelligently where appropriate.
-   Understands the strategic cost of retaining or spending high-value
    action cards.
-   Avoids wasting Skip Everyone or Reverse when their tactical value is
    low, unless no better choice exists.
-   Considers endgame and finishing opportunities.
-   Does not use hidden information, future draw order or impossible
    foresight.

Hard should be challenging, not omniscient or unfair.

## 7.4 Difficulty profile design

Represent difficulty settings in a clear profile/model rather than
scattering hard-coded checks throughout the code.

Possible profile parameters include:

-   Strategic evaluation depth.
-   Randomness/noise applied to candidate scores.
-   Importance of matching colour concentration.
-   Importance of reducing hand size.
-   Importance of preserving flexible cards.
-   Threat response strength.
-   Action-card timing preference.
-   Risk tolerance during +2 challenges.
-   Last Chance Draw preference.
-   Thinking-delay range or tier.

These are design dimensions, not mandatory numeric values. Choose
sensible values, document them, and tune them through simulations.

Do not make Easy randomly choose an illegal action. All profiles must
operate on legal actions only.

------------------------------------------------------------------------

# 8. DECISION-MAKING FOR EVERY GAME SITUATION

Implement complete coverage. Do not leave a game action for Stage 3 to
decide.

## 8.1 Ordinary turn: playable cards exist

When the CPU has one or more playable cards:

-   It may choose a legal playable card.
-   If the engine permits choosing to draw despite having playable
    cards, CPU difficulty should influence whether it plays or
    voluntarily draws.
-   A voluntary draw must follow the exact Stage 1 rule: draw one, keep
    it, and end the turn. The CPU cannot then play a held or newly drawn
    card.
-   Hard should rarely draw voluntarily without a strategic reason.
-   Easy may occasionally choose to draw, but must remain within legal
    actions.
-   Medium should draw only under a limited, documented heuristic.
-   Do not create a new draw option if the engine does not expose it as
    legal.

For candidate card evaluation, consider:

-   Whether playing the card reduces the hand to zero or one.
-   Whether the card changes active colour.
-   Number of remaining cards in the acting CPU's hand.
-   Remaining cards in each colour.
-   Whether the card is an action card.
-   Whether an action can disrupt an opponent close to finishing.
-   Whether a flexible Wild is worth retaining.
-   Whether a +2 can be saved for a later stack.
-   Whether Skip Everyone grants another turn.
-   Whether Reverse has meaningful impact with current active-player
    count.
-   Whether the play preserves a strong follow-up.

## 8.2 No playable card: normal draw

The engine controls the draw procedure.

The CPU must follow the legal action/state sequence:

1.  Request or perform the engine-authorized draw action.
2.  Observe the engine result.
3.  If the newly drawn card is offered as playable, choose whether to
    play that exact drawn card or keep/end the turn.
4.  Never play a different card already in its hand after drawing.
5.  If it is not playable, keep it and end the turn.

Do not inspect the future deck. The CPU can evaluate the newly drawn
card only after the engine reveals it to that CPU.

## 8.3 Ordinary Wild colour selection

When playing an ordinary Wild, select one of Red, Green, Blue or Yellow.

Evaluate:

-   Number of cards in each colour in the CPU's own hand.
-   Strength and playability of likely follow-up cards.
-   Whether a colour contains useful action cards.
-   Public opponent hand counts and recent public play history, where
    legitimately available.
-   Whether choosing a colour can pressure an opponent who is close to
    finishing, without claiming to know their hand.
-   Current game stage and CPU hand size.

Easy: simple preference, potentially imperfect.\
Medium: choose a colour with a stronger own-hand concentration.\
Hard: combine own-hand flexibility, action potential and public threat
context.

Tie-breaking must be deterministic under injected randomness.

The colour chosen must always be one of the four valid colours.

## 8.4 Wild Draw Four (+4)

The engine enforces the mandatory draw-four-and-skip effect.

CPU must:

-   Choose a valid colour strategically.
-   Understand that +4 cannot be stacked or challenged.
-   Not offer the affected player a defence option.
-   Not try to use +2 or +4 as a response.
-   If +4 is the CPU's final card, allow the engine to award its
    finishing position immediately while the effect continues.

## 8.5 Pending +2 stack

This is a critical part of UNO X. Implement and test all branches.

When the CPU faces a pending +2 challenge, it must choose only from
actions currently permitted by the engine:

A. Play a held +2 of any colour.\
B. Accept the accumulated penalty.\
C. Optional Last Chance Draw, even if the CPU already has a +2.

If Last Chance Draw reveals a +2, the CPU must choose explicitly
between:

-   **PLAY:** play that drawn +2, add two to the accumulated penalty and
    pass the challenge.
-   **KEEP:** keep the drawn +2, accept the existing accumulated
    penalty, draw and keep all penalty cards, and skip.

The AI must not automatically play every drawn +2. PLAY versus KEEP must
be a genuine strategic decision.

Factors to consider:

-   Current accumulated penalty.
-   CPU hand size.
-   Number of +2 cards already held.
-   Whether playing a held +2 leaves the CPU with one or zero cards.
-   Whether Last Chance Draw has strategic value.
-   Risk of increasing the stack for the next player.
-   Number of active players.
-   Public opponent hand counts.
-   Whether the CPU is close to finishing.
-   Whether accepting the penalty is less costly than continuing the
    stack.

Easy: use a simple heuristic and sometimes choose a suboptimal but legal
option.\
Medium: compare penalty cost and hand flexibility.\
Hard: evaluate the stack continuation, endgame value, and tactical
consequences.

Never use hidden opponent hands to decide whether to stack.

If the engine represents the Last Chance Draw as a sequence of separate
legal actions and pending decisions, follow that exact sequence. Do not
collapse it into a fake single action.

## 8.6 Skip

When multiple legal options exist, assess whether skipping the next
player is valuable.

Public threat indicators include:

-   Next player has one card.
-   Next player has two cards.
-   Next player is the human or another CPU.
-   Number of active players remaining.

Do not assume a player with one card will necessarily win; treat it as a
threat signal.

## 8.7 Reverse

Evaluate the current direction and active-player order.

-   With two active players, Reverse behaves as Skip according to the
    engine.
-   With more than two active players, consider which player becomes
    next after direction changes.
-   Prioritize preventing a likely immediate finisher when the action
    meaningfully changes who gets the next turn.
-   Never calculate turn order independently if the engine provides the
    legal action or resulting state.

## 8.8 Skip Everyone

Skip Everyone skips every other active player and grants the acting
player another turn as a new turn.

CPU should understand its high tactical value, particularly when:

-   Several active opponents have low hand counts.
-   The CPU can use the extra turn to play another card.
-   The CPU can finish on the follow-up turn.
-   The game is in a late stage.

Do not assume the same action sequence if the engine's active-player
list has changed due to finishers. Use engine-provided state.

## 8.9 UNO declaration

CPU must automatically declare UNO when its hand reaches one card after
a play.

-   No visible countdown for CPU.
-   No chance-based failure.
-   No +2 penalty for a CPU forgetting.
-   Do not delay finishing if its hand reaches zero.

If the engine requires an explicit declaration action/event, invoke it
through the supported API immediately and test it.

## 8.10 Finishing

When CPU hand becomes empty:

-   Engine awards its finishing position immediately.
-   CPU must be marked finished and removed from active rotation by the
    engine.
-   CPU must not take further turns.
-   Any pending effect from its final card must continue according to
    the rules.
-   The AI must not assume the entire game ends after the first
    finisher.

If all CPUs finish while the human is still active, the engine/UI
lifecycle must remain correct. Do not add UI behaviour in this stage.

------------------------------------------------------------------------

# 9. CPU DIFFICULTY ASSIGNMENT AND CONFIGURATION

The user wants difficulty to be independently selectable for each CPU,
as well as randomized difficulty assignment.

Difficulty must remain hidden from the human during gameplay. Do not
display labels such as Easy, Medium or Hard over player seats, cards,
avatars or turn indicators during a match. The setup screen may show the
selected difficulty before the game starts.

## 9.1 Per-CPU selection

Support configuration such as:

-   CPU 1: Easy
-   CPU 2: Hard
-   CPU 3: Medium

Each CPU has its own independent difficulty profile.

Do not assume all CPU opponents share one difficulty.

## 9.2 Balanced random assignment

Provide a random assignment mode where each CPU independently receives a
difficulty with approximately equal probability:

-   Easy: 33.33%
-   Medium: 33.33%
-   Hard: 33.34%

This is independent random selection. Do **not** enforce a quota or
group balance.

Examples of valid outcomes for three CPUs include:

-   Easy / Easy / Easy
-   Hard / Hard / Hard
-   Easy / Medium / Hard
-   Medium / Medium / Hard

All are valid outcomes.

## 9.3 Custom probability distribution

Support a user-configurable distribution such as:

-   Easy: 25%
-   Medium: 15%
-   Hard: 60%

Requirements:

-   Values must be non-negative.
-   Total must equal 100% (allow only a clearly documented tiny
    floating-point tolerance if percentages use floating point).
-   Invalid distributions must be rejected or normalized only if the
    product specification explicitly permits normalization. Prefer
    validation and a clear error.
-   Random assignment must be independent for each CPU.
-   A custom distribution applies separately to each CPU.
-   Use injected randomness so tests can verify boundaries and
    distributions.
-   Do not silently alter a user's entered percentages.

Keep this configuration model ready for Stage 3 setup UI. Stage 2 need
not build that UI.

## 9.4 Explicit assignment modes

Use a clear model, such as:

-   Manual per-CPU difficulty.
-   Balanced random.
-   Custom probability distribution.

If Stage 1 already has a setup/configuration model, extend it
compatibly.

## 9.5 Re-randomization

Every fresh game created from setup must receive fresh random CPU
assignments when random mode is selected, unless the user explicitly
locks or reuses assignments through a supported setting.

A Play Again flow will return to setup with previous settings
preselected but create a fresh game and fresh random CPU assignments.
Record this requirement for Stage 3.

Do not rerandomize difficulty during an active game.

------------------------------------------------------------------------

# 10. THINKING DELAYS AND PRESENTATION SEPARATION

The CPU should not feel instantaneous, but delay is a presentation
concern, not a game-rule concern.

Implement a policy that returns a suggested thinking-delay category or
duration range based on:

-   Difficulty.
-   Decision complexity.
-   Whether a simple forced action is occurring.
-   Whether the CPU is choosing a card, colour or +2 response.

Requirements:

-   Easy, Medium and Hard may have subtly different thinking patterns.
-   Hard must not always be slower merely because it is stronger.
-   Forced actions should generally be quicker than strategic choices.
-   No delay should change game state or legality.
-   Core strategy must not call `Future.delayed`.
-   Stage 3 presentation code will decide how to animate and wait.
-   Provide injectable timing/randomness so tests do not wait in real
    time.
-   Spectator speed controls (1×, 2×, 3×, 4×) belong to Stage 3
    presentation. The AI must expose delay metadata in a way the
    presentation layer can scale without changing decisions or rules.

Do not make the AI depend on Flutter animation duration classes.

------------------------------------------------------------------------

# 11. STRATEGY MODEL AND EVALUATION

Use an understandable and testable strategy approach.

A weighted candidate evaluation is acceptable, as is a clear rule-based
decision tree or a hybrid. Choose based on the existing engine and keep
the result maintainable.

## 11.1 Candidate evaluation

For each legal candidate, evaluate relevant factors such as:

-   Immediate hand-size reduction.
-   Finishing now.
-   Reaching one card and triggering UNO.
-   Remaining colour distribution.
-   Number/action-card follow-up opportunities.
-   Wild flexibility value.
-   +2 stack potential.
-   Skip/Reverse/Skip Everyone tactical value.
-   Opponent threat level based only on public card counts.
-   Number of active players.
-   Current direction and next active player.
-   Endgame urgency.
-   Strategic cost of voluntarily drawing.

Do not use a complicated numerical model without documenting the meaning
and scale of each factor.

## 11.2 Avoid obvious bad behaviour

Examples of behaviours the AI should avoid at Medium/Hard:

-   Choosing a Wild colour absent from its hand when another colour has
    several useful follow-ups, without a tactical reason.
-   Playing a Wild while a strong ordinary play is available and
    preserving Wild has clear value.
-   Wasting Skip Everyone when no opponent is active or the engine does
    not allow it.
-   Accepting a small +2 penalty despite holding a +2 and having a
    strong strategic reason to continue, unless the evaluation supports
    accepting.
-   Choosing a colour that strands most of its own hand without reason.
-   Drawing voluntarily when a clear immediate finish is available.
-   Attempting to play after a voluntary draw.
-   Trying to defend against +4.
-   Forgetting to declare UNO.

These are strategic expectations, not hard-coded absolute prohibitions
unless the engine rules require them.

## 11.3 Human-like imperfection

Do not make all CPUs behave identically.

-   Difficulty profiles should produce recognizable differences.
-   Easy can be inconsistent.
-   Medium should be sensible.
-   Hard should be stronger and more consistent.
-   Injected randomness may break ties or introduce controlled
    variation.
-   Avoid repetitive deterministic patterns where multiple choices have
    equal value.
-   Do not use random mistakes that make the CPU violate rules.

------------------------------------------------------------------------

# 12. TESTING REQUIREMENTS

Tests are mandatory. A strategy system that compiles but has not been
tested in real game states is not complete.

Use the existing project test conventions and deterministic random
injection.

## 12.1 Decision legality tests

For every difficulty:

-   Every returned decision corresponds to an engine-provided legal
    action.
-   No illegal card can be played.
-   No CPU action can bypass pending penalties.
-   No action can be proposed for a finished player.
-   Every colour selection is valid.
-   No decision mutates the input state.

## 12.2 Normal turn tests

Test:

-   One playable card.
-   Multiple playable cards.
-   Voluntary draw when legal.
-   No playable cards.
-   Newly drawn playable card.
-   Newly drawn unplayable card.
-   CPU chooses to play only the newly drawn card after a
    no-playable-card draw.
-   CPU keeps the newly drawn card and ends.
-   CPU does not play a held card after voluntary draw.
-   No second play in one turn.

## 12.3 Wild and colour tests

Test:

-   All four valid colour choices.
-   Colour concentration preference.
-   Colour tie-breaking with fixed random seed.
-   Ordinary Wild selection.
-   +4 colour selection.
-   No hidden opponent hand access.
-   No future draw-pile access.

## 12.4 +2 stack tests

Test all branches:

-   Held +2 available.
-   No held +2.
-   Accept accumulated penalty.
-   Last Chance Draw when already holding a +2.
-   Last Chance Draw when no +2 is held.
-   Drawn card is not +2.
-   Drawn card is +2 and CPU chooses PLAY.
-   Drawn card is +2 and CPU chooses KEEP.
-   Stack continues across multiple CPUs.
-   CPU reaches one card.
-   CPU finishes with a +2.
-   CPU chooses based on penalty size and difficulty.
-   No illegal response to +4.

## 12.5 Action-card tactical tests

Test:

-   Skip when next player has one card.
-   Skip when next player has many cards.
-   Reverse with two active players.
-   Reverse with three or four active players.
-   Skip Everyone with multiple opponents.
-   Skip Everyone with two active players.
-   Skip Everyone when one or more players are already finished.
-   Follow-up turn after Skip Everyone.
-   Direction change and active-player order are taken from the engine.

## 12.6 Difficulty differentiation tests

Do not only test that enum values differ.

Use fixed, controlled scenarios where one profile should systematically
make a different decision from another. Examples:

-   Easy may select a random legal card while Hard chooses the card
    preserving the best follow-up.
-   Medium/Hard should prefer a useful colour with strong own-hand
    concentration.
-   Hard should respond more strongly to a public one-card opponent
    threat.
-   Hard should make a more informed +2 decision than Easy.

Use statistical tests only with broad tolerances and enough iterations.
Avoid flaky assertions tied to one random run.

## 12.7 Assignment tests

Test:

-   Manual assignment per CPU.
-   Balanced random assignment.
-   Custom probability assignment.
-   Custom distribution validation.
-   Negative values rejected.
-   Values over 100 rejected.
-   Total below or above 100 rejected.
-   Boundary random values.
-   Independent assignment per CPU.
-   All CPUs may legitimately receive the same difficulty.
-   Seeded reproducibility.
-   New game rerandomization.
-   No rerandomization during active game.

For distribution tests, use a sufficiently large sample and a
statistically sensible tolerance. Do not assert exact counts for random
sampling.

## 12.8 Full-game simulations

Run automated CPU-vs-CPU simulations using the real Stage 1 engine. The
simulation harness may create CPU-controlled players for all seats even
though the product's user-facing mode is one human plus CPUs.

Run multiple seeds and a reasonable number of games per difficulty
configuration. Keep simulations fast and deterministic.

Record at least:

-   Number of games completed.
-   Games that reached a terminal state.
-   Average turns per game.
-   Average cards drawn per player, if measurable.
-   Finishing-position distribution.
-   Invalid CPU decisions.
-   Engine exceptions.
-   Stalled games or turn loops.
-   Maximum turn guard reached.
-   Difficulty matchup results.

A simulation must have a maximum-turn or maximum-action guard. If the
guard is reached, record a failed/stalled simulation; do not mark it as
a normal completion.

Run and report:

1.  Easy-only CPU games.
2.  Medium-only CPU games.
3.  Hard-only CPU games.
4.  Mixed-difficulty games.
5.  Games with two players.
6.  Games with three players.
7.  Games with four players.
8.  Stress cases involving repeated +2 stacks and Skip Everyone, if test
    fixtures can create them.

Do not claim Hard is stronger based only on one match. Use multiple
seeds and explain limitations of win-rate comparisons.

## 12.9 Regression tests

All Stage 1 game-engine tests must continue passing. Add regression
tests for any engine integration changes.

------------------------------------------------------------------------

# 13. SIMULATION-BASED TUNING

Use simulation outcomes to find obvious strategy defects and tune the
profiles.

Do not optimize solely for win rate. A CPU that wins by making
repetitive, unnatural or excessively slow decisions is not necessarily
good.

Review:

-   Does Easy make visibly weaker but still reasonable choices?
-   Does Medium feel balanced?
-   Does Hard use action cards and colour selection intelligently?
-   Are difficulty differences large enough to notice?
-   Does one strategy exploit a bug in the engine?
-   Do CPUs become trapped in repeated loops?
-   Does one profile make an action almost never or always?
-   Are random assignments behaving independently?
-   Does +2 strategy behave sensibly across different penalty sizes?

Document the initial parameters, tuning changes and final parameters.
Avoid overfitting to a tiny sample.

------------------------------------------------------------------------

# 14. OBSERVABILITY AND DEBUGGING

Provide a development-only way to inspect CPU reasoning without exposing
it during normal gameplay.

For example, a structured decision trace may include:

-   Acting CPU identifier.
-   Difficulty profile identifier.
-   Available legal action categories.
-   Selected action.
-   Candidate scores or rule rationale.
-   Chosen Wild colour.
-   +2 decision branch.
-   Public threat signals used.
-   Suggested thinking-delay metadata.
-   Random seed or deterministic test identifier where appropriate.

Requirements:

-   Do not expose private opponent cards in logs.
-   Do not log future draw-pile order.
-   Do not show difficulty or AI reasoning to the human during gameplay.
-   Keep diagnostics out of the release UI.
-   Avoid logging sensitive or excessive data.
-   Make debug tracing optional and easy to disable.

The AI should be explainable enough to debug. Do not require a large
external model.

------------------------------------------------------------------------

# 15. INTEGRATION CONTRACT FOR STAGE 3

Stage 3 will build the complete UI/UX and connect it to the engine and
CPU system.

Provide a stable integration API or adapter that allows the presentation
layer to:

1.  Identify whether the current player is human or CPU.
2.  Obtain the current game snapshot.
3.  Determine when a CPU decision is required.
4.  Request a CPU decision without directly accessing internal engine
    state.
5.  Receive the proposed action and optional decision metadata.
6.  Apply the action through the game engine.
7.  Handle multi-step decisions such as:
    -   Normal draw followed by choice to play/keep the drawn card.
    -   Wild colour selection.
    -   +2 challenge response.
    -   Last Chance Draw followed by PLAY/KEEP.
8.  Receive engine events and updated state after each action.
9.  Request an appropriate thinking delay from the presentation-facing
    policy.
10. Continue CPU turns until a human turn, pause, spectator decision or
    game end is reached.

Important:

-   The AI must not create a second game state.
-   The UI must not decide CPU actions.
-   The engine must validate every action.
-   A CPU turn may involve more than one engine interaction if the rules
    require a follow-up choice.
-   The presentation layer controls when actions are visually shown and
    animated.
-   The spectator speed setting must scale presentation timing only, not
    alter AI decisions.

Document the exact integration sequence with a small, accurate example
based on the actual implemented APIs. Do not write pseudocode that
assumes nonexistent classes.

------------------------------------------------------------------------

# 16. CODE QUALITY AND IMPLEMENTATION PROCESS

Work in this order:

### Step 1 --- Audit

-   Inspect Stage 1.
-   Run baseline tests and analyzer.
-   Identify missing engine hooks.
-   Record findings.

### Step 2 --- Design

-   Define the restricted CPU decision context.
-   Define the decision result model.
-   Define difficulty profiles.
-   Define randomness injection.
-   Define thinking-delay metadata.
-   Document the architecture before implementation.

### Step 3 --- Implement core AI contract

-   Add CPU player/controller identification if missing.
-   Add legal-action-based decision contract.
-   Add adapter to Stage 1 engine.
-   Add deterministic test doubles.

### Step 4 --- Implement difficulty profiles

-   Implement Easy.
-   Implement Medium.
-   Implement Hard.
-   Keep all legal action generation in the engine.

### Step 5 --- Implement every decision branch

-   Normal turns.
-   Draw choices.
-   Wild colour choice.
-   +4 colour choice.
-   +2 stack decisions.
-   Last Chance Draw PLAY/KEEP.
-   Skip/Reverse/Skip Everyone.
-   UNO.
-   Finishing and continuation.

### Step 6 --- Implement difficulty assignment

-   Manual per-CPU.
-   Balanced random.
-   Custom probability distribution.
-   Validation and reproducible randomness.

### Step 7 --- Add timing policy and diagnostics

-   No real waiting in the strategy layer.
-   Optional structured decision traces.
-   No hidden information in traces.

### Step 8 --- Test and simulate

-   Unit tests.
-   Fairness tests.
-   Assignment tests.
-   Difficulty differentiation tests.
-   Full-game simulations.
-   Stage 1 regression suite.

### Step 9 --- Tune and document

-   Fix observed defects.
-   Record final strategy parameters.
-   Update all continuity documents.
-   Prepare Stage 3 handoff.

Do not stop after creating models or interfaces. The complete CPU
decision system must be implemented and tested.

------------------------------------------------------------------------

# 17. STAGE 2 ACCEPTANCE CRITERIA

Stage 2 is complete only when all applicable criteria below are met.

## Architecture

-   [ ] Existing Stage 1 architecture inspected and preserved.
-   [ ] CPU AI is separate from Flutter presentation.
-   [ ] Engine remains the only authority for rules and legal actions.
-   [ ] CPU decisions use a restricted, immutable information context.
-   [ ] Randomness is injectable and deterministic in tests.
-   [ ] Thinking delay is separate from strategy and game rules.

## Strategy

-   [ ] Easy, Medium and Hard are implemented.
-   [ ] Profiles have meaningful and documented differences.
-   [ ] Every game action and pending decision has CPU coverage.
-   [ ] Wild and +4 colour choices are strategic and valid.
-   [ ] Flexible +2 stack has all three response paths.
-   [ ] Last Chance Draw supports both PLAY and KEEP when a +2 is drawn.
-   [ ] Skip, Reverse and Skip Everyone use public tactical context.
-   [ ] CPU automatically declares UNO.
-   [ ] CPU finishing and pending-effect continuation work correctly.
-   [ ] No CPU uses hidden opponent hands or future deck order.

## Difficulty assignment

-   [ ] Manual per-CPU difficulty works.
-   [ ] Balanced independent random assignment works.
-   [ ] Custom probability distribution works and validates input.
-   [ ] All CPUs may receive the same difficulty.
-   [ ] New random game assignment is reproducible in tests and fresh in
    normal play.

## Verification

-   [ ] Every CPU decision is legal.
-   [ ] All new unit tests pass.
-   [ ] All Stage 1 regression tests pass.
-   [ ] Analyzer has no new unexplained errors.
-   [ ] Simulations complete without unexplained stalls or invalid
    actions.
-   [ ] Simulation results are recorded honestly.
-   [ ] No external network dependency was introduced.

## Documentation and handoff

-   [ ] `CPU_AI_SPECIFICATION.md` is complete.
-   [ ] `PROJECT_STATUS.md` is updated.
-   [ ] `TECHNICAL_ARCHITECTURE.md` is updated.
-   [ ] `DEVELOPMENT_ROADMAP.md` is updated.
-   [ ] `STAGE_02_REPORT.md` is complete.
-   [ ] Stage 3 integration API and example are documented.
-   [ ] Unresolved decisions remain clearly marked.

If a criterion cannot be completed, do not falsely mark Stage 2
complete. Explain the blocker, its impact and the exact next action.

------------------------------------------------------------------------

# 18. STAGE 2 COMPLETION REPORT AND STAGE 3 HANDOFF

At the end, create `docs/phase_reports/STAGE_02_REPORT.md` with these
sections:

### A. Executive summary

What was implemented and what remains incomplete.

### B. Stage 1 baseline

Actual test/analyzer results before Stage 2 changes.

### C. AI architecture

Modules, responsibilities, data flow and dependency boundaries.

### D. Difficulty profiles

Explain exactly how Easy, Medium and Hard differ. Include actual profile
parameters or heuristics.

### E. Decision coverage

List every supported game situation and how the CPU responds.

### F. Fairness

Describe the information available to CPUs and evidence that hidden
information is not accessed.

### G. Difficulty assignment

Explain manual, balanced random and custom probability modes.

### H. Verification evidence

Include commands actually run, test counts, failures, simulation
seeds/counts and results.

### I. File map and API

List important files and exact public types/methods that Stage 3 must
call.

### J. Known limitations and unresolved decisions

Do not conceal incomplete work.

### K. Stage 3 handoff instructions

Give a practical, ordered guide for a new Antigravity conversation to
implement the UI/UX and integrate the actual engine and CPU APIs.

Also update `docs/PROJECT_STATUS.md` so that a new conversation can
continue without reading this chat.

------------------------------------------------------------------------

# 19. FINAL INSTRUCTIONS

-   Work inside the existing UNO X workspace.
-   Inspect before modifying.
-   Preserve working Stage 1 code.
-   Follow the finalized custom rules exactly.
-   Never invent unresolved rules.
-   Never let the CPU cheat.
-   Never let CPU strategy mutate game state.
-   Never let UI code own game rules or AI decisions.
-   Keep the app completely offline.
-   Do not start Stage 3 UI implementation in this stage.
-   Run actual tests and simulations.
-   Report honestly what works and what does not.
-   Leave the repository in a clean, understandable and documented
    state.

**The objective is not merely to make CPU players take turns. The
objective is to create three believable levels of opponents---Easy,
Medium and Hard---that understand UNO X's custom rules, make
strategically different decisions, behave fairly, and integrate cleanly
with the next stage.**

# PROMPT END

------------------------------------------------------------------------

# Stage 2 user checklist

Before moving to Stage 3, verify that:

-   [ ] Stage 1 engine tests still pass.
-   [ ] CPU can complete full games without invalid actions.
-   [ ] Easy, Medium and Hard behave differently in tested scenarios.
-   [ ] CPU decisions never rely on hidden opponent cards or future deck
    order.
-   [ ] Every +2 challenge path works, including Last Chance Draw and
    PLAY/KEEP.
-   [ ] CPU automatically declares UNO.
-   [ ] Manual and random difficulty assignment work.
-   [ ] Custom probability distribution validates correctly.
-   [ ] CPU thinking delays are separate from game logic.
-   [ ] `docs/PROJECT_STATUS.md` and `STAGE_02_REPORT.md` are accurate.
-   [ ] Stage 3 can integrate using documented real APIs.

# Important unresolved decisions

Stage 2 must preserve, not invent, unresolved game rules documented by
Stage 1. In particular:

1.  The first-player selection rule remains unresolved unless the user
    has explicitly finalized it since Stage 1.
2.  Behaviour when a penalty exceeds all available draw and recyclable
    cards remains unresolved.
3.  Any other item marked unresolved in `docs/GAME_RULES.md` remains
    unresolved.

The CPU must follow the engine's explicit behaviour for unresolved cases
and must not create its own interpretation.
