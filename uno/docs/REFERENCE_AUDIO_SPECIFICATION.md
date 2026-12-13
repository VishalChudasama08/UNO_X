# Reference Audio Specification

Authoritative source: `uno_web/uno_vertical/js/loader.js` (`161-190`), `js/sound.js` (`1-266`), and `js/game.js`.

---

## 1. Audio Architecture in Original Game

- **Playback engine:** `createjs.Sound` (WebAudio with HTMLAudio fallback).
- **Overlap model:** Each `playSound(soundName)` call spawns an independent sound instance tracked in `soundPushArr` (`soundID++`), allowing **concurrent overlapping SFX** (e.g., rapid sequential `soundCardDeal` + `soundCardFlip` during initial deal).
- **Mute state:** Separate `soundMute` (SFX) and `musicMute` (BGM) flags toggled via `buttonSoundOn/Off` and `buttonMusicOn/Off`.
- **Lifecycle handling:**
  - `visibilitychange` (hidden) / `window.blur`: mutes music (`toggleMusicInMute(true)`) and pauses `TweenMax`; `window.blur` also mutes SFX.
  - `visibilitychange` (visible) / `window.focus`: restores music/SFX unmuted state ONLY if their respective UI mute icons are not active (`!buttonMusicOn.visible`, `!buttonSoundOn.visible`).
- **BGM behavior:** `playMusicLoop("musicGame")` starts on entering `'main'` (`goPage('main')`) and loops continuously across `'main'`, `'options'`, `'game'`, and `'result'` (until muted by user or backgrounded). *Note: Web browser autoplay deferral (`pendingMusicLoop`) in `sound.js` is unnecessary in native Flutter, where music can start immediately if unmuted.*

---

## 2. Complete Sound Asset -> Event Mapping (`21` files)

