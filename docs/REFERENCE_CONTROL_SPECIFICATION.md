# Reference Control Specification

**Primary Reference:** `uno_web/uno_vertical/js/game.js` & `js/canvas.js`  
**Secondary Reference:** `uno_web/uno_vertical/uno/js/main.js`

---

## 1. Card Selection & Play Gesture (Observed Source Behaviour)

### 1.1 Candidate A (`uno_vertical/js/game.js`)
- **Single-Tap Play:**
  - Card listeners are registered on `$.cards[cardIndex].addEventListener("click", ...)` (lines 1212–1247).
  - There is **no** two-step "tap to select, tap again to play" and **no** drag/swipe gesture in Candidate A.
  - On human turn (`gameData.turn.action == true`, `!gameData.turn.animating`, `!gameData.turn.played`, `checkIsPlayer(0)`):
    - Playable cards in hand are visually highlighted (`highlightCard(card, true)` blinking glow outline).
    - Tapping a card calls `checkMatchCard(cardIndex)`; if legal, it immediately calls `discardPlayerCard(cardIndex, false)` (`played = true`, removes from hand, repositions remaining hand cards, slides card to discard pile).
    - Tapping an illegal card does nothing (ignored cleanly).

### 1.2 Candidate B (`uno_vertical/uno/js/main.js`)
- **Single-Tap / Press Play:**
  - `CCard._mouseDown` (`E.on("mousedown", this._mouseDown)`, lines 157, 161) immediately invokes `s_oGame.playCard(v, u)` on press when `n === true` (`onInputPlayer` sets `n = true` for the human hand).
  - Legal check `cardCanBePlayed` runs immediately; if valid, `offInputPlayer(0)` locks the hand and the card animates to the discard pile.
  - Desktop hover (`onMouseOver`) raises/indicates pointer cursor; no swipe or double-tap is required.

### 1.3 Flutter Native Control Adaptation (Faithful + Phone-Friendly)
1. **Primary Card Play Control (Matching Reference):**
   - **Single tap on a highlighted legal card plays it immediately** (matching both Candidate A and Candidate B).
   - **Press-down feedback:** On pointer down / touch down, the card subtly lifts (`-6 dp` to `-8 dp`, `1.04×` scale, soft glow) so the user gets immediate tactile confirmation before release; releasing on the card plays it, while dragging finger away cancels without playing (preventing accidental mis-plays while scrolling a large hand!).
   - **Accessible / Large-Hand Alternative:** When a hand overflows horizontally (`> ~8–9` cards), horizontal scroll works seamlessly because `GestureDetector` / `InkWell` tap-up won't fire during a horizontal drag scroll.
2. **Draw Pile Control:**
   - **Candidate A (`game.js` lines 1232–1237, 2534–2538):** Tapping the top card of the draw pile (`!cardDeal && x < 0`) is only enabled (`highlightCard(drawTop, true)`) when `possibleCardArr.length == 0` in Classic mode.
   - **In UNO-X mode:** Preserve UNO-X's Case A & Case B draw rules (draw pile remains tappable on human turn when legal per `UnoXRuleEngine`, including voluntary draw when holding playable cards, and Last Chance Draw inside `+2` challenge).
3. **Wild Colour Selection:**
   - Immediately after a human plays `Wild` or `Wild +4`, `WildColourOverlay` presents the 4 colour quadrants (`Red`, `Blue`, `Yellow`, `Green`). Single tap on a quadrant confirms the colour (`ChooseWildColourAction`) and closes the overlay.
4. **UNO / CALL Button (`button_call`):**
   - **Classic mode:** Displays the `CALL` badge near the human seat; tapping it during the declaration window (or when at 1 card) marks `CALLED` and plays the call sound.
   - **UNO-X mode:** Preserves UNO-X's existing hidden-timer `UNO!` button behaviour (`2500 ms` window).
5. **Input Locking & Animation Guard:**
   - Replicating `gameData.turn.action` / `gameData.turn.animating` / `gameData.turn.played` and existing `GameSessionController._lifecycleEpoch`:
     - All card taps and draw-pile taps are gated by `isHumanTurn && !isAnimating && !isPaused && !hasPendingOverlay`.
     - Rapid double-taps cannot submit duplicate `PlayCardAction` or `DrawCardAction` commands (protected by both UI input lock and engine `stateRevision`).
6. **Invalid Action Feedback:**
   - Tapping an unplayable card when it is the human's turn triggers a subtle horizontal shake (`±4 dp`) + invalid-action sound + optional light haptic, without mutating engine state.
   - Tapping the draw pile when voluntary draw is disallowed in Classic mode triggers a gentle shake / brief hint `"You have a playable card"` instead of silently failing.
7. **Pause, Restart & Exit:**
   - Top-right settings/menu button (`buttonSettings` style) opens quick controls (Sound, Music, Settings/Pause, Exit).
   - Exit / Restart displays a confirmation modal (`Are you sure?` with Confirm/Cancel) before discarding an active match.
