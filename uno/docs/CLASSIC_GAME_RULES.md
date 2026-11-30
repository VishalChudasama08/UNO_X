# Game Rules Specification (CLASSIC & SPECIAL Modes)

Authoritative source: `uno_web/uno_vertical/js/game.js` (`cards_arr`, `gameSettings`, `buildCards`, `checkMatchCard`, `checkDiscardCard`, `tryAIMove`, `checkRoundEnd`, `nextPlayerTurn`, `toggleRoundScore`).
Secondary comparison: `uno_web/uno_vertical/uno/js/main.js` & `CLang.js`.

---

## 1. Match Configuration (`gameSettings` & `gameData.fourcolors`)

- **Players:** `2`, `3`, or `4` (Seat `0` = Human `PLAYER 1`; Seats `1..N-1` = CPU `PLAYER 2..4`).
- **Goal Score Options:** `[100, 200, 300, 400, 500]` points (`default: 100`).
- **Modes:** `CLASSIC` (`special = false`) and `SPECIAL` (`special = true`).
- **Initial Hand Size:** `7` cards per player (`gameSettings.playerCards = 7`).

---

## 2. Deck Construction (`buildCards()`)

### 2.1 Classic Deck (`108` cards)
For each of the 4 colors (`red`, `blue`, `yellow`, `green`):
- **Numbers (`19` per color = `76` total):** `[0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9]` — point value = face number (`0–9`).
- **Colored Actions (`2 × 3 = 6` per color = `24` total):** `draw2`, `reverse`, `skip` — point value = `20`.
- **Wilds (`2` per color loop = `8` total):** `4 × wild`, `4 × wilddraw4` — point value = `50`.

### 2.2 Special Mode Additions (`+7` cards = `115` cards total)
When `gameData.fourcolors.special == true`, 1 copy of each of the 7 special wild cards (`point = 50`, `cardColor = ''`) is added:
1. `truesight` — *"REVEAL PLAYER CARDS"*
2. `oneforme` — *"DRAW 1 CARD"*
3. `devildeal` — *"REVERSE, SKIP AND DRAW 2 CARDS"*
4. `charity` — *"HADN 2 CARDS TO TARGETED PLAYER"* (display string in `cards_arr` — keep or display cleanly as `"HAND 2 CARDS TO TARGETED PLAYER"`? Keep faithful UI display and document original typo)
5. `targeteddraw2` — *"DRAW 2 CARDS TO TARGETED PLAYER"*
6. `eliminatedplayer` — *"ELIMINATE PLAYER"*
7. `frozencolor` — *"FROZEN COLOR FOR A TURN"*

---

## 3. Dealing & First Discard Card

1. Deck is shuffled (`shuffle(gameData.cards)`).
2. Round-robin deal: `7` cards are dealt one-by-one to players `0..N-1` (`dealPlayerCard()`).
3. Remaining cards become `gameData.draw`.
4. Top card of `gameData.draw` is flipped to start `gameData.discard` (`showDrawCard(true)`).
5. **Excluded first cards (`gameData.excludeFirst`):** `wilddraw4` and all `7` `specials` cannot start the discard pile. If flipped first, `showDrawCard(true)` immediately draws another card on top of it (`match.count == 0`).
6. **Valid opening action/wild cards:** `number`, `draw2`, `reverse`, `skip`, and `wild` CAN start the discard pile; their effect applies immediately at `match.count == 0` (e.g., opening `skip` skips Player 1; opening `wild` lets Player 1 choose the starting color; opening `draw2` forces Player 1 to draw 2 and forfeit turn; opening `reverse` flips direction and advances/skips per `reverseCount = 1`).

---

## 4. Card Matching Rules (`checkMatchCard`)

A card in hand is legal to play if **any** condition holds:
1. Card is a `special` (`gameData.specialArr`).
2. Card is a `wild` or `wilddraw4` (`gameData.wildArr`). **Important:** `uno_vertical` allows `wilddraw4` at ANY time, with NO restriction on holding matching-color cards and NO bluff/challenge mechanic.
3. Card is a colored action (`draw2`, `reverse`, `skip`) and matches `gameData.match.color`.
4. Card is a colored action (`draw2`, `reverse`, `skip`) and matches `gameData.match.type`.
5. Card matches `gameData.match.color`.
6. Card is a number and `gameData.match.value != ''` and `cardValue == gameData.match.value`.
7. Both card and match have `value == 0` and same `type` (handles `0` number cards cleanly when `'' != 0` checks matter).