| Sound ID | Original File | Type | Trigger Locations in `game.js` |
|---|---|---|---|
| `musicGame` | `assets/sounds/music_game.mp3` | Looping BGM | `goPage('main')` via `playMusicLoop("musicGame")`; stays active across all screens. |
| `soundButton` | `assets/sounds/sound_click.mp3` | One-shot SFX | Every UI button click (`Play`, `Players L/R`, `Points L/R`, `Type L/R`, `Theme L/R`, `Tutorial L/R`, `Next`, `Tutorial`, `Back`, `Start`, `Continue`, `Confirm`, `Cancel`). |
| `soundCardShuffle` | `assets/sounds/sound_card_shuffle.mp3` | One-shot SFX | `prepareCards()` (round start) and `toggleRoundScore()` (end-of-round card gather). |
| `soundCardDeal` | `assets/sounds/sound_card_deal.mp3` | Overlapping SFX | `dealPlayerCard()` (on each card deal tween start), `drawPlayerCard()` (draw card tween start), `showDiscardCard()` (card played/flipped to discard), `autoGiveCardToPlayer()` (CPU Charity transfer). |
| `soundCardFlip` | `assets/sounds/sound_card_flip.mp3` | Overlapping SFX | `flipOptionCard()` (Options page 2 theme preview), `flipCard()`, `flipCardCover()` (deal reveal, draw reveal, True Sight reveal/hide, round-end reveal/reset). |
| `soundCardDraw` | `assets/sounds/sound_card_draw.mp3` | Preloaded SFX | Loaded in `loader.js:165`; not directly invoked in `game.js` (can be reserved/unused to keep parity). |
| `soundAlert` | `assets/sounds/sound_alert.mp3` | One-shot SFX | `highlightPlayer(true)` when a player's active turn begins. |
| `soundAction` | `assets/sounds/sound_action.mp3` | One-shot SFX | `showGameStatus(con)` when displaying special/action card status banner (`draw2`, `reverse`, `skip`, `wild`, `wilddraw4`, and all 7 specials). |
| `soundWarning` | `assets/sounds/sound_warning.mp3` | One-shot SFX | `showGameStatus('penalty')` (penalty alert banner). |
| `soundWinner` | `assets/sounds/sound_winner.mp3` | One-shot SFX | `showGameStatus('emptycards')` and `showGameStatus('nomoreplayers')` on round victory. |
| `soundPoint` | `assets/sounds/sound_point.mp3` | One-shot SFX | `toggleRoundScore(true, ...)` when the round score summary panel opens. |
| `soundRound` | `assets/sounds/sound_round.mp3` | Preloaded SFX | Loaded in `loader.js:168`; not directly invoked in `game.js`. |
| `soundResult` | `assets/sounds/sound_result.mp3` | One-shot SFX | `goPage('result')` when the final `GAME OVER` screen opens. |
| `soundColor` | `assets/sounds/sound_color.mp3` | One-shot SFX | `getMatchDetail()` whenever `gameData.match.color` changes (and `!frozenColor`). |
| `soundColorPick` | `assets/sounds/sound_color_pick.mp3` | Rapid One-shot SFX | `loopAutoColors()` on each `0.1s` step as CPU roulette cycles colors. |
| `soundCall` | `assets/sounds/sound_call.mp3` | One-shot SFX | Human clicking `buttonCall`, CPU auto-calling UNO at 1 card, or human clicking `buttonAim` target. |
| `soundTarget` | `assets/sounds/sound_target.mp3` | One-shot SFX | `toggleTargetIcon(playerIndex)` when target reticle slams onto chosen opponent. |
| `soundFreeze` | `assets/sounds/sound_freeze.mp3` | One-shot SFX | `getMatchDetail()` when `frozenPick` activates `itemFrozen`. |
| `soundEliminated` | `assets/sounds/sound_eliminated.mp3` | One-shot SFX | `removePlayers(playerIndex)` when an opponent is eliminated. |
| `soundDirection` | `assets/sounds/sound_direction.mp3` | One-shot SFX | `toggleArrowTurn()` when direction is clockwise (`!reverse`). |
| `soundDirectionReverse` | `assets/sounds/sound_direction_reverse.mp3` | One-shot SFX | `toggleArrowTurn()` when direction is counter-clockwise (`reverse`). |

---

## 3. Native Flutter Audio Requirements & Implementation

- **Offline playback (`audioplayers`):**
  - `1` dedicated looping music player (`ReleaseMode.loop`, `PlayerMode.mediaPlayer`, `AndroidAudioFocus.gain`, `AndroidContentType.music`, `AndroidUsageType.game`) never shared with SFX or stopped by SFX code.
  - Global default context (`AudioPlayer.global.setAudioContext`) and all SFX players set to non-exclusive mixing (`AndroidAudioFocus.none`, `AndroidContentType.sonification`, `AndroidUsageType.game`, iOS `mixWithOthers`) so rapid SFX never trigger audio-focus loss on background music.
  - Fixed `8`-slot lazy SFX pool (`6` `PlayerMode.lowLatency` slots with explicit pre-reuse release for short SFX `<= 1.5s`, plus `2` `PlayerMode.mediaPlayer` overflow/fanfare slots for `action`, `point`, `round`, `winner`, `result`), preloaded via `AudioCache.instance.loadAll` when SFX is enabled.
  - Synchronous `inFlight` reservation + duration-window tracking without polling timers ensures concurrent SFX never interrupt each other until pool exhaustion, when only the oldest busy SFX slot is recycled.
- Separate persisted `musicEnabled`, `sfxEnabled`, `musicVolume` (`0.0–1.0`), `sfxVolume` (`0.0–1.0`) settings.
- Observe `WidgetsBindingObserver.didChangeAppLifecycleState` to suspend both music and active SFX on `paused`/`inactive`/`hidden`/`detached` and resume music on `resumed` only when enabled and active.
- Testable via `AudioBackend` / `NoOpAudioBackend` seam (`enableAudio: false` in tests).
