# QA Test Plan

## 1. Automated Unit Tests (`test/engine/` & `test/cpu/`)
- **Deck Construction:**
  - `CLASSIC` mode produces exactly `108` cards (`4` colors × (`19` numbers + `6` colored actions + `2` wilds)).
  - `SPECIAL` mode produces exactly `115` cards (`108` + `7` unique special wilds).
  - Point values: `0–9` -> face value, `draw2`/`reverse`/`skip` -> `20`, `wild`/`wilddraw4`/`specials` -> `50`.
- **Opening Discard Rules:**
  - `wilddraw4` and all `7` specials are rejected as first discard card and re-drawn until a valid starter appears.
  - Opening `skip`, `reverse`, `draw2`, and `wild` apply their opening effects accurately (`match.count == 0`).
- **Matching Rules:**
  - Colored number matches color or value (`0` matches `0` cleanly).
  - Colored action matches color or action type.
  - `wild`, `wilddraw4`, and all `7` specials match regardless of current color/value (even if player holds matching color).
- **Turn Progression & Classic Effects:**
  - `skip` skips next active player; `draw2` deals 2 cards to next active player and forfeits their turn.
  - `reverse` acts as Skip in 2-player / 2-active-player rounds, and reverses direction (`reverseCount = 2`) in 3–4 player rounds.
  - `wild` / `wilddraw4` update `match.color` and reset `match.value = 0`; `wilddraw4` forces next player to draw 4 and skip.
- **Draw & Reshuffle:**
  - Drawing when no legal card exists allows playing the drawn card if legal; otherwise advances turn.
  - Exhausting draw pile (`<= 1` card left) recycles `discard[0 .. length - 3]` into draw pile and shuffles.
- **Special Mode Cards:**
  - `truesight`: reveals target opponent's hand temporarily and restores hidden state.
  - `oneforme`: caster draws 1 card and loses turn.
  - `devildeal`: queues `reverse` -> `skip` -> `draw2` in exact order.
  - `charity`: transfers 2 cards (or remaining hand if 1 card left) to chosen opponent; caster wins immediately if hand reaches 0.
  - `targeteddraw2`: jumps turn to chosen opponent, deals 2 cards, and lets opponent play (`continuePlay = true`).
  - `eliminatedplayer`: marks opponent inactive, skips them in future turns, triggers `"NO MORE PLAYERS"` win if `activePlayers == 1`.
  - `frozencolor`: picks color, skips next player, locks color indicator until turn returns to caster.
- **UNO Call & Scoring:**
  - CPU calls UNO automatically at 1 card; Human UNO button works only at 1 card.
  - Round winner receives sum of all opponents' (including eliminated players') hand points.
  - Match ends when any player reaches `goalPoint` (`100..500`).
- **CPU AI:**
  - Selects only legal cards; draws when none legal; picks color from hand (with safe fallback on wild-only hands); targets active opponent with fewest cards.

## 2. Widget & Integration Tests (`test/presentation/` & `test/services/`)
- Main menu -> Options (2/3/4 players, 100..500 points, Classic/Special) -> Theme preview -> Tutorial (1..15 bounds) -> Game navigation.
- Input locking prevents tapping cards during AI turn, dealing, or animation locks.
- `AudioService` triggers expected sound IDs on play/deal/flip/action/color/win and respects mute toggles.
- `SettingsStore` persists sound/music toggles and volumes across restarts.

## 3. Physical Android Phone Verification (`VG45XKGMSKXSZTDI`)
- Launch cold start (`UNO` launcher icon & name), verify offline operation (Wi-Fi/data off).
- Screenshot comparison against `uno_vertical` across:
  1. Main Menu
  2. Options Page 1 & Page 2
  3. Tutorial Page
  4. Active 4-Player Portrait Table
  5. Wild Color Picker
  6. Special Target Selection & Action Banner
  7. Round Score Panel
  8. Game Over Screen
- Play full matches to `100` pts in both `CLASSIC` and `SPECIAL` modes (`2`, `3`, and `4` players).
- Verify background/foreground audio pause & resume, zero UI overflow, smooth 60fps card dealing/flipping, and no memory leaks.