### Match State Update (`getMatchDetail`)
- When a colored card is played (`excludeMatch` does not contain it): `match.color = card.cardColor`, `match.value = card.cardValue`.
- When `wild`, `wilddraw4`, or `frozencolor` resolves color selection: `match.value = 0` (so subsequent plays match the chosen color or another wild/special; note `match.type` remains `'wild'`/`'wilddraw4'`/`'frozencolor'`, which are not in `actionArr` so only color/wild/special match).
- When any non-color-picking special (`truesight`, `oneforme`, `devildeal`, `charity`, `targeteddraw2`, `eliminatedplayer`) is played: `excludeMatch` keeps `match.color` and `match.value` unchanged from before!

---

## 5. Turn Flow, Drawing & Deck Reshuffle

- **Normal Turn:**
  - If player has >= 1 playable card, they must play one (draw pile is NOT enabled when legal moves exist).
  - If player has **no** playable card (`possibleCardArr.length == 0`):
    - Draw pile becomes clickable (human) or CPU draws 1 card after think delay.
    - **Drawn card playable check (`drawCount == 1`):** `loopCardAction()` immediately re-evaluates `checkPossibleCard()`.
      - If the drawn card is playable, the player **plays** it (CPU plays after `0.2s`, human taps it).
      - If still no playable card (`drawCount >= 1 && possibleCardArr.length == 0`), turn ends (`nextPlayerTurn(true)`).
- **Draw Pile Exhaustion (`showDrawCard`):**
  - When `gameData.draw.length <= 1`, all cards in `gameData.discard` except the top 2 cards (`discard.length - 2`) are moved back to `gameData.draw` and shuffled.

---

## 6. Card Effects & Turn Resolution

### 6.1 Classic Effects
- **`draw2`:** Next active player draws 2 cards (`drawCards = 2`) and loses their turn (`loseTurn = true`).
- **`skip`:** Shows skip icon over next active player (`togglePlayerSkip(true, true)`) and skips their turn (`nextPlayerTurn` consumes `skip = true`).
- **`reverse`:**
  - Flips `gameData.turn.reverse` and animates direction arrows (`toggleArrowTurn`).
  - If `activePlayers == 2` (or `match.count == 0`): `reverseCount = 1` -> acts like Skip, returning turn to the player who played Reverse (or shifting first player on opening card).
  - If `activePlayers >= 3` and `match.count > 0`: `reverseCount = 2` -> `nextPlayerTurn` steps 1 forward, flips direction, steps 1 back to current player, then steps 1 back to the previous player in the reversed order.
- **`wild`:** Active player chooses one of `red`, `blue`, `yellow`, `green`, updating `match.color`, then advances turn.
- **`wilddraw4`:** Active player chooses one of `red`, `blue`, `yellow`, `green`, then next active player draws 4 cards and loses their turn (`loseTurn = true`).

### 6.2 Special Mode Effects
- **`truesight`:** Active player targets an active opponent (`aim`). For human caster, opponent's cards flip face-up for `3.0s`, then flip back face-down. Turn advances.
- **`oneforme`:** Caster immediately draws 1 card (`targetDrawCards = 1`) and loses remainder of turn (`loseTurn = true`), then turn advances.
- **`devildeal`:** Queues 3 sequential actions in `gameData.turn.queue`:
  1. `reverse` (`reverseTurn = true, reverseCount = 2`)
  2. `skip` (skips the next player in the new direction)
  3. `draw2` (`targetDrawCards = 2, played = true` — the following active player draws 2 cards and loses turn).
- **`charity`:** Active player targets an active opponent, then selects **2 cards** from their own hand (or until hand is empty) to transfer face-down to the target's hand (face-up if target is human). If caster empties their hand via Charity, caster immediately wins the round!
- **`targeteddraw2`:** Active player targets an active opponent. Turn jumps directly to that targeted player (`gameData.player = targetIndex`), who draws `2` cards and **keeps playing their turn** (`continuePlay = true`). Turn order continues from the targeted player afterward.
- **`eliminatedplayer`:** Active player targets an active opponent, setting `active = false`, showing `itemEliminated` + dark overlay on their cards, and decrementing `activePlayers`. Eliminated players are skipped in `nextPlayerTurn`, though their remaining cards still count toward the round winner's points! If `activePlayers == 1`, the remaining player immediately wins the round (`"NO MORE PLAYERS"`).
- **`frozencolor`:** Active player picks a color (`frozenPick = true`, `frozenColor = true`, `frozenSkip = true`, `frozenReset = gameData.player`). Shows `itemFrozen` badge, skips the next player (`frozenSkip`), and suppresses color-indicator changes until turn returns to `frozenReset` (at which point `itemFrozen` clears).

