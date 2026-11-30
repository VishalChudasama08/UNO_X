# Reference Control Specification

Source of truth: `uno_web/uno_vertical/js/game.js` (`buildGameButton()`, `createCard()`, `preparePlayers()`, `toggleColors()`, `toggleTargetPlayers()`) and `canvas.js`.

## 1. Global / Chrome Controls

| Control | Asset / Hit Area | Availability | Action |
|---|---|---|---|
| **Settings Gear** | `button_settings.png` (`58×58`) | Always visible (top-right) | `toggleOption()` — toggles `optionsContainer` visibility (Sound, Music, and in-game Exit). |
| **Sound Toggle** | `button_sound_off.png` / `button_sound_on.png` (`58×58`) | Inside `optionsContainer` | `toggleSoundMute(true/false)` — mutes/unmutes all SFX; swaps icon. |
| **Music Toggle** | `button_music_off.png` / `button_music_on.png` (`58×58`) | Inside `optionsContainer` | `toggleMusicMute(true/false)` — mutes/unmutes `musicGame`; swaps icon. |
| **Exit Button** | `button_exit.png` (`57×58`) | Inside `optionsContainer` only when `curPage == 'game'` | `togglePop(true); toggleOption();` — opens Exit Confirmation and closes settings dropdown. |

## 2. Main Menu Controls (`curPage == 'main'`)
- **Play (`button_play.png`, `253×78`):** Plays `soundButton`, navigates to `goPage("options")`. *(Local/Online buttons are hidden when `multiplayerSettings` is absent.)*

## 3. Options & Tutorial Controls (`curPage == 'options'`)
- **Page 1:**
  - `buttonPlayersL` / `buttonPlayersR` (`58×58` / `57×58`): Decrement/increment players clamped `[2, 4]`.
  - `buttonPointsL` / `buttonPointsR`: Step goal score index clamped `[0, 4]` (`[100, 200, 300, 400, 500]`).
  - `buttonTypeL` / `buttonTypeR`: `false` = `CLASSIC`, `true` = `SPECIAL`.
  - `buttonNext` (`253×78`): Switches to Options Page 2 (`toggleCardsOptions(2)`).
  - `buttonTutorial` (`103×78`): Opens Tutorial (`toggleCardsOptions(3)`), remembering `gameData.lastOption` (`1` or `2`).
- **Page 2:**
  - `buttonThemeL` / `buttonThemeR`: Steps `themeIndex` clamped `[0, themes_arr.length - 1]` (only `themes1` exists -> `0`).
  - `buttonStart` (`253×78`): Calls `goPage("game")` and begins dealing.
  - `buttonTutorial` (`103×78`): Opens Tutorial (`toggleCardsOptions(3)`).
- **Page 3 (Tutorial):**
  - `buttonTutorialL` / `buttonTutorialR`: Steps `gameData.tutorial` clamped `[1, 15]`; left arrow hidden on page 1, right arrow hidden on page 15.
  - `buttonBack` (`253×77`): Returns to `gameData.lastOption` (`1` or `2`).

## 4. In-Game Controls (`curPage == 'game'`)

### 4.1 Input Locking Gates
Card taps on the human player's hand or draw pile (`createCard` click listener, `game.js:1212-1247`) are ignored unless **all** of the following hold:
1. `gameData.turn.action == true` (set `1.0s` after `displayPlayerTurn()` via `playerReadyAction()`, or immediately after forced `continuePlay` draw).
2. `gameData.turn.animating == false` (no card draw animation in progress).
3. `gameData.turn.played == false` (player has not already played a card this turn).
4. `checkIsPlayer(gameData.player)` is `true` (`gameData.player == 0` in single-player).

### 4.2 Card & Draw Pile Tap Dispatch
Inside the card click handler when unlocked:
1. **Charity Card Selection (`gameData.turn.giveCard == true`):** Tapping **any** card in the human player's hand calls `giveCardToPlayer(cardIndex)` (transfers card to `targetPlayer`, decrements `giveCards`).
2. **Draw Pile Tap (`gameData.turn.drawCard == true && card.x < 0 && !card.cardDeal`):** Only enabled when human has **no playable cards** in hand and `drawCount == 0`. Increments `drawCount` and calls `drawPlayerCard(false)`. Note: only the top draw-pile card is visible and has `toggleCardAction(thisCard, true)` + blinking highlight.
3. **Hand Card Play (`card.cardDeal == true`):** Checks `checkMatchCard(cardIndex)`. If legal, calls `discardPlayerCard(cardIndex, false)` (single tap plays immediately — no drag-to-discard or two-tap confirm).

### 4.3 UNO Call Button (`buttonCall`, `75×76`)
- Visible at human player's seat (`$.players["call0"]`) throughout the round (faded to `alpha = 0` temporarily while `skip` or `target` overlay occupies the slot).
- Tap handler (`game.js:1394-1403`): Only responds if `$.players[0].cards.length == 1`. Plays `soundCall`, shows `buttonCalled` (`called0`) with `animateFocus`.

### 4.4 Wild Color Picker (`$.colors[0..3]`)
- Shown when human plays `wild`, `wilddraw4`, or `frozencolor`.
- Clicking any of the 4 color tiles (`red`, `blue`, `yellow`, `green`) sets `gameData.match.value = 0`, `gameData.match.color = gameData.colors[n]`, hides picker, calls `getMatchDetail()`, and calls `checkRoundEnd()`.

### 4.5 Special Card Target Aim (`$.players["aim" + n]`, `53×50`)
- Shown on all **active opponent** seats (`n != gameData.player && $.players[n].active`) when human plays `truesight`, `charity`, `targeteddraw2`, or `eliminatedplayer` (or `swapcards` if configured).
- Single tap on an opponent's blinking `buttonAim` triggers `soundCall`, `toggleTargetIcon(n)`, and dispatches the special card's effect (`revealPlayerCards`, `choosePlayerCards`, `removePlayers`, or `targetedPlayerDraw`).

## 5. Dialog & Result Controls
- **Exit Confirmation (`confirmContainer`):**
  - `buttonConfirm` (`253×77`): Plays `soundButton`, closes popup, stops audio/game, returns to `main`.
  - `buttonCancel` (`253×78`): Plays `soundButton`, closes popup, resumes game.
- **Game Over (`resultContainer`):**
  - `buttonContinue` (`253×78`): Plays `soundButton`, returns to `main`.
