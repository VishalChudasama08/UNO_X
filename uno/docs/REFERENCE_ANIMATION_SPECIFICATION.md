# Reference Animation Specification

Primary source: `uno_web/uno_vertical/js/game.js` (`TweenMax` calls & `gameSettings`).
Secondary source: `uno_web/uno_vertical/uno/js/main.js` (`CAnimation`, `CCard`, `CHandDisplayer`, `CUnoController`).

---

## 1. Primary Timing Constants (`gameSettings`)

| Constant | Value | Usage |
|---|---|---|
| `cardMoveSpeed` | `0.2s` (`200ms`) | Repositioning hand cards, moving played card to discard, moving draw pile top card |
| `cardDealSpeed` | `0.2s` (`200ms`) | Dealing each initial card (`7 × N` cards sequentially) & drawing a card from draw pile |
| `cardFlipSpeed` | `0.2s` (`200ms`) | Half-flip duration (`scaleX: 1 -> 0` in `0.2s`, then `0 -> 1` in `0.2s` = `400ms` total) |
| `aiThinkSpeed` | `1.5s` (`1500ms`) | CPU pre-move delay, CPU target aim delay, and `0.2s` follow-up play after draw |
| `lastCardCallTimer` | `1.0s` (`1000ms`) | Wait window after human plays down to 1 card |

---

## 2. Primary Motion & Effect Sequences (`uno_vertical`)

### 2.1 Page Transitions (`goPage`)
- Incoming page container fades in: `alpha: 0 -> 1` over `0.5s` (`500ms`).

### 2.2 Card Dealing & Reshuffle
- `preparePlayers()` waits `0.5s` before starting deal.
- Cards deal **one-by-one sequentially** (`dealPlayerCard()`): each card tweens from center `(0, 0)` to its seat `(oriX, oriY)` with target seat rotation (`0°`, `180°`, `+90°`, `-90°`) over `0.2s`.
- On deal arrival (`dealPlayerCardComplete`): if human seat, calls `flipCard()` (`0.2s` back collapse + `0.2s` face expand) while simultaneously repositioning that seat's hand (`positionPlayerCards`), then immediately triggers the next card deal.
- Once all `7 × N` cards are dealt, `showDrawCard(true)` slides the remaining draw pile left (`x: -50`) and moves the first discard card right (`x: +50`) while flipping it face-up.
- **Round reset (`toggleRoundScore`):** Flips all face-up cards face-down (`0.4s`) and tweens all cards back to `(0, 0, rotation: 0)` in `0.2s`.

### 2.3 Card Flipping (`flipCard` / `flipCardCover`)
- 2-phase horizontal scale (`scaleX`) flip:
  - Phase 1 (`0..200ms`): outgoing face (and shadow) `scaleX: 1 -> 0`.
  - Phase 2 (`200..400ms`): incoming face (and shadow) `scaleX: 0 -> 1`.

### 2.4 Card Highlight & Blink (`animateBlink`)
- Playable hand cards, selectable draw pile top card, and active player's name blink continuously: `alpha: 0.5 <-> 1.0` with `0.3s` per half-cycle (`600ms` full pulse).
- Target aim icons (`buttonAim`) also use `animateBlink` (`0.5 <-> 1.0`, `300ms`).
- Round-winner score row blinks `alpha: 0.6 <-> 1.0` (`300ms` each way).

### 2.5 Player Focus & Badge Pop (`animatePlayerFocus` / `animateFocus`)
- **Active Turn (`animatePlayerFocus`):** After `0.5s` delay, player stats bar scales `1.0 -> 1.3` (`0.2s`, `Sine.easeIn`) then `1.3 -> 1.0` (`0.2s`, `Sine.easeOut`).
- **UNO Called / Eliminated / Frozen (`animateFocus`):** Immediate `1.0 -> 1.3` (`0.2s`) -> `1.3 -> 1.0` (`0.2s`).
- **Target Lock-On (`toggleTargetIcon`):** Target reticle starts at `alpha: 0, scale: 3.0` and slams in to `alpha: 1, scale: 1.0` over `0.5s`.

### 2.6 Active Color Wheel & Wild Auto-Picker
- **Color Change (`getMatchDetail`):** `itemColors` pops `scale: 0.7 -> 1.0` (`0.2s`) -> `1.0 -> 0.7` (`0.2s`).
- **CPU Wild Roulette (`loopAutoColors`):** Cycles through the 4 color tiles (`0, 1, 2, 3`), highlighting one tile brightly while dimming the other 3 (`frames 4..7`) every `0.1s` for `3` full rounds (`roundMax = 2`), stops on CPU's chosen color, pauses `1.0s`, then closes picker.

### 2.7 Turn Direction Arrows (`toggleArrowTurn`)
- **Clockwise (`!reverse`):** `itemArrowL` appears at `rotation: -90°` and rotates to `0°` over `0.5s`.
- **Counter-clockwise (`reverse`):** `itemArrowR` (horizontally mirrored) appears at `rotation: 180°` and rotates to `90°` over `0.5s`.

### 2.8 Status Banner & Guide Pill
- **Status Banner (`showGameStatus`):**
  - Fades in `0 -> 1` over `0.5s` after `delayStart` (`0.5s` for actions/penalty, `1.0s` for round win), holds `delayMessage` (`1.0s`), fades out `1 -> 0` over `0.5s`.
  - Action lock holds `2.5s` (`2.0s` for penalty, `3.0s` for round win) before proceeding.
- **Guide Pill (`showGameGuide`):** Fades `alpha` `0 <-> 1` over `0.5s`.

### 2.9 Score Roll-Ups & Round Summary
- **Add 50 / In-game score / Result score:** `tweenScore` interpolates linearly over `0.5s` (`1.0s` delay on round summary panel).
- **Round Score Panel:** Fades in `0.5s`, remains visible `4.0s`, fades out `0.5s`.

---

## 3. Secondary Reference Animation Enhancements (`uno_vertical/uno/`)

The secondary landscape reference includes sprite-sheet center-table effects (`CAnimation` in `uno_vertical/uno/js/main.js:133-143`):
- `draw_2.png` (14-frame burst + reverse), `draw_4.png` (14-frame burst + reverse), `stop_turn.png` (pulse scale `2.0 <-> 1.6`), `change_clockwise.png` (360° spin), `change_color.png` (17-frame color swirl), `shuffle_anim.png` (18-frame deck riffle), `cloud.png` ("UNO!" comic bubble bounce-out), `finger.png` (5s idle draw hint).

**Fidelity Rule:** The primary `uno_vertical` game does **not** render those Codethislab sprite sheets; it uses its own `statusContainer` (`item_status` + `icon_*.png`), `item_arrow`, `item_skip`, `item_colors`, and `button_called`. Therefore, Flutter will faithfully implement every `uno_vertical` animation timing, curve, and asset behavior first, and only use secondary motion polish (e.g., subtle easing / spring curves) where consistent with `uno_vertical`.
