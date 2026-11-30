# Reference Visual Analysis

## 1. Authoritative Reference & Viewport Model

- **Primary reference:** `uno_web/uno_vertical/index.html` (*Four Colors* v1.0, CreateJS + TweenMax).
- **Secondary reference:** `uno_web/uno_vertical/uno/index.html` (*4 COLORS MULTIPLAYER*, Codethislab, CreateJS + Howler, landscape-only `1920×1080`).

### 1.1 Coordinate Spaces (`uno_vertical/js/main.js` & `canvas.js`)

The primary reference switches dynamically between two logical stage sizes:

| Orientation | `stageW × stageH` | Safe `contentW × contentH` | Aspect Ratio |
|---|---|---|---|
| **Portrait (Primary Mobile Target)** | `768 × 1024` | `576 × 900` | `3:4` (`0.75`) |
| **Landscape (Secondary)** | `1280 × 768` | `1024 × 576` | `5:3` (`1.667`) |

Scaling in `resizeGameFunc()` fits `contentW × contentH` inside the viewport without cropping safe content while allowing `stageW × stageH` bleed to fill edge-to-edge; `offset.x` and `offset.y` track the cropped edge inset so corner HUD buttons stay inside the visible area:
- `buttonSettings.x = (canvasW - offset.x) - 50`, `buttonSettings.y = offset.y + 45`
- Vertical dropdown spacing below `buttonSettings`: `distanceNum = 65`.

### 1.2 Background & Typography
- **Background:** `css/main.css` renders `assets/background_p.png` (`768×1024`, deep navy geometric diamond-tile pattern `#0E6BDD` fallback, `background-size: cover`) behind the transparent stage (`bg.visible = false; bgP.visible = false;` in `changeCanvasViewport`).
- **Primary font:** `bpreplaybold` (`css/fonts/bpreplaybold-webfont.woff2` / `.woff`).
- **Palette:**
  - Table / panel blue gradient: `#0E6BDD` / `#0070EC` / `#0A55B2` with light gray/silver rounded outer borders.
  - Accent highlight orange (winner / score): `#FF7F0B`.
  - Card & active-color palette: Red, Blue (`#0e6bdd` UI accent), Yellow, Green.
  - Text on dark/blue panels: `#FFFFFF`; text inside white option pills (`item_number.png`): `#0E6BDD`.

---

## 2. Screen-by-Screen Composition (Portrait `768×1024` Primary)

### 2.1 Preloader (`#mainLoader`)
- Centered `assets/loader.png` (`329×200`) above white `35px bpreplaybold` percentage text (`0%`–`100%`) over `background_p.png`.

### 2.2 Main Menu (`curPage == 'main'`)
- **Logo:** `assets/logo_p.png` (`768×1024` full-canvas centered composition featuring yellow `"PLAY"` ribbon, bold white `"FOUR COLORS"` stacked text with drop shadow, and 2×2 glossy Red/Blue/Yellow/Green rounded squares).
- **Play button:** `assets/button_play.png` (`253×78`) centered at `(canvasW/2, canvasH * 0.73)` (`384, 747.5` in `768×1024`).
- *(Unused multiplayer branch in `canvas.js`: `buttonLocal` at `y = 0.73`, `buttonOnline` at `y = 0.83`; disabled because `multiplayerSettings` is not loaded in `index.html`.)*
- **Top-right HUD:** `buttonSettings` (`58×58`) at `(canvasW - offset.x - 50, offset.y + 45)`. Expanding opens `optionsContainer` vertically downward (`+65px` sound toggle, `+130px` music toggle).

### 2.3 Options & Tutorial Screens (`curPage == 'options'`)
Centered `cardsOptionsContainer` at `(canvasW/2, canvasH/2)` using `assets/item_options.png` (`562×484`):

- **Options Page 1 (`toggleCardsOptions(1)`):**
  - Title: `"OPTIONS"` (`60px bpreplaybold`, white, `y = -150`).
  - Row 1 (`y = -90`): `item_number.png` (`291×61`) showing `"[N] PLAYERS"` (`28px`, `#0e6bdd`) flanked by `buttonArrowLeft` / `buttonArrowRight` at `x = ±190`.
  - Row 2 (`y = -5`): `item_number.png` showing `"GOAL [N]PTS"` (`100–500`) flanked by left/right arrows at `x = ±190`.
  - Row 3 (`y = +80`): `item_number.png` showing `"CLASSIC"` or `"SPECIAL"` flanked by left/right arrows at `x = ±190`.
  - Bottom (`y = +180`): `buttonNext` (`253×78`) at `x = -50`, `buttonTutorial` (`103×78`) at `x = +140`.
