# Reference Parity Report

**Primary Reference:** `uno_web/uno_vertical/index.html` (*Four Colors* v1.0)  
**Secondary Reference:** `uno_web/uno_vertical/uno/index.html` (*4 COLORS MULTIPLAYER*, inspected for animation comparison)  
**Target Implementation:** `uno/` (Native Flutter/Dart, no WebView)

---

## 1. Screen & Visual Parity

| Screen / Element | Reference (`uno_vertical`) | Flutter (`uno/`) | Verification |
|---|---|---|---|
| **Backdrop** | `background_p.png` (`768×1024`) `cover` behind stage | `Image.asset('assets/images/background_p.png', fit: BoxFit.cover)` | Verified on `VG45XKGMSKXSZTDI` (`1080×2400`) |
| **Main Menu** | `logo_p.png` + `button_play.png` at `73%` height | Exact `MainMenuScreen` layout & `bpreplaybold` typography | Screenshot verified (`01_main_menu.png`) |
| **Settings HUD** | Top-right `button_settings.png`, vertical `Sound` / `Music` / `Exit` | Exact `SettingsHud` + compact volume sliders inside open drawer | Screenshot verified (`07_settings.png`) |
| **Options Page 1** | `item_options.png`, Players (`2–4`), Goal (`100–500`), Mode (`CLASSIC`/`SPECIAL`) | Exact `OptionsScreen` Page 1 steppers & `item_number.png` pills | Screenshot verified (`02_options1.png`) |
| **Options Page 2** | `1.3×` flipping preview card + theme arrows + `START` + `?` | `UnoCardWidget` `400ms` flip animation + `button_start.png` | Screenshot verified (`04_options2.png`) |
| **Tutorial (1–15)** | `"HOW TO PLAY?"`, `"[n]/15"`, `item_tutorial_1..15.png`, `BACK` | All 15 slides with exact left/right bounds & `BACK` | Screenshot verified (`03_tutorial.png`) |
| **Game Table** | 2/3/4 seat positions (`84% / 16% / 17% / 83%`), `cardSpace=50`, `maxW=300`, `maxH=500`, `item_colors`, `item_frozen`, `item_arrow`, `item_player_line`, `button_call/called` | Exact `GameScreen` + `PlayerSeatChrome` + `UnoCardWidget` | Screenshots verified (`06_game_fixed.png`, `09_played.png`) |
| **Overlays** | `ColorPickerOverlay`, `ActionStatusBanner`, `GuidePill`, `ScoreBoardOverlay`, `ExitDialog` | All implemented with original PNGs + seamless outer scrim on taller phones | Screenshot verified (`08_exit.png` + outer scrim fix) |
| **Result Screen** | `item_pop_p.png`, `"GAME OVER"`, animated `#FF7F0B` score, `CONTINUE` | `ResultScreen` with `500ms` score count-up & `CONTINUE` | Widget-tested (`gameplay_widget_test.dart`) |

---

## 2. Gameplay, Rules & CPU Parity

- **CLASSIC (`108` cards) & SPECIAL (`115` cards) modes:** Implemented identically to `buildCards()` and `checkDiscardCard()` (`game.js:1034-1098, 2199-2301`), including all 7 Special Wilds (`truesight`, `oneforme`, `devildeal`, `charity`, `targeteddraw2`, `eliminatedplayer`, `frozencolor`).
- **Opening Card Exclusion:** `wilddraw4` and all 7 specials are re-drawn on initial flip (`excludesFirstDiscard`).
- **Turn & Queue Engine:** Exact `checkRoundEnd()` and `nextPlayerTurn()` priority chain, including 2-player Reverse acting as Skip, `devildeal` 3-step queue, `targeteddraw2` `continuePlay`, and `frozencolor` lock until caster's next turn.
- **CPU AI:** Uniform random legal card choice, `1.5s` think delay (`0.2s` post-draw), hand-color selection, fewest-cards opponent targeting, and random 2-card Charity selection.
- **Audio:** All 21 original `.mp3` files mapped via `AudioService` with looping `music_game.mp3`, 6-player overlapping SFX pool, lifecycle pause/resume, and `SharedPreferences` persistence.