---

## 7. UNO Call & Penalty Timing (`checkRoundEnd`, `checkCallPenalty`)

- **CPU (`player != 0`):** Whenever a CPU drops to `1` card (`cards.length == 1`), it automatically plays `soundCall` and shows `buttonCalled` (`"1"` badge).
- **Human (`player == 0`):** Clicking `buttonCall` when `cards.length == 1` plays `soundCall` and shows `buttonCalled`.
- **Penalty quirk in `uno_vertical` v1.0:** `checkRoundEnd()` waits `gameSettings.lastCardCallTimer` (`1.0s`) when human has `1` card without `called0` visible, then invokes `checkCallPenalty()`. In the original `uno_vertical/js/game.js:2796-2806`, the 2-card penalty block is commented out, so `checkCallPenalty()` advances `nextPlayerTurn(true)` without dealing 2 penalty cards. *(We will preserve this exact `uno_vertical` behavior unless requested otherwise, and document it in `REFERENCE_PARITY_REPORT.md`.)*

---

## 8. CPU Behaviour (`tryAIMove`, `toggleColors`, `toggleTargetPlayers`)

- **Card selection (`tryAIMove`):** Shuffles all legal cards in `possibleCardArr` and plays `possibleCardArr[0]` (uniform random among legal moves). Think delay = `1.5s` (`aiThinkSpeed`), or `0.2s` after drawing a playable card.
- **Draw behavior:** If `possibleCardArr` is empty and `drawCount == 0`, CPU waits `1.5s` and draws 1 card; if playable, plays it `0.2s` later; otherwise ends turn.
- **Wild color selection (`toggleColors`):** Collects all colored cards currently in CPU's hand, shuffles them, and picks the color of index `0` (or uniform random among `['red','blue','yellow','green']` if hand contains only wild/special cards — fixing the `gameData.loopColors.length` undefined bug in original JS).
- **Special target selection (`toggleTargetPlayers`):** Sorts active opponents ascending by remaining card count (`sortOnObject(possiblePlayer, 'cards', false)`) and targets the active opponent with the **fewest cards** (`possiblePlayer[0]`). For `charity`, CPU randomly selects 2 cards from its own hand (`0.2s` apart).

---

## 9. Round End & Scoring (`toggleRoundScore`)

1. Round ends when `players[current].cards.length == 0` (`"NO CARDS LEFT"` / `"[NAME] WON"`) or `activePlayers == 1` (`"NO MORE PLAYERS"` / `"[NAME] WON"`).
2. All opponents' remaining cards flip face-up (`eliminated` overlays clear).
3. Winner receives the sum of all opponents' remaining card points (`0–9`, `20` for colored actions, `50` for wilds & specials).
4. If `playerData.scores[winner] >= goalPoint` (`100..500`): displays `"YOU WIN THE GAME"` (human) or `"[NAME] WIN THE GAME"` (CPU), waits `4s` + `1s`, and transitions to `result` (`GAME OVER` displaying human's `playerData.scores[0]`).
5. Otherwise, after `4s`, fades out, flips all cards face-down back to center (`soundCardShuffle`), resets `active = true`, and deals the next round (`startCards()`).

---

## 10. Differences vs. Secondary Reference (`uno_vertical/uno/`)

| Rule Area | Primary (`uno_vertical/`) | Secondary (`uno_vertical/uno/`) | Decision |
|---|---|---|---|
| **Modes** | `CLASSIC` + `SPECIAL` (7 extra cards) | Classic only | Follow Primary (`CLASSIC` + `SPECIAL`) |
| **Goal Score** | `100 / 200 / 300 / 400 / 500` | Fixed `250` | Follow Primary |
| **Wild Draw 4 Restriction** | Playable anytime | Playable only if no matching color/rank/wild in hand | Follow Primary |
| **Wild Draw 4 Text** | Draw 4 Cards | `CLang.js` text mentions Draw 3 (`CARD_SCORE[14]=50`, `NUM_WILD_CARDS=4`) | Follow Primary |
| **UNO Call Penalty** | `1s` timer, penalty disabled in v1.0 | `2s` timer, deals `2` penalty cards | Follow Primary |
| **CPU Strategy** | Uniform random legal card; targets opponent with fewest cards | Priority heuristic (`Draw2 > Skip > Reverse > Number > Wild > Wild+4`) | Follow Primary |
