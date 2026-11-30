# Reference Asset Inventory

All assets inspected under `uno_web/uno_vertical/`.
**Licensing / Reuse Note:** No `LICENSE`, `NOTICE`, or attribution file is bundled inside `uno_web/`. Therefore, every original asset from `uno_web/uno_vertical/` is flagged **`Verify License / Commercial Rights Before Distribution`** — copied unaltered into `uno/assets/` for faithful local/prototype recreation while preserving original quality, transparency, and aspect ratios, with provenance tracked here. Unused secondary (`uno_vertical/uno/`) and unused multiplayer/social-share assets are excluded from the Flutter bundle to respect laptop & APK size constraints.

---

## 1. Root UI, Background & Tutorial Assets (`uno_vertical/assets/`)

| Asset | Original path | Type | Usage in original game | Flutter destination | Reuse status |
|---|---|---|---|---|---|
| `background_p.png` | `uno_vertical/assets/background_p.png` | PNG (`768×1024`) | Portrait tiled-diamond blue backdrop | `assets/images/background_p.png` | Verify license; used |
| `background.png` | `uno_vertical/assets/background.png` | PNG (`1280×768`) | Landscape backdrop | `assets/images/background.png` | Verify license; used (landscape) |
| `loader.png` | `uno_vertical/assets/loader.png` | PNG (`329×200`) | Preloader graphic | `assets/images/loader.png` | Verify license; optional/splash |
| `logo_p.png` | `uno_vertical/assets/logo_p.png` | PNG (`768×1024`) | Portrait title logo | `assets/images/logo_p.png` | Verify license; used |
| `logo.png` | `uno_vertical/assets/logo.png` | PNG (`1280×768`) | Landscape title logo | `assets/images/logo.png` | Verify license; used (landscape) |
| `button_play.png` | `uno_vertical/assets/button_play.png` | PNG (`253×78`) | Main menu Play button | `assets/images/button_play.png` | Verify license; used |
| `button_next.png` | `uno_vertical/assets/button_next.png` | PNG (`253×78`) | Options page 1 Next button | `assets/images/button_next.png` | Verify license; used |
| `button_start.png` | `uno_vertical/assets/button_start.png` | PNG (`253×78`) | Options page 2 Start button | `assets/images/button_start.png` | Verify license; used |
| `button_back.png` | `uno_vertical/assets/button_back.png` | PNG (`253×77`) | Tutorial Back button | `assets/images/button_back.png` | Verify license; used |
| `button_tutorial.png` | `uno_vertical/assets/button_tutorial.png` | PNG (`103×78`) | Options Tutorial (`?`) button | `assets/images/button_tutorial.png` | Verify license; used |
| `button_arrow_left.png` | `uno_vertical/assets/button_arrow_left.png` | PNG (`58×58`) | Stepper left arrow | `assets/images/button_arrow_left.png` | Verify license; used |
| `button_arrow_right.png` | `uno_vertical/assets/button_arrow_right.png` | PNG (`57×58`) | Stepper right arrow | `assets/images/button_arrow_right.png` | Verify license; used |
| `button_settings.png` | `uno_vertical/assets/button_settings.png` | PNG (`58×58`) | Top-right gear button | `assets/images/button_settings.png` | Verify license; used |
| `button_sound_on.png` | `uno_vertical/assets/button_sound_on.png` | PNG (`58×58`) | Sound muted state button (click to unmute) | `assets/images/button_sound_on.png` | Verify license; used |
| `button_sound_off.png` | `uno_vertical/assets/button_sound_off.png` | PNG (`58×58`) | Sound active state button (click to mute) | `assets/images/button_sound_off.png` | Verify license; used |
| `button_music_on.png` | `uno_vertical/assets/button_music_on.png` | PNG (`58×58`) | Music muted state button (click to unmute) | `assets/images/button_music_on.png` | Verify license; used |
| `button_music_off.png` | `uno_vertical/assets/button_music_off.png` | PNG (`57×58`) | Music active state button (click to mute) | `assets/images/button_music_off.png` | Verify license; used |
| `button_exit.png` | `uno_vertical/assets/button_exit.png` | PNG (`57×58`) | In-game exit trigger | `assets/images/button_exit.png` | Verify license; used |
| `button_confirm.png` | `uno_vertical/assets/button_confirm.png` | PNG (`253×77`) | Exit confirm button | `assets/images/button_confirm.png` | Verify license; used |
| `button_cancel.png` | `uno_vertical/assets/button_cancel.png` | PNG (`253×78`) | Exit cancel button | `assets/images/button_cancel.png` | Verify license; used |
| `button_continue.png` | `uno_vertical/assets/button_continue.png` | PNG (`253×78`) | Game Over Continue button | `assets/images/button_continue.png` | Verify license; used |
| `button_call.png` | `uno_vertical/assets/button_call.png` | PNG (`75×76`) | Call "1" (UNO) button | `assets/images/button_call.png` | Verify license; used |
| `button_called.png` | `uno_vertical/assets/button_called.png` | PNG (`75×76`) | Called "1" confirmation badge | `assets/images/button_called.png` | Verify license; used |
| `button_aim.png` | `uno_vertical/assets/button_aim.png` | PNG (`53×50`) | Special card target button | `assets/images/button_aim.png` | Verify license; used |
| `button_local.png`, `button_online.png`, `button_plus.png`, `button_minus.png`, `button_fullscreen.png`, `button_facebook.png`, `button_twitter.png`, `button_whatsapp.png` | `uno_vertical/assets/button_*.png` | PNG | Unused offline (`multiplayerSettings` / `shareEnable=false` / fullscreen disabled) | Not bundled | Excluded (unused offline) |
| `item_options.png` | `uno_vertical/assets/item_options.png` | PNG (`562×484`) | Options/Tutorial panel card | `assets/images/item_options.png` | Verify license; used |
| `item_number.png` | `uno_vertical/assets/item_number.png` | PNG (`291×61`) | White option value pill | `assets/images/item_number.png` | Verify license; used |
| `item_player_line.png` | `uno_vertical/assets/item_player_line.png` | PNG (`376×6`) | Player name/score underline | `assets/images/item_player_line.png` | Verify license; used |
| `item_colors.png` | `uno_vertical/assets/item_colors.png` | PNG (`800×100`) | 8-frame (`100×100`) color tile sprite sheet (`0..3` active, `4..7` dimmed) | `assets/sprites/item_colors.png` | Verify license; used |
| `item_color_bg.png` | `uno_vertical/assets/item_color_bg.png` | PNG (`288×310`) | Color picker panel backdrop | `assets/images/item_color_bg.png` | Verify license; used |
| `item_color_red.png` | `uno_vertical/assets/item_color_red.png` | PNG (`246×123`) | Unused (`loader.js` does not load it) | Not bundled | Excluded (unused) |
| `item_frozen.png` | `uno_vertical/assets/item_frozen.png` | PNG (`50×63`) | Frozen color indicator overlay | `assets/images/item_frozen.png` | Verify license; used |
| `item_arrow.png` | `uno_vertical/assets/item_arrow.png` | PNG (`38×38`) | Turn direction indicator arrow | `assets/images/item_arrow.png` | Verify license; used |
| `item_status.png` | `uno_vertical/assets/item_status.png` | PNG (`288×100`) | Short action status banner | `assets/images/item_status.png` | Verify license; used |
| `item_status_long.png` | `uno_vertical/assets/item_status_long.png` | PNG (`388×99`) | Wide action status banner | `assets/images/item_status_long.png` | Verify license; used |
| `item_instruction.png` | `uno_vertical/assets/item_instruction.png` | PNG (`273×42`) | Guide prompt pill | `assets/images/item_instruction.png` | Verify license; used |
| `item_target.png` | `uno_vertical/assets/item_target.png` | PNG (`69×70`) | Target lock reticle | `assets/images/item_target.png` | Verify license; used |
| `item_skip.png` | `uno_vertical/assets/item_skip.png` | PNG (`53×50`) | Skipped player icon | `assets/images/item_skip.png` | Verify license; used |
| `item_eliminated.png` | `uno_vertical/assets/item_eliminated.png` | PNG (`53×50`) | Eliminated player badge | `assets/images/item_eliminated.png` | Verify license; used |
| `item_score.png` | `uno_vertical/assets/item_score.png` | PNG (`388×249`) | Round score bottom frame | `assets/images/item_score.png` | Verify license; used |
| `item_score_top.png` | `uno_vertical/assets/item_score_top.png` | PNG (`376×287`) | Round score sliding header panel | `assets/images/item_score_top.png` | Verify license; used |
| `item_score_divide.png` | `uno_vertical/assets/item_score_divide.png` | PNG (`333×3`) | Score row separator | `assets/images/item_score_divide.png` | Verify license; used |
| `item_pop_p.png` | `uno_vertical/assets/item_pop_p.png` | PNG (`768×1024`) | Portrait popup dialog panel | `assets/images/item_pop_p.png` | Verify license; used |
| `item_pop.png` | `uno_vertical/assets/item_pop.png` | PNG (`1280×768`) | Landscape popup dialog panel | `assets/images/item_pop.png` | Verify license; used (landscape) |
| `item_tutorial_1..15.png` | `uno_vertical/assets/item_tutorial_1..15.png` | 15 PNGs (~`460×247`) | 15 How-to-Play slides (Classic + Special rules) | `assets/images/tutorial/item_tutorial_1..15.png` | Verify license; used |
| `icon_draw2.png`, `icon_reverse.png`, `icon_skip.png`, `icon_wild.png`, `icon_wilddraw4.png`, `icon_truesight.png`, `icon_oneforme.png`, `icon_devildeal.png`, `icon_charity.png`, `icon_targeteddraw2.png`, `icon_eliminatedplayer.png`, `icon_frozencolor.png` | `uno_vertical/assets/icon_*.png` | 12 PNGs (~`100–155px`) | Status banner icons for action, wild, and special cards | `assets/images/icons/icon_*.png` | Verify license; used |
| `theme_highlight.png` (root) | `uno_vertical/assets/theme_highlight.png` | PNG (`101×151`) | Unused duplicate of `themes1/theme_highlight.png` | Not bundled | Excluded (duplicate) |

