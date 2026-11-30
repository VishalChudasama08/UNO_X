# Classic Mode Rules Specification (Derived from Reference Source)

**Primary Reference:** `uno_web/uno_vertical/` (`index.html`, `js/game.js`) — *"Four Colors"* (`CLASSIC` mode: `gameData.fourcolors.special == false`)  
**Secondary Reference (Comparison):** `uno_web/uno_vertical/uno/` (`uno/index.html`, `uno/js/main.js`, `uno/js/CLang.js`) — *"4 COLORS MULTIPLAYER"*

> [!IMPORTANT]
> Every rule below is derived directly from inspecting the actual JavaScript source of Candidate A and Candidate B, with all Q1–Q4 developer decisions finalized and locked below before Phase B implementation.

---

## 1. Verified Rules & Source Evidence (Candidate A Primary, Candidate B Compared)

### 1.1 Players & Initial Deal
1. **Observed Rule (Candidate A):** Supports **2, 3, or 4** total players (`minPlayers: 2`, `maxPlayers: 4`). Each player is dealt **7 cards** (`playerCards: 7`).
2. **Evidence:** `uno_vertical/js/game.js` (`gameSettings.playerCards = 7`, line 148; `gameData.fourcolors = {maxPlayers:4, minPlayers:2}`, lines 465–470; `preparePlayers()`, lines 1325–1478).
3. **Candidate B Comparison:** Same (2, 3, or 4 players; `STARTING_NUM_CARDS: 7` in `uno/index.html` line 32 and `CSelectPlayers` in `uno/js/main.js` lines 149–152).
4. **Ambiguities:** First player is always seat 0 (`gameData.player = 0`) in Candidate A (`startCards` / `preparePlayers`), whereas Candidate B rotates the starting player across matches (`CTurnManager.setFirstPlayerToBegin` in `uno/js/main.js` line 131).
5. **Intended Implementation:** Seat 0 (Human) starts Turn 1 of Round 1 (matching Candidate A and UNO X's current seat-0 start unless developer requests rotating starter across rounds).

### 1.2 Deck Composition (108 Cards in Classic Mode)
1. **Observed Rule (Candidate A):** When `gameData.fourcolors.special == false` (`CLASSIC` mode), the deck contains **108 cards** across 4 colours (`red`, `blue`, `yellow`, `green`):
   - Per colour (25 coloured cards × 4 = **100**):
     - One `0` (`cards_arr.numbers = [0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9]`, 19 cards)
     - Two each of `1`–`9`
     - Two `draw2`, two `reverse`, two `skip` (`l < 2` × `cards_arr.actions.length` = 6 cards)
   - Colourless Wilds (**8**):
     - Four `wild` (looped once per colour `c = 0..3`, cardColor = `''`)
     - Four `wilddraw4` (looped once per colour `c = 0..3`, cardColor = `''`)
   - **Total = 108 cards.** (The 7 extra cards in `cards_arr.specials` are only added when `gameData.fourcolors.special == true`, i.e., `SPECIAL` mode.)
2. **Evidence:** `uno_vertical/js/game.js` (`cards_arr` lines 114–135; `buildCards()` lines 1034–1098).
3. **Candidate B Comparison:** Identical 108-card deck (`CDeckDisplayer.initializeDeck` in `uno/js/main.js` line 166: 1×`0`, 2×`1–9`, 2×`10/11/12` per 4 suits + 4 `FOTOGRAM_COLOR` + 4 `FOTOGRAM_DRAW_FOUR`).
4. **Ambiguities:** None on 108-card count. (Special mode cards in Candidate A are excluded from Classic.)
5. **Intended Implementation:** Exact 108-card Classic deck via a dedicated `ClassicDeckBuilder`.

### 1.3 Opening Discard Card
1. **Observed Rule (Candidate A):**
   - After dealing 7 cards to each player, the top card of `gameData.draw` is moved to `gameData.discard`.
   - `gameData.excludeFirst` contains only `["wilddraw4"]`. If the flipped opening card is `wilddraw4`, another card is drawn onto the discard pile (`showDrawCard(true)`) until a non-`wilddraw4` card is on top.
   - **Important:** When the opening card is `draw2`, `reverse`, `skip`, or `wild` (`gameData.match.count == 0` inside `showDiscardCardComplete`), `checkDiscardCard(thisCard.cardType)` **IS invoked**, applying the opening card's effect before Player 0's first turn (except `reverse` uses `reverseCount = 1` instead of `2` when `match.count == 0`).
2. **Evidence:** `uno_vertical/js/game.js` (`buildCards()` line 1075; `showDiscardCardComplete()` lines 2169–2197; `checkDiscardCard()` lines 2199–2238).
3. **Candidate B Comparison:** `_checkFirstCardEffect` (`uno/js/main.js` lines 212–213) also applies opening effects for `wild`, `skip`, `reverse`, `draw2`, AND even `wilddraw4` (unlike Candidate A which excludes `wilddraw4` from opening).
4. **Finalized Decision (Q1 — Candidate A):** Exclude `Wild +4` as the opening discard card (`excludeFirst = ["wilddraw4"]`), and **apply** opening `Skip`, `Reverse`, `+2`, or `Wild` effects before Player 0's first turn exactly as Candidate A does.
5. **Intended Implementation:** If the top card is `Wild +4`, draw the next card onto discard until a non-`Wild +4` card opens; then apply `Skip` (skips P0), `Reverse` (flips direction with `reverseCount = 1`, starting at last active player; in 2-player skips P0 to P1), `+2` (P0 draws 2 and is skipped), or `Wild` (P0 selects starting active colour).

### 1.4 Card Matching Rules
1. **Observed Rule (Candidate A):** A card is playable if:
   - It is a `wild` or `wilddraw4` (`gameData.wildArr`), OR
   - `card.cardColor == gameData.match.color`, OR
   - `card.cardType == gameData.match.type` (for `draw2`, `reverse`, `skip`), OR
   - `card.cardValue != '' && card.cardValue == gameData.match.value` (matching number `0`–`9`).
   - Note: `wilddraw4` is **always playable** regardless of whether the player holds a matching colour/number/action card (`checkMatchCard` line 2582).
2. **Evidence:** `uno_vertical/js/game.js` (`checkMatchCard()`, lines 2577–2596).
3. **Candidate B Comparison — GENUINE DIFFERENCE:**
   - In Candidate B (`CGameBase.cardCanBePlayed`, `uno/js/main.js` line 200), human players **cannot** play `Wild +4` (`FOTOGRAM_DRAW_FOUR`) if they hold **any** other playable card (matching rank, active colour, or ordinary `Wild`). (However, Candidate B's AI `CAIManager.selectACard` checks `cardMatchTheWaste` without that restriction.)
   - Also in Candidate B's tutorial text (`uno/js/CLang.js` line 14), the text claims `"THE WILD DRAW THREE ... FORCES THE NEXT PLAYER TO PICK 3 CARDS"`, whereas Candidate B's actual JS constant is `NUM_WILD_CARDS = 4` (`uno/js/main.js` line 101) — so **both** games' code actually draws **4** cards on `+4`!
4. **Finalized Decision (Q2 — Candidate A):** `Wild +4` draws **4** cards, skips the next player, and is **playable anytime**, even when the player holds another playable card.
5. **Intended Implementation:** Candidate A's rule (`Wild +4` always legal in `ClassicCardMatcher`, draws 4 cards, skips next active player).

### 1.5 Normal Drawing Behaviour
1. **Observed Rule (Candidate A):**
   - **No voluntary drawing:** The draw pile is only enabled when `possibleCardArr.length == 0` (`loopCardAction()`, lines 2521–2539). If the player holds at least one playable card, clicking the draw pile does nothing (`gameData.turn.drawCard` is `false`).
   - **When holding no playable card:** Player taps the draw pile and draws **1** card (`gameData.turn.drawCount++`, `drawPlayerCard(false)`).
   - **Drawn card playability:** `drawPlayerCardComplete` calls `loopCardAction()`:
     - If the drawn card is **unplayable** (`possibleCardArr.length == 0 && drawCount >= 1`), the turn ends immediately (`checkRoundEnd()`).
     - If the drawn card **is playable** (`possibleCardArr.length > 0`), it is highlighted and the player **plays it** (there is no "Keep/Pass" button in Candidate A — the turn does not end until a card is played).
2. **Evidence:** `uno_vertical/js/game.js` (lines 1232–1237, 2347–2368, 2514–2540, 2697–2703).
3. **Candidate B Comparison:** Same! `onDraw` (`uno/js/main.js` line 193) only allows drawing when `!playerCanPlay(0)`, draws 1 card, and `_checkIfCanStillPlayTheTurn` (line 224) lets the player play if playable (no Keep/Pass button) or advances turn if not.
4. **Finalized Decision (Q3 — Candidate A):** Allow drawing **only** when the player holds no playable card. If the single drawn card is playable, the player **must play it** (no Keep/Pass option). If unplayable, turn ends immediately.
5. **Intended Implementation:** Draw 1 card only when holding zero playable cards; if newly drawn card is playable, restrict legal actions to playing that drawn card (`PlayDrawnCardAction`); if unplayable, advance turn immediately.

### 1.6 Action & Wild Cards (`+2`, `Skip`, `Reverse`, `Wild`, `Wild +4`)
1. **Observed Rules (Candidate A):**
   - **`Draw Two (+2)`:** No stacking, no defence. The next active player automatically draws **2** cards and loses their turn (`gameData.turn.drawCards = 2`, `loopCardAction` draws 2 then sets `gameData.turn.loseTurn = true`, skipping their turn).
   - **`Skip`:** Skips the next active player (`gameData.turn.skip = true`, `nextPlayerTurn` skips 1 extra player). In 2-player mode, skips opponent so playing player goes again.
   - **`Reverse`:** Flips rotation direction (`gameData.turn.reverse = !gameData.turn.reverse`). In **2-player** mode (`gameData.activePlayers == 2`), `reverseCount = 1` + `reverseTurn = true` causes `nextPlayerTurn` to advance 1, flip direction, and advance 1 back to the playing player — i.e., **Reverse acts like Skip in 2-player games**.
   - **`Wild`:** Playable anytime; player selects one of 4 colours (`red`, `blue`, `yellow`, `green`); active colour updates; next player takes their turn normally (no draw, no skip).
   - **`Wild Draw Four (+4)`:** Playable anytime; player selects colour; next active player automatically draws **4** cards and loses their turn (`gameData.turn.loseTurn = true`). No stacking, no challenge.
2. **Evidence:** `uno_vertical/js/game.js` (`checkDiscardCard()` lines 2210–2238; `loopCardAction()` lines 2497–2511; `nextPlayerTurn()` lines 2813–2850; `toggleColors()` lines 1604–1685).
3. **Candidate B Comparison:** Same `+2` (no stacking, draw 2 + skip), `Skip`, `Reverse` (acts like Skip in 2-player: `2 === NUM_PLAYERS && this._oTurnManager.nextTurn()`), `Wild`, and `Wild +4` (draws 4 + skip, except Candidate B restricts when human can play `+4` per Section 1.4).
4. **Ambiguities:** None on `+2`/Skip/Reverse/Wild mechanics (`+4` playability covered in Q2).
5. **Intended Implementation:** Direct faithful implementation in `ClassicRuleEngine`.

### 1.7 UNO Call ("CALL" Button) & Missed-Call Penalty
1. **Observed Rule (Candidate A):**
   - Candidate A displays a circular `CALL` button (`button_call.png`, `$.players["call" + 0]`) near the human player's seat.
   - Clicking `CALL` when `cards.length == 1` shows `CALLED` (`button_called.png`) and plays `soundCall`.
   - CPU players automatically show `CALLED` and play `soundCall` when dropping to 1 card (`game.js` lines 2729–2733).
   - **Important JS Finding in Candidate A:** In `checkRoundEnd()` (lines 2736–2743), if the human has 1 card and hasn't pressed `CALL`, it waits `gameSettings.lastCardCallTimer` (`1` second) and calls `checkCallPenalty()`. Inside `checkCallPenalty()` (lines 2796–2806), the 2-card penalty code is **commented out** (`// gameData.turn.penaltyCards = 2;`) so in the extracted JS, missing `CALL` actually advances the turn with **0 penalty cards**!
2. **Candidate B Exact Timing & Penalty Evidence (`uno_vertical/uno/js/main.js`, lines 101, 191, 198, 217–218, 246–248):**
   - Constant: `NUM_PENALTY_CARDS = 2` (line 101).
   - Window duration: `CUnoController.check(effect)` starts a **`2000 ms` (2-second)** timer (`setTimeout(..., 2E3)`, line 247) whenever a player drops to `1` card (`_bUNO = true`).
   - CPU players (`b !== 0`) automatically call `_onUnoClick()` immediately (`playedCard`, line 218).
   - Human (`b === 0`): if `_bUNO` is still `true` when the `2000 ms` window expires, `applyPenality()` (line 191) resets `_bUNO = false`, forces the human to draw **2 penalty cards** (`DRAW_TYPE_PENALITY`), displays the penalty alert, and then executes the played card's effect (`_checkEffectAfterDrawCompleted`, line 198).
3. **Finalized Decision (Q4 — Candidate B):** Use the UNO / `CALL` button with Candidate B's **`2000 ms` (2-second)** declaration window and **`+2` card penalty** if the human fails to call UNO in time.
4. **Intended Implementation:** When the human plays down to 1 card (and has not won), open a `2000 ms` `UnoDeclarationWindow`; pressing `CALL` / `UNO` clears the window and proceeds normally; if `2000 ms` expires uncalled, deal **2 penalty cards** to the human and clear the window.

### 1.8 Draw-Pile Recycling
1. **Observed Rule (Candidate A):** When `gameData.draw.length <= 1` (`showDrawCard()` lines 2099, 2127–2139), earlier discard cards are moved back into `gameData.draw` and shuffled while preserving the top discard card. (Note: Candidate A's loop `n < gameData.discard.length - 2` actually leaves 2 cards in `discard`, and `drawPlayerCard()` does not itself call `showDrawCard()` before popping if `draw` hits 0 mid-multi-card draw.)
2. **Candidate B Comparison:** When `this._oDeck.getLength() === 0` (`checkForMoreDraws`, `uno/js/main.js` line 197), `removeAllCardUnderTheDeck` moves all cards beneath the top discard back into the deck, plays shuffle animation, and resumes drawing.
3. **Intended Implementation:** Cleanly recycle all discard cards beneath `discardPile.last` whenever `drawPile` empties mid-draw or before a draw, preserving active colour, direction, and turn state.

### 1.9 Round-Ending, Scoring & Match Winner (Candidate A vs Candidate B)
1. **Observed Rule (Candidate A):**
   - **Round End:** A round ends immediately when any player reaches `0` cards (`emptycards`, lines 2202–2205 / 2652–2655).
   - **Card Point Values (`cards_arr`, lines 115–124):**
     - Number cards `0`–`9`: **0–9 pts** (face value)
     - Coloured actions (`draw2`, `reverse`, `skip`): **20 pts** each
     - Wilds (`wild`, `wilddraw4`): **50 pts** each
   - **Round Score Calculation (`toggleRoundScore`, lines 3078–3224):**
     - All opponents' remaining hand cards are revealed face-up.
     - Their card points are summed into `finalScore`.
     - Only the **round winner** adds `+finalScore` to their cumulative `playerData.scores[winner]`.
   - **Goal Target (`gameSettings.points`, line 151):**
     - Configurable on Setup Page 1: **`100`, `200`, `300`, `400`, or `500` pts** (default `100` at `pointIndex = 0`).
   - **Match Progression:**
     - If `playerData.scores[winner] < goal`: displays Round Scoreboard (`GOAL POINT ([N]PTS)`, per-player cumulative totals + `(+[finalScore]PTS)`), then reshuffles all 108 cards and deals a **new round** keeping cumulative scores!
     - If `playerData.scores[winner] >= goal`: displays `YOU WIN THE GAME` (or `[NAME] WIN THE GAME`) and transitions to the Game Over / Result screen.
2. **Candidate B Comparison — GENUINE DIFFERENCE:**
   - Candidate B uses the exact same card point values (`CARD_SCORE = [0..9, 20, 20, 20, 50, 50]` in `uno/js/main.js` line 101) and round-winner cumulative scoring, **but** its win target is hardcoded to **`GAME_SCORE_WIN = 250`** (not configurable `100–500`), and its summary screen shows cumulative rankings sorted by score with `Next Round` / `Home` / `Peek Board`.
3. **Ambiguities:**
   - Note: In Candidate A's Result screen (`goPage('result')`, line 846), `playerData.score = playerData.scores[0]` always shows the human's own points; in the Round Scoreboard (`itemScore`), all players' scores are shown.
   - **Intended Implementation:** Use Candidate A's configurable winning target (`100 / 200 / 300 / 400 / 500` pts, default `100` or user-selected), exact card point values (`0–9`, `20`, `50`), multi-round loop until a player reaches the goal target, and full final ranking on the Results screen.

---

## 2. Summary of Candidate A vs Candidate B Rule & Scoring Differences

| Area | Candidate A (`uno_vertical/`) | Candidate B (`uno_vertical/uno/`) | Action Needed |
|---|---|---|---|
| **Deck** | 108 cards (Classic) | 108 cards | Identical |
| **Wild +4 Count** | Draws **4** cards | Code (`NUM_WILD_CARDS=4`) draws **4** (tutorial text erroneously says 3) | Both draw 4 |
| **Wild +4 Restriction** | Playable **anytime** | Human cannot play `+4` if holding any other playable card | **Confirm Q2** |
| **Opening Discard** | Excludes `Wild +4`; applies `Skip`, `Reverse`, `+2`, `Wild` on Turn 1 | Also applies `Wild +4` on Turn 1 | **Confirm Q1** |
| **Drawn Playable Card** | Must play drawn playable card (no Keep button) | Same (no Keep button) | **Confirm Q3** |
| **CALL / UNO Penalty** | `CALL` button shown; `+2` penalty is **commented out** in `game.js` (`checkCallPenalty`) | `'1'` button shown; **`+2` penalty enforced** after 2s | **Confirm Q4** |
| **Card Points** | `0–9` = face, Actions = `20`, Wilds = `50` | Same (`0–9`, `20`, `50`) | Identical |
| **Winning Goal Target** | Configurable **`100, 200, 300, 400, 500` pts** | Fixed **`250` pts** (`GAME_SCORE_WIN`) | Using Candidate A (`100–500`) per Section 3 |

---

## 3. Finalized Developer Decisions (Signed Off)

- **Q1 (Opening Discard Card):** **Candidate A** — Exclude `Wild +4` from opening discard; apply opening `Skip`, `Reverse`, `+2`, and `Wild` effects before Player 0's first turn.
- **Q2 (Wild Draw Four Playability):** **Candidate A** — `Wild +4` is playable anytime, even when holding another playable card.
- **Q3 (Newly Drawn Playable Card):** **Candidate A** — Draw only when holding zero playable cards; if the drawn card is playable, player must play it (no Keep/Pass option).
- **Q4 (Missed UNO Call Penalty):** **Candidate B** — `2000 ms` declaration window using the UNO/`CALL` button; `+2` card penalty if missed (`NUM_PENALTY_CARDS = 2`).
- **Scoring:** **Candidate A** — Configurable `100 / 200 / 300 / 400 / 500` point goal, card values (`0–9` = face, Actions = `20`, Wilds = `50`), multi-round cumulative tally until a player reaches the goal target.