- **Options Page 2 — Card Theme Preview (`toggleCardsOptions(2)`):**
  - Title: `"OPTIONS"` (`y = -150`).
  - Center: Scaled `1.3×` random card from `themes1` (`100×150` base -> `130×195`) flipping from back (`theme_front.png`) to face, flanked by `buttonThemeL` (`x = -120`) and `buttonThemeR` (`x = +120`). *(Note: `themes_arr` currently contains 1 theme, `themes1`.)*
  - Bottom (`y = +180`): `buttonStart` (`253×78`) at `x = -50`, `buttonTutorial` (`103×78`) at `x = +140`.
- **Options Page 3 — Tutorial (`toggleCardsOptions(3)`):**
  - Header (`y = -150`): `"HOW TO PLAY?"` (`40px`, left-aligned `x = -220`) and `"[page]/15"` (`40px`, right-aligned `x = +220`).
  - Center: `item_tutorial_1..15.png` (~`460×247`) flanked by `buttonTutorialL` (`x = -270`) and `buttonTutorialR` (`x = +270`) (hidden at page 1 / page 15).
  - Bottom (`y = +180`): `buttonBack` (`253×77`) at `x = 0`.

### 2.4 Gameplay Table (`curPage == 'game'`)
Centered play piles at `(canvasW/2, canvasH/2)`:
- **Draw Pile:** Centered at `x = -cardW/2` (`-50`), `y = 0` relative to `cardsContainer` (`334, 512` on `768×1024`). Only top draw card is visible (face-down `theme_front.png`).
- **Discard Pile:** Centered at `x = +cardW/2` (`+50`), `y = 0` (`434, 512`), face-up.
- **Active Color & Frozen Indicator:**
  - Portrait: `itemColors` (70% scale of `100×100` -> `70×70`) and `itemFrozen` (`50×63` @ `0.7×`) at `(canvasW/2, canvasH/2 - 120)`.
  - Landscape: `(canvasW/2 + 150, canvasH/2)`.
- **Player Seats (`resizeGameLayout()` in Portrait):**
  - **2 Players:** `[Bottom (P1 human), Top (P2 CPU)]`
  - **3/4 Players (`positionArr = [0, 2, 1, 3]`):** `[Bottom (P1), Left (P2), Top (P3), Right (P4)]`
  - Coordinates in Portrait (`768×1024`):
    - Bottom (`dir="bottom"`): `(50% W, 84% H)` = `(384, 860)`, horizontal `rotation = 0°`.
    - Top (`dir="top"`): `(50% W, 16% H)` = `(384, 164)`, horizontal `rotation = 180°`.
    - Left (`dir="left"`): `(17% W, 50% H)` = `(130.6, 512)`, vertical `rotation = +90°`.
    - Right (`dir="right"`): `(83% W, 50% H)` = `(637.4, 512)`, vertical `rotation = -90°`.
- **Per-Player Seat Chrome (`positionPlayerCards`):**
  - `stats` bar (`item_player_line.png`, `376×6` divider, `18px` name on left, `22px` `"[N]PTS"` on right; inverted for top/right seats) offset `gapY = cardH/2 + 15 = 90px` inward toward table center; rotated `90°` on left, `-90°` on right. Inactive turn seats dim to `alpha = 0.5`; active turn seat has `alpha = 1.0` and blinking player name.
  - Action badge slot (`call` / `called` / `aim` / `target` / `skip` / `eliminated`) positioned `gapY + 20 = 110px` inward from seat center.
  - Direction arrow (`item_arrow.png`, `38×38`): Portrait offsets `arrowTopBottom = 250px` (horizontally left of bottom / right of top), `arrowLeftRight = 350px` (vertically above left / below right).
