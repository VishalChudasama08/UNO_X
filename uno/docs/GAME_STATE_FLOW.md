# Game State Flow

Authoritative source: `uno_web/uno_vertical/js/game.js`.

---

## 1. Screen Navigation Flow (`curPage`)

```text
[Preload] --> 'main' (Main Menu)
                 | (tap Play)
                 v
             'options' -- Page 1 (Players 2-4, Goal 100-500, Mode Classic/Special)
                 |  ^         | (tap Tutorial)
                 |  |         v
                 |  +----- Page 3 (Tutorial 1..15) <--+
                 |            ^                       |
                 | (tap Next) | (tap Tutorial)        | (tap Back)
                 v            |                       |
             Page 2 (Theme Card Preview) -------------+
                 | (tap Start)
                 v
             'game' (Active Match)
                 |-- (Settings -> Exit -> Confirm) --> 'main'
                 '-- (Player score >= Goal) ---------> 'result' (Game Over)
                                                          | (tap Continue)
                                                          v
                                                        'main'
```

---

## 2. In-Game Round & Turn State Machine

### 2.1 Round Setup (`startCards` -> `preparePlayers` -> `dealPlayerCard`)
1. `startCards()` resets indicators (`itemColors`, `itemFrozen`, `statusContainer`, `guideContainer`), hides score panel and color picker, calls `prepareCards()` (builds & shuffles 108-card Classic or 115-card Special deck, plays `soundCardShuffle`), and calls `preparePlayers()`.
2. `preparePlayers()` deals 7 cards logically per player, creates seat HUDs, places remaining cards in `draw`, waits `0.5s`, then runs `dealPlayerCard()` sequentially (`0.2s` per card; human cards flip face-up).
3. On final deal completion, `showDrawCard(true)` places draw pile at `-cardW/2`, slides top card to discard `+cardW/2`, flips it face-up, reveals player HUDs, `buttonCall`, and `itemColors`.
4. If opening discard card is in `excludeFirst` (`wilddraw4` or any of the 7 `specials`), another card is drawn on top until a valid starter card appears.
5. For valid starter (`match.count == 0`): calls `toggleArrowTurn()`, `displayPlayerTurn()`, and `checkDiscardCard(cardType)`.

### 2.2 Turn Lifecycle (`displayPlayerTurn` -> `loopCardAction` -> `checkRoundEnd`)
1. **Queue Drain (`gameData.turn.queue`):** If `queue` is non-empty (from `devildeal` or `targeteddraw2`), pops first entry, applies turn flags (`reverseTurn`, `skip`, `targetDrawCards`, `continuePlay`), shows action banner (`showGameStatus`), waits `2.5s`, then enters `checkRoundEnd()`.
2. **Normal Turn Start:**
   - If `drawCards > 0` (from prior `draw2` or `wilddraw4`): locks highlight/play (`highlight = false`, `played = true`), enters `loopCardAction()` to draw N cards one-by-one (`0.2s` each), then sets `loseTurn = true` (unless `continuePlay == true`) and enters `checkRoundEnd()`.
   - Otherwise highlights active seat (`highlightPlayer(true)` + `soundAlert`), schedules `playerReadyAction()` (`1.0s` lock before `action = true` for human), and runs `loopCardAction()`.
3. **Action Evaluation (`loopCardAction`):**
   - Computes `possibleCardArr = checkPossibleCard(player)`.
   - **Human (`player == 0`):**
     - If `possibleCardArr` non-empty: blinks playable cards; tapping any playable card calls `discardPlayerCard()`.
     - If `possibleCardArr` empty and `drawCount == 0`: enables and blinks draw pile top card; tapping it draws 1 card (`drawCount = 1`) and re-runs `loopCardAction()`.
     - If `possibleCardArr` empty and `drawCount >= 1`: sets `match.active = false` and calls `checkRoundEnd()` -> `nextPlayerTurn(true)`.
   - **CPU (`player != 0`):**
     - `tryAIMove(possibleCardArr)`: if non-empty, waits `1.5s` (or `0.2s` after drawing) and plays random legal card; if empty and `drawCount == 0`, waits `1.5s`, draws 1 card, and re-runs `loopCardAction()`; if empty and `drawCount >= 1`, calls `checkRoundEnd()`.

### 2.3 Card Play & Effect Resolution (`discardPlayerCard` -> `showDiscardCardComplete` -> `checkDiscardCard`)
1. Tapped/AI-chosen card moves to discard pile (`0.2s`, `soundCardDeal`; CPU cards also flip face-up).
2. `getMatchDetail()` updates `match.color`, `match.value`, `match.type`, and updates `itemColors` (unless `frozenColor` is active).
3. `checkDiscardCard(cardType)` checks in exact priority order:
   - `player.cards.length == 0` -> `showGameStatus("emptycards")` (`3.0s` -> `toggleRoundScore(true, true)`).
   - `activePlayers == 1` -> `showGameStatus("nomoreplayers")` (`3.0s` -> `toggleRoundScore(true, true)`).
   - Action/Wild/Special -> sets turn flags (`drawCards`, `reverseTurn`, `skip`, `pickColors`, `targetPlayerAim`, `targetDrawCard`, `frozenPick`, `queue`, etc.) and triggers `showGameStatus(cardType)` (`2.5s` -> `checkRoundEnd()`).
   - Number card -> immediately calls `checkRoundEnd()`.

### 2.4 `checkRoundEnd()` Resolution Priority
Evaluated sequentially after every play/effect/banner:
1. Empty hand -> end round (`emptycards`).
2. `activePlayers == 1` -> end round (`nomoreplayers`).
3. `addPoints > 0` -> animate score addition (`0.5s` + `1.0s`), recurse.
4. `shuffle == true` -> shuffle all active players' hands, recurse.
5. `targetDrawCard && targetPlayer == player` (e.g., `oneforme`) -> set `drawCards`, call `loopCardAction()`.
6. `pickColors == true` -> open `colorsContainer` (`toggleColors(true)`).
7. `targetPlayerAim == true` -> blink `buttonAim` on active opponents (`toggleTargetPlayers(true)`).
8. `match.count == 0 && match.active` -> `nextPlayerTurn(drawCount > 0 || loseTurn)` (keeps turn on Player 0 for normal starter card, advances if starter skipped/drew/reversed).
9. `frozenSkip == true` -> clear flag, `nextPlayerTurn(true)`.
10. Otherwise:
    - If CPU has `1` card -> auto-call `"1"` (`soundCall`, `called = true`), `nextPlayerTurn(true)`.
    - If Human has `1` card and `called0` is not visible -> wait `1.0s` (`lastCardCallTimer`), then `checkCallPenalty()` -> `nextPlayerTurn(true)`.
    - Otherwise -> `nextPlayerTurn(true)`.

### 2.5 `nextPlayerTurn(next)`
1. If `next`, advances `gameData.player = findNextPlayer(gameData.player)` respecting `reverse`.
2. If `frozenColor && gameData.player == frozenReset`, clears `frozenColor` and hides `itemFrozen`.
3. If `!players[player].active` -> recurse `nextPlayerTurn(true)`.
4. If `skip` -> clear `skip`, recurse `nextPlayerTurn(true)`.
5. If `reverseTurn` -> decrement `reverseCount`, toggle `reverse`, clear `reverseTurn`, animate `toggleArrowTurn()`, recurse `nextPlayerTurn(true)`.
6. If `reverseCount > 0` -> decrement `reverseCount`, recurse `nextPlayerTurn(true)`.
7. Otherwise -> `displayPlayerTurn()`.
