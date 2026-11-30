# Visual Redesign Specification (Flutter-Native)

**Primary Reference:** `uno_web/uno_vertical/` (Portrait `768×1024` stage)  
**Secondary Motion Reference:** `uno_web/uno_vertical/uno/`

---

## 1. Visual Design Tokens (Native Recreation of Reference Aesthetic)
While preserving UNO X's optional `Emerald Felt` / `Obsidian Slate` settings or adding a Candidate A-inspired **Royal Cobalt** default table theme (let's make **Royal Cobalt** the default redesigned look matching Candidate A, while keeping `Emerald Felt` & `Obsidian Slate` selectable in Settings if desired!):

- **Table Surface (`Royal Cobalt` Default):**
  - Base radial/linear gradient: `#014694` (center glow) → `#01397A` (mid) → `#01295E` (edge vignette).
  - Subtle geometric diamond-square tiled pattern painted via `CustomPainter` at `4%–6%` white opacity (recreating `background_p.png` natively without any raster texture).
- **Modal & Setup Panels:**
  - Deep Cobalt (`#0B478C`) with upper curved sheen (`#1162C4` at `45%`), crisp `2.0 dp` border (`#E2EAF4`), `20 dp` corner radius, and soft drop shadow.
- **Dark Score / Wild Picker Panels:**
  - Charcoal Slate (`#262626`) with `#0C5FC1` bottom/top action band and `#E2EAF4` border (`1.8 dp`).
- **Suit Colours (High Contrast):**
  - Red: `#F21B1B` → `#BA0E0E`
  - Blue: `#0090D9` → `#005FA3`
  - Yellow: `#FFCA14` → `#E08B00`
  - Green: `#3FC600` → `#208A00`
  - Wild: `#1B1F26` → `#0E1117`
- **Accent & Winner Highlights:**
  - Amber Gold `#FF8F1F` / `#FFCA28`
  - Silver-White CTA `#EEF2F7` with `#0B478C` text.

---

## 2. Dynamic Vector Card Renderer (`CustomPainter` + Widget)
All card faces and backs are drawn dynamically from `UnoCard` data (`colour`, `type`, `number`), with **zero** raster sprites:

1. **Card Proportions:** `2:3` aspect ratio (`100×150` reference ratio), rounded outer frame (`radius = width * 0.12`), crisp white outer border (`width * 0.065`), subtle inner rim line.
2. **Card Face (`_CardFacePainter`):**
   - Suit gradient fill (`Red`, `Blue`, `Yellow`, `Green`, or `Charcoal` for Wild).
   - Glossy diagonal upper sheen (`white` at `14%` opacity clipped to card interior).
   - **Signature Reference Centerpiece:** Rotated rounded white diamond (`45°` rotated rounded square) centered on the card, housing the large bold outlined center glyph/digit (coloured in suit hue, or 4-colour quadrant diamond for `Wild` / fanned 4-colour cards vector for `Wild +4`, plus distinct circular multi-player skip glyph for UNO-X `Skip Everyone`).
   - **Corner Indices:** Top-left and upside-down bottom-right crisp white outlined numerals/symbols (`0`–`9`, `+2`, `+4`, `⊘`, `⇄`, `ALL`, `W`).
   - **Playable / Selected States:** Playable cards during human turn show a subtle pulsing white/gold perimeter halo (`!animationsEnabled` shows a static crisp highlight border); unplayable cards remain readable without washing out.
3. **Card Back (`_CardBackPainter`):**
   - White outer frame + dark carbon diagonal-striped interior + centered 4-colour diamond emblem (`Red | Blue` / `Yellow | Green`) with bold dark badge (`UNO X` / `X`).

---

## 3. Screen-by-Screen Redesign Plan (Portrait-First)

1. **Welcome / Title Screen (`WelcomeScreen`):**
   - Royal Cobalt geometric table backdrop.
   - Native-painted stacked title emblem (`UNO X` with warm amber ribbon tag `"FOUR COLOURS"` / `"DUAL MODE"` and 2×2 glossy suit tiles matching `logo_p.png` composition).
   - Centered `PLAY` pill CTA + secondary `HOW TO PLAY` & top-right Settings gear.
