# Reference Visual Analysis (Candidate A Primary, Candidate B Secondary)

**Primary Visual Reference:** `uno_web/uno_vertical/` (`index.html`, `css/main.css`, `js/canvas.js`, `js/game.js`, `assets/`)  
**Secondary Animation/Effect Reference:** `uno_web/uno_vertical/uno/` (`uno/index.html`, `uno/js/main.js`, `uno/sprites/`)

> [!NOTE]
> All images and dimensions below were inspected strictly for visual language, layout proportions, palette tokens, and animation timing. No extracted raster images or sprite sheets will be packaged into the Flutter app.

---

## 1. Orientation & Responsive Layout (`uno_vertical/js/main.js`, `canvas.js`)
- **Portrait Canvas (Primary Target):** `768 × 1024` stage (`contentW: 576, contentH: 900` safe area).
- **Landscape Canvas:** `1280 × 768` stage (`contentW: 1024, contentH: 576` safe area).
- **Scaling:** `resizeGameFunc()` scales proportionally to fill the viewport while keeping the safe `contentW × contentH` zone unclipped inside safe areas.
- **Flutter Priority:** Portrait is the primary layout requested by the developer, while supporting landscape cleanly without clipping.

---

## 2. Colour Palette & Surface Language (Measured from Candidate A Assets)
| Role | Observed Reference Colours | Flutter Native Target |
|---|---|---|
| **Portrait Table Background** | Deep royal cobalt blue (`#01397A` center, `#013675` edges) with subtle diagonal geometric square/diamond tile pattern (`background_p.png`) | Multi-stop cobalt radial/linear gradient + subtle low-opacity rotated square pattern `CustomPainter` |
| **Primary Modal / Panel Surface** | Rich navy-blue card (`#0B478C`) with lighter top bevel arc (`#105EC1`), crisp off-white border (`#E8EEF5`) (`item_options.png`, `item_pop_p.png`) | Rounded container (`radius 20–24`), subtle top-highlight sheen, 2dp light border |
| **Input Pill / Selector Box** | Clean white/light-silver pill (`#FFFFFF` / `#E2E2E2`, `291 × 61`) with cobalt blue text (`#0E6BDD`) (`item_number.png`) | Pill-shaped selector track with `<` / `>` circular/rounded arrow buttons |
| **Primary CTA Button** | Cobalt pill (`#0B478C`, `253 × 78`) and bright silver-white pill (`#EBEBEB`, `253 × 78`) with bold label (`button_play.png`, `button_start.png`) | Tactile pill buttons with subtle inner highlight and press elevation |
| **Wild / Score / Color Picker Panel** | Charcoal slate (`#262626`, `288 × 310`) with light border (`#EBEEF2`) and a royal blue bottom banner (`#0C5FC1`) (`item_color_bg.png`, `item_score_top.png`) | Dark charcoal modal with blue header/footer bar and crisp light border |
| **Card Suits (`themes1`)** | Red `#FF0000`, Blue `#0085C8`, Yellow `#FFBE00`, Green `#3AB900` | High-contrast vibrant suit gradients matching these hues with dark edge shading |
| **Card Frame & Back** | Crisp white outer border (`theme_red_bg.png`), diagonal upper sheen, rotated white center diamond; Dark carbon-weave card back (`theme_front.png`) with centered 4-colour diamond badge | `CustomPainter` dynamic cards with white outer border, diagonal gloss, rotated white diamond center, bold outlined center glyph, and 4-colour diamond back |
| **Accent / Winner Highlight** | Warm orange-amber `#FF7F0B` (`resultDescTxt`, round winner row in `game.js`) | Amber-gold `#FF8F1F` / `#FFCA28` |

---

## 3. Screen-by-Screen Composition (Candidate A Portrait)

### 3.1 Welcome / Title Screen (`mainContainer`, `logo_p.png`)
- **Background:** Cobalt geometric diamond-tile felt (`background_p.png`).
- **Centerpiece:** Stacked white block title (`UNO X` in our native recreation) with subtle drop shadow, small warm amber ribbon badge above, and a **2 × 2 grid of glossy rounded-square suit tiles** (`Red | Blue` over `Yellow | Green`) centered underneath.
- **Primary Action:** Centered `PLAY` pill button at ~`73%` vertical height (`canvasH / 100 * 73`).
- **Corner Controls:** Top-right gear/settings button (`buttonSettings`) expanding downward vertically into Sound, Music, (and Exit during gameplay).

### 3.2 Setup / Options Screen (`cardsOptionsContainer`, `item_options.png`)
- **Card Panel:** Centered `562 × 484` cobalt panel with `OPTIONS` header at top.
- **Candidate A Page 1 Controls:**
  1. `[N] PLAYERS` selector (`2`–`4`) with `<` and `>` arrows.
  2. `GOAL [N]PTS` selector (`100`–`500`) with `<` and `>` arrows (Classic mode) — or UNO-X CPU setup controls when `UNO-X` mode is selected.
  3. Mode selector (`CLASSIC` vs `UNO-X`) with `<` / `>` or dual mode cards.
  4. Bottom actions: `NEXT` / `START` button + `?` Tutorial / How-to-Play icon button.