---

## 2. Card Artwork (`uno_vertical/assets/themes1/`, `69` PNGs)

| Asset Group | Original path | Dimensions | Usage in original game | Flutter destination | Reuse status |
|---|---|---|---|---|---|
| `theme_front.png` | `uno_vertical/assets/themes1/theme_front.png` | `100×150` | Card back artwork | `assets/cards/theme_front.png` | Verify license; used |
| `theme_highlight.png` | `uno_vertical/assets/themes1/theme_highlight.png` | `100×150` | Playable/selectable card glow border | `assets/cards/theme_highlight.png` | Verify license; used |
| `theme_shadow.png` | `uno_vertical/assets/themes1/theme_shadow.png` | `101×151` | Card drop shadow | `assets/cards/theme_shadow.png` | Verify license; used |
| `theme_eliminated.png` | `uno_vertical/assets/themes1/theme_eliminated.png` | `101×151` | Eliminated card dark overlay | `assets/cards/theme_eliminated.png` | Verify license; used |
| `theme_{red,blue,yellow,green}_bg.png` | `uno_vertical/assets/themes1/theme_*_bg.png` | `100×150` (×4) | Colored card base layer | `assets/cards/theme_*_bg.png` | Verify license; used |
| `theme_{red,blue,yellow,green}_{0..9}.png` | `uno_vertical/assets/themes1/theme_*_0..9.png` | `100×150` (×40) | Number card face layers | `assets/cards/theme_*_0..9.png` | Verify license; used |
| `theme_{red,blue,yellow,green}_{draw,reverse,skip}.png` | `uno_vertical/assets/themes1/theme_*_{draw,reverse,skip}.png` | `100×150` (×12) | Colored action card layers | `assets/cards/theme_*_{draw,reverse,skip}.png` | Verify license; used |
| `theme_wild.png`, `theme_wilddraw.png` | `uno_vertical/assets/themes1/theme_wild*.png` | `100×150` (×2) | Classic wild & wild draw 4 faces | `assets/cards/theme_wild*.png` | Verify license; used |
| `theme_{truesight,oneforme,devildeal,charity,targeteddraw2,eliminatedplayer,frozencolor}.png` | `uno_vertical/assets/themes1/theme_*.png` | `100×150` (×7) | Special mode wild card faces | `assets/cards/theme_*.png` | Verify license; used |

