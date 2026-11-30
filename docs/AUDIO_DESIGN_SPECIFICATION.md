# Audio Design Specification

**Primary Reference:** `uno_web/uno_vertical/js/sound.js`, `js/loader.js`, `js/game.js`, `assets/sounds/*.mp3`  
**Secondary Reference:** `uno_web/uno_vertical/uno/js/main.js`, `uno/sounds/*.ogg`

> [!IMPORTANT]
> None of the extracted `.mp3` or `.ogg` files from `uno_web/` will be packaged into the Flutter app. All durations and trigger points below were measured directly from the reference source to design **original, license-clean synthesized offline WAV audio assets** generated directly inside `uno_x/assets/audio/`.

---

## 1. Reference Sound-Event Inventory & Measured Durations

### 1.1 Candidate A (`uno_vertical/assets/sounds/*.mp3` + `js/game.js`)
| Reference ID | Trigger in `game.js` / `canvas.js` | Measured Duration | Sound Character & Purpose | Category | Original Flutter Replacement (`assets/audio/`) |
|---|---|---|---|---|---|
| `soundButton` (`sound_click.mp3`) | Any menu/setup/modal button press | `0.216 s` | Crisp short tactile click | UI | `sfx_button_click.wav` (`~90 ms`) |
| `soundCardDeal` (`sound_card_deal.mp3`) | Initial deal, draw card flight, discard card flight | `0.240 s` | Light papery card slide/snap | Gameplay | `sfx_card_deal.wav` (`~140 ms`) |
| `soundCardFlip` (`sound_card_flip.mp3`) | Card flip (`flipCard`, `flipCardCover`, option card preview) | `0.744 s` | Soft crisp flutter/whoosh | Gameplay | `sfx_card_flip.wav` (`~180 ms`) |
| `soundCardDraw` (`sound_card_draw.mp3`) | Registered in `loader.js` | `0.360 s` | Quick draw rustle | Gameplay | `sfx_card_draw.wav` (`~150 ms`) |
| `soundCardShuffle` (`sound_card_shuffle.mp3`) | Round reset / draw-pile recycle | `0.912 s` | Rapid riffle cascade | Gameplay | `sfx_card_shuffle.wav` (`~550 ms`) |
| `soundColor` (`sound_color.mp3`) | Active colour change (`getMatchDetail`) | `0.600 s` | Rising harmonic chime | Gameplay | `sfx_color_change.wav` (`~320 ms`) |
| `soundColorPick` (`sound_color_pick.mp3`) | CPU wild colour cycling tick | `0.264 s` | Short bright marimba tick | Gameplay | `sfx_color_tick.wav` (`~110 ms`) |
| `soundDirection` (`sound_direction.mp3`) | Clockwise turn arrow sweep (`toggleArrowTurn`) | `0.696 s` | Smooth upward whoosh | Gameplay | `sfx_direction.wav` (`~280 ms`) |
| `soundDirectionReverse` (`sound_direction_reverse.mp3`) | Counter-clockwise reverse (`toggleArrowTurn`) | `0.456 s` | Pitch-bending reverse sweep | Gameplay | `sfx_reverse.wav` (`~300 ms`) |
| `soundAction` (`sound_action.mp3`) | Action status banner (`Skip`, `Reverse`, `+2`, `Wild`, `+4`) | `1.992 s` | Punchy brass/synth accent | Gameplay | `sfx_special_action.wav` (`~420 ms`) |
| `soundCall` (`sound_call.mp3`) | Human/CPU UNO/CALL trigger | `1.056 s` | Energetic two-tone fanfare ping | Gameplay | `sfx_uno_call.wav` (`~450 ms`) |
| `soundAlert` (`sound_alert.mp3`) | Active player turn highlight (`highlightPlayer`) | `0.792 s` | Subtle soft notification chime | Gameplay | `sfx_turn_cue.wav` (`~200 ms`) |
| `soundWarning` (`sound_warning.mp3`) | Penalty / invalid / UNO missed warning | `1.464 s` | Low double-buzz alert tone | Feedback | `sfx_warning.wav` (`~340 ms`) |
| `soundPoint` (`sound_point.mp3`) | Round summary score reveal (`toggleRoundScore`) | `1.512 s` | Warm ascending score arpeggio | Results | `sfx_round_score.wav` (`~650 ms`) |
| `soundWinner` (`sound_winner.mp3`) | Round/player empty hand win (`showGameStatus`) | `3.216 s` | Bright major triad fanfare | Results | `sfx_win_fanfare.wav` (`~1.2 s`) |
| `soundResult` (`sound_result.mp3`) | Match complete Game Over screen (`goPage('result')`) | `5.400 s` | Celebratory closing chord | Results | `sfx_match_result.wav` (`~1.5 s`) |
| `musicGame` (`music_game.mp3`) | Background loop (`goPage('main')`, muted on blur/hidden) | `34.630 s` | Light upbeat lounge/card-table loop | Music | `music_table_loop.wav` (original `~16 s` seamless loop, quiet/optional) |