- **Card Composition (`createCard`, `100×150` logical base):**
  1. `cardShadow` (`101×151`, offset `+5, +5`)
  2. Card body: if face-down -> `theme_front.png`; if face-up -> `theme_{color}_bg.png` (when colored) + face graphic (`theme_{color}_{num|draw|reverse|skip}.png`, `theme_wild*.png`, or `theme_<special>.png`).
  3. `cardHighlight` (`100×150` glow border, blinks when card is playable or selectable).
  4. `cardEliminated` (`101×151`, shown on eliminated players' cards in SPECIAL mode).
- **Hand Overlap (`getPlayerCardPosition`):**
  - Default `cardSpace = 50px`. In Portrait, `maxW = 300px` (horizontal hands) and `maxH = 500px` (vertical hands); if `(totalCards - 1) * 50 > maxW/maxH`, `gap = max / (totalCards - 1)`.

### 2.5 In-Game Overlays & Popups
- **Color Picker (`colorsContainer`, centered at `canvasW/2, canvasH/2`):** `item_color_bg.png` (`288×310`), 2×2 grid of `100×100` tiles from `item_colors.png` at `(±55, ±55)` inside `colorsInnerContainer` (`y = -20`), `"PICK COLORS"` / `"PICKING COLORS"` (`26px`, `y = +127`).
- **Action Status Banner (`statusContainer`, centered at `canvasW/2, canvasH/2`):** `item_status.png` (`288×100`) or `item_status_long.png` (`388×99`, used when text width > 260px), `icon_*.png` above (`y = -15`), `statusPlayerTxt` (`26px`, `y = -24`), `statusTxt` (`<=25px`, `y = +16`).
- **Guide Pill (`guideContainer`, `canvasW/2, canvasH * 0.60`):** `item_instruction.png` (`273×42`) with `<=20px` white uppercase prompt (`"TARGET A PLAYER"`, `"SELECT TWO CARDS"`, etc.).
- **Round Score Panel (`cardScoreContainer`, centered at `canvasW/2, canvasH/2`):** `item_score_top.png` (`376×287`, masked above) + `item_score.png` (`388×249`), `"GOAL POINT ([N]PTS)"` (`23px`), `item_score_divide.png` (`333×3`), rows of player names & scores (winner row in `#FF7F0B` blinking with `(+[N]PTS)`), and `roundStatusTxt` at `y = +97` (`"YOU WIN THIS ROUND"`, `"YOU LOSE THIS ROUND"`, `"YOU WIN THE GAME"`, or `"[NAME] WIN THE GAME"`).
- **Exit Confirmation (`confirmContainer`):** `item_pop_p.png` (`768×1024`), `"EXIT GAME"` (`60px`, `y = 40% H`), `"Are you sure you want\nto quit game?"` (`40px`, `y = 48% H`), `buttonConfirm` (`x = W/2 - 130, y = 64% H`), `buttonCancel` (`x = W/2 + 130, y = 64% H`).
- **Game Over Result (`resultContainer`, `curPage == 'result'`):** `item_pop_p.png` (`768×1024`), `"GAME OVER"` (`60px`, `y = 40% H`), `"[SCORE]PTS"` (`75px`, `#FF7F0B`, `y = 48% H`), `buttonContinue` (`253×78`, `y = 64% H`). *(Social share buttons exist in code with `shareEnable = false`.)*

---

## 3. Comparison with Secondary Reference (`uno_vertical/uno/`)

| Feature | Primary (`uno_vertical/`) | Secondary (`uno_vertical/uno/`) | Authority |
|---|---|---|---|
| **Orientation** | Portrait (`768×1024`) + Landscape (`1280×768`) | Landscape only (`1920×1080`) | Primary |
| **Visual Style** | Blue geometric tiles, rounded glossy square color tiles, clean flat/glossy 4-Colors deck | Green-blue radial felt table, wood/gold UI, comic speech cloud `"UNO!"`, full-screen effect sprites | Primary (secondary used for animation inspiration only) |
| **Card Size** | `100×150` (`cardSpace = 50`) | `156×242` sprite sheet | Primary |
| **Settings UI** | Top-right gear dropdown (`Sound`, `Music`, `Exit` in-game) | Top-right individual `audio_icon`, `but_exit`, `but_fullscreen` | Primary |
| **Match End** | Auto-advancing round score panel -> dedicated `GAME OVER` result screen | Interactive `CSummaryPanel` with Home / Show Table / Next buttons | Primary |