2. **Main Menu & Mode Selection (`MainMenuScreen` / `GameSetupScreen`):**
   - Clean cobalt card panel (`item_options` aesthetic) featuring:
     - **Dual Mode Selector Cards:** Prominent side-by-side / stacked selectable cards for **`CLASSIC`** (108-card Classic preview + verified rules summary) and **`UNO-X`** (116-card custom preview + Skip Everyone / +2 Stack summary).
     - **Player Count Selector:** `< 2 / 3 / 4 PLAYERS >` pill track.
     - **Mode-Specific Setup Section:**
       - When **`CLASSIC`** is selected: Goal Points selector (`< GOAL 100–500 PTS >`) + CPU difficulty setup.
       - When **`UNO-X`** is selected: Existing CPU difficulty setup (`Manual` / `Balanced Random` / `Custom %` distribution).
     - Primary `START MATCH` button + `?` How to Play button (mode-aware!).
3. **Gameplay Table (`GameplayScreen`, Portrait & Landscape Adaptive):**
   - **Top / Left / Right Opponent Seats:** Face-down fanned card backs (scaled for 2, 3, or 4 players), crisp seat separator line (`item_player_line` style), player name + card count / score (Classic shows cumulative pts; UNO-X shows card count / rank badge), blinking turn accent + dimmed inactive seats (`alpha 0.55`).
   - **Direction Indicators:** Smoothly rotating directional arrows flanking the table/seats that sweep when `Reverse` is played.
   - **Center Play Area:**
     - Left: Face-down Draw Pile stack with subtle card-thickness layers, shadow, and gentle highlight pulse when draw is required.
     - Right: Discard Pile with previous discard tilted subtly beneath the top discard card.
     - Above/Beside Piles: **4-Quadrant Active Colour Ring** (`itemColors` style) glowing on the active suit colour + Mode pill badge (`CLASSIC` / `UNO-X`) + `+2` stack badge (UNO-X only).
   - **Bottom Human Hand:** Smoothly fanned/scrollable interactive hand (`2:3` cards, single-tap play, press lift feedback, auto-scroll to drawn card).
   - **Floating Action & Status Controls:**
     - `CALL` / `UNO!` circular button near human seat (pulsing when at 1 card).
     - Top-right collapsible Settings gear drawer (`Sound`, `Music`, `Pause/Restart/Exit`) with clean 48×48dp touch targets.
     - Center Action Toast pill (`SKIP`, `REVERSE`, `+2`, `WILD`, `+4`, `SKIP EVERYONE`) with vector icon pop.
4. **Overlays & End-of-Round / Results:**
   - **Wild Colour Overlay:** Dark charcoal modal (`item_color_bg` style) with 2×2 glossy suit quadrants + blue header/footer.
   - **UNO-X Exclusive Overlays:** `+2 Challenge`, `Last-Chance +2`, `Normal Draw Decision`, `Spectator Choice` — restyled to match the cobalt/charcoal design system while keeping identical UNO-X rule semantics.
   - **Classic Round Scoreboard (`ClassicRoundSummaryOverlay`):** Charcoal & blue scoreboard showing `GOAL POINT (NPTS)`, each player's cumulative score, animated `(+X PTS)` round bonus, revealed opponent hands, and `NEXT ROUND` / `RESULTS` flow.
   - **Results Screen (`ResultsScreen`):** Cobalt celebration panel showing winner, rankings/scores, `PLAY AGAIN` (returns to setup with previous mode preselected or fresh match), and `MAIN MENU`.
5. **Mode-Aware How To Play (`HowToPlayScreen`) & Settings (`SettingsScreen`):**
   - Tabbed `CLASSIC` / `UNO-X` rules guide matching the selected/viewed mode with zero rule cross-contamination.
   - Settings screen with independent `Music` toggle + slider, `SFX` toggle + slider, `Vibration/Haptics`, `Animations`, and `Table Theme` (`Royal Cobalt`, `Emerald Felt`, `Obsidian Slate`).

---

## 4. Extracted Assets Deliberately NOT Reused
- Zero files copied from `uno_web/uno_vertical/assets/*.png`, `uno_web/uno_vertical/assets/themes1/*.png`, `uno_web/uno_vertical/assets/sounds/*.mp3`, `uno_web/uno_vertical/uno/sprites/*`, or `uno_web/uno_vertical/uno/sounds/*.ogg`.
- `uno_web/` remains strictly unreferenced in `uno_x/pubspec.yaml` and `uno_x/android/`.