*(Note: Candidate A also contains `sound_eliminated.mp3`, `sound_freeze.mp3`, `sound_target.mp3`, `sound_round.mp3` used for its Special mode cards; UNO-X `Skip Everyone` and `+2` stack cues map cleanly onto `sfx_special_action.wav` / `sfx_warning.wav`.)*

### 1.2 Candidate B Comparison (`uno/sounds/*.ogg`)
- Uses 8 `.ogg` clips: `click.ogg` (`0.286 s`), `card.ogg` (`0.546 s`), `card_dealing.ogg` (`0.549 s`), `change_color.ogg` (`9.900 s`), `snap.ogg` (`1.149 s`), `special_card.ogg` (`4.545 s`), `game_over.ogg` (`1.254 s`), `soundtrack.ogg` (`34.630 s`).
- Notably reinforces keeping **card placement/deal** crisp (`~140–200 ms`), **shuffle** rhythmic, and **victory** distinct from regular round turns.

---

## 2. Flutter Offline Audio Architecture

### 2.1 Package Selection
- Add **`audioplayers`** (compatible with Flutter `3.47.7` / Dart `3.13.5` and Android `minSdk = 24`, fully offline via `AssetSource` with no network requirement).
- Verify `flutter pub get` and Android release build compatibility during Phase F (and on the real USB Android phone).

### 2.2 Audio Service Design (`GameAudioService` / Upgrading `FeedbackService`)
- **Channels / Players:**
  - Dedicated looping `AudioPlayer` for **Background Music** (`musicEnabled`, `musicVolume` `0.0–1.0`, `ReleaseMode.loop`).
  - Pooled short SFX `AudioPlayer` instances (e.g., 4–6 lightweight players round-robin) so rapid deal/flip/click events play smoothly without cutting off or stacking noisy distortion.
- **Semantic Sound Events (`SoundEffect` enum):**
  - `buttonClick`, `modeSelect`, `cardSelect`, `cardPlay`, `cardDeal`, `cardDraw`, `cardFlip`, `cardShuffle`, `wildColor`, `specialAction`, `penaltyWarning`, `directionReverse`, `unoCall`, `turnCue`, `roundWin`, `matchVictory`, `matchDefeat`, `invalidAction`.
- **Lifecycle & Safety:**
  - Automatically pause music and suppress queued SFX on `AppLifecycleState.paused` / `inactive` / `hidden` / `detached`.
  - Resume music on `AppLifecycleState.resumed` only if `musicEnabled` and not muted.
  - Wrap all `AudioPlayer` calls in `try/catch` so missing/unavailable audio platforms (e.g., `flutter test` headless widget tests!) never throw or hang tests.
  - Provide an injectable/no-op `AudioBackend` seam for unit & widget tests so automated tests verify exact sound-event triggers, mute gating, and volume independence deterministically without platform plugins.

### 2.3 Settings & Persistence
- Extend `AppSettings` (`uno_x/lib/presentation/settings/app_settings.dart`) with:
  - `musicEnabled` (`bool`, default `true`)
  - `musicVolume` (`double`, default `0.35` — kept gentle beneath SFX)
  - `sfxEnabled` (`bool`, default `true`)
  - `sfxVolume` (`double`, default `0.85`)
  - `hapticsEnabled` (`bool`, existing, default `true`)
  - `animationsEnabled` (`bool`, existing, default `true`)
  - `preferredGameMode` (`GameMode`, default `GameMode.unoX` or user's last selection)
- Persist cleanly via existing `MethodChannel("com.example.uno_x/settings")` -> Android `SharedPreferences`.