- **Candidate A Page 2 (Preview):** Interactive flipping card preview (`flipOptionCard()`) + `START` button + `?` button.

### 3.3 Gameplay Table (Portrait `768 × 1024`, `resizeGameLayout()` lines 978–1008)
- **4-Player Seat Positions:**
  - **Bottom (Human, seat 0):** `x: 50%`, `y: 84%`, horizontal fan (`maxW: 300`, `cardSpace: 50` compressing dynamically for large hands).
  - **Top (CPU 2, seat 2 in 4p / CPU 1 in 2p):** `x: 50%`, `y: 16%`, horizontal face-down cards rotated `180°`.
  - **Left (CPU 1, seat 1):** `x: 17%`, `y: 50%`, vertical face-down cards rotated `+90°` (`maxH: 500`).
  - **Right (CPU 3, seat 3):** `x: 83%`, `y: 50%`, vertical face-down cards rotated `-90°` (`maxH: 500`).
- **Per-Seat HUD (`positionPlayerCards()`, lines 2004–2067):**
  - Thin white horizontal/vertical separator bar (`item_player_line.png`, `376 × 6`) between the hand and table center.
  - Player Name (`PLAYER 1`, blinking alpha when active turn; inactive seats dimmed to `alpha = 0.5`) on one side of the bar, and Score / card count on the opposite side.
  - Circular `CALL` / `CALLED` badge (`75 × 76`) and Skip / Target / Eliminated icons centered just inside the seat line.
  - Turn direction arrows (`item_arrow.png`) flanking each seat along the rotation path, rotating `90°` smoothly on direction flip.
- **Center Table (`cardsPlayContainer` + `itemColors`):**
  - **Draw Pile (left of center):** `x = center - cardW/2`, face-down stack with drop shadow (`cardShadowX: 5, cardShadowY: 5`).
  - **Discard Pile (right of center):** `x = center + cardW/2`, face-up top card (`100 × 150` base `2:3` ratio).
  - **Active Colour Indicator (`itemColors`):** Centered above the piles in portrait (`x = center, y = 50% - 120`, scaled `0.7`), showing a 4-quadrant ring with the active colour highlighted and pulsing (`0.7 → 1.0 → 0.7`) whenever colour changes.
- **Contextual Center Overlays:**
  - **Action Status Toast (`statusContainer`):** Compact `288 × 100` (or `388 × 99`) blue/bordered pill with action card icon popping above it (`SKIP TURN`, `REVERSE TURN`, `DRAW 2 CARDS`, etc.), fading in over `0.5s`, holding `1.0s`, fading out `0.5s`.
  - **Wild Colour Picker (`colorsContainer`):** Charcoal panel (`item_color_bg`) with 2×2 glossy colour quadrants (`Red | Blue` / `Yellow | Green`) and `PICK YOUR / PICK COLORS` blue footer banner.

### 3.4 Round Summary & Results (`cardScoreContainer`, `resultContainer`)
- **Round Scoreboard (`itemScoreTop` + `itemScore`):** Dark charcoal table with blue bottom header (`YOU WIN THIS ROUND` / `YOU LOSE THIS ROUND`), showing `GOAL POINT (NPTS)`, each player's name, cumulative score, and animated `(+X PTS)` counter in amber `#FF7F0B`.
- **Game Over / Results (`itemPopP`):** Full cobalt modal panel showing `GAME OVER`, large amber score / winner rank, and `CONTINUE` button.

---

## 4. Secondary Animation Observations (Candidate B: `uno/js/main.js`)
Inspecting `CAnimation`, `CCard`, and `CHandDisplayer` in Candidate B adds polished motion cues we can adapt natively in Flutter:
- **Sequential Deal (`moveCardFirstHand`):** Cards fly individually from center draw pile to each seat in turn order (`250 ms` per card, cubic-out) with a flip (`scaleX → 0 → 1`) on arrival at the human hand.
- **Playable Card Emphasis:** Subtle pulsing/lift on playable cards and animated finger/highlight cue on the draw pile when no card is playable (`CDeckDisplayer.setHelp`).
- **Action Feedback Bursts:** Brief center-table burst animations for `+2`, `+4`, `Skip` (stop sign pulse), `Reverse` (spinning direction icon), `Wild` colour spin/flash, and `Shuffle` deck swirl (`CAnimation`), plus a speech-cloud `UNO!` pop (`bounceOut`) when a player drops to 1 card.
- **Hand Re-centering (`organizeHand` / `centerContainer`):** Smooth `200–300 ms` slide of existing hand cards whenever a card is added or removed so cards never teleport.