---

## 3. Fonts & Audio (`uno_vertical/css/fonts/` & `assets/sounds/`)

| Asset | Original path | Type | Usage in original game | Flutter destination | Reuse status |
|---|---|---|---|---|---|
| `bpreplaybold-webfont.woff` / `.woff2` | `uno_vertical/css/fonts/bpreplaybold-webfont.woff*` | WOFF/WOFF2 | Primary UI font (`bpreplaybold`) | Convert/inspect or verify Flutter TTF compatibility (BPReplay is OFL/freeware — verify font load in Flutter) | Verify license & TTF conversion if needed |
| `music_game.mp3` + 20 `sound_*.mp3` | `uno_vertical/assets/sounds/*.mp3` | 21 MP3s | Looping BGM + 20 SFX events | `assets/audio/*.mp3` | Verify license; used |

---

## 4. Secondary Reference Assets (`uno_vertical/uno/`)

All 47 sprite PNG/JPGs (`cards.png`, `bg_*.jpg`, `draw_2.png`, `draw_4.png`, `change_color.png`, `shuffle_anim.png`, etc.), 8 `.ogg` sounds, and `RoundedMplus1c` font belong to the secondary Codethislab reference (`4 COLORS MULTIPLAYER`). They are **not** copied into `uno/assets/` because the primary `uno_vertical/` asset set provides complete, authentic visuals and sounds for every screen and card.
