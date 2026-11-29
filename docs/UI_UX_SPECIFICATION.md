# UNO X — UI/UX Specification (Stage 3 Implemented)

> **Stage 3 Status:** Complete Flutter presentation layer, navigation, custom vector cards, table layout, contextual dimmed overlays, hidden-timer UNO control, spectator mode (`1×–4×`), and local settings persistence are implemented and verified.

## 1. Platform & Orientation
- **Target platform:** Android phones (100% offline, zero network dependencies).
- **Supported orientations:** **Landscape left** and **landscape right** only, enforced in both `uno_x/android/app/src/main/AndroidManifest.xml` (`android:screenOrientation="sensorLandscape"`) and `uno_x/lib/main.dart` (`SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight])`).
- **Card artwork:** All 116 UNO X cards and card backs are rendered programmatically in Flutter via custom widgets and `CustomPainter` vector paths (`card_symbols.dart`, `uno_card_widget.dart`) without displaying raw reference images.

## 2. Visual Style & Themes (Hybrid Direction)
- Dark premium card-table themes selectable in `SettingsScreen` (`AppTableTheme`):
  - **Obsidian Slate** (default deep slate gradient)
  - **Emerald Felt** (classic dark felt tabletop gradient)
- Four vibrant suit colours (`Red`, `Green`, `Blue`, `Yellow`) plus dark charcoal/gold accents for `Wild` and `Wild +4`.
- **Distinct Skip Everyone symbol:** Custom circular **single-arrow** `CustomPainter` glyph (`ALL`), visually distinct from dual-arrow `Reverse` (`REV`) and barred-circle `Skip` (`SKP`).

## 3. Navigation & Screen Flow
1. **`WelcomeScreen`:** Branded landscape entry with fanned sample custom cards and `PLAY` button.
2. **`MainMenuScreen`:** `Play`, `How to Play`, `Settings`.
3. **`HowToPlayScreen`:** Scrollable custom-rule guide covering finishing order (no points), one-card-per-turn, Normal Draw Case A/B, strict Wild `+4`, cross-colour `+2` stacking & Last-Chance Draw, `Skip`/`Reverse`/`Skip Everyone`, hidden UNO window, and draw-pile recycling.
4. **`GameSetupScreen`:** 2–4 player count selector (`1 Human + 1–3 CPUs`) and CPU difficulty setup (`Manual` per-CPU, `Balanced Random`, or `Custom %` with strict 100% sum validation and no silent normalization). CPU difficulties are never displayed once a match starts.
5. **`GameplayScreen`:** Responsive 2/3/4-player landscape table, top feedback/pause bar, active turn & colour/direction cues, temporary UNO button, spectator bar (spectator mode only), and dimmed contextual overlays.
6. **`ResultsScreen`:** Ordered finishing positions (`1st`, `2nd`, `3rd`, `4th`) without point scores, with `Play Again` and `Main Menu`.
7. **`SettingsScreen`:** Persisted toggles for Music (hook ready for bundled audio assets), SFX, Vibration/Haptics, Animations (Reduced Motion), and Table Theme (`Obsidian Slate` / `Emerald Felt`).

## 4. Hand Interaction Model (No Separate `PLAY` Button)
Implemented in `HumanHandWidget` (`uno_x/lib/presentation/cards/human_hand_widget.dart`):
- **Tap unselected card:** Selects and elevates card cleanly (haptic cue; does **not** play immediately).
- **Tap already-selected card:** Plays that card (delegating validation directly to `UnoGameEngine.submitAction`).
- **Horizontal drag/swipe across hand:** Smoothly updates selection across cards without playing; horizontal scroll activates automatically for wide hands.
- **Upward swipe on selected card (or upward drag):** Plays the selected card immediately.
- **Zero separate `PLAY` button** exists anywhere in hand interaction.

## 5. Table & Pile Rules
- **Opponent Seats (`PlayerSeatWidget`):** Displays avatar/initials, name, compact card count, `TURN` glow indicator, sequential `Skip Everyone` skip highlight, `UNO` badge when at 1 card with UNO declared, and finishing rank badge (`#1`–`#4`). **Never renders CPU difficulty labels.**
- **Centre Table (`CenterTablePiles`):**
  - **Draw pile:** Interactive only when engine `legalActionsForPlayer('human')` permits drawing.
  - **Discard pile:** Renders **only** `snapshot.topDiscard` and `snapshot.previousDiscard` (slightly offset & rotated underneath; no stacked pile visual clutter).
  - **Active Colour & Direction:** Explicit active suit pill (vital after Wild/`+4`), animated CW/CCW indicator, and `+2` stack badge (`pendingPlusTwoPenalty > 0`).

## 6. Contextual Overlays & Hidden-Timer UNO
All overlays dim the tabletop (`black` translucent scrim) and block background board taps while active:
- **`WildColourOverlay`:** 4-colour chooser (`Red`, `Green`, `Blue`, `Yellow`) for `Wild` / `Wild +4`.
- **`PlusTwoChallengeOverlay`:** Shows accumulated stack penalty and offers held `+2` play (if held & legal), Accept Penalty, or Last-Chance Draw (available even when holding `+2`).
- **`LastChanceDecisionOverlay`:** Shown when Last-Chance Draw reveals a `+2` — offers `PLAY +2` vs `KEEP +2 & ACCEPT PENALTY`.
- **`NormalDrawDecisionOverlay`:** Shown for Normal Draw Case A when drawn card is playable — offers Play Drawn Card vs Keep Card.
- **`PauseMenuOverlay`:** Pauses CPU turn timers and UNO clock via `PausableGameClock`; requires explicit progress-loss confirmation (`does not save in-progress games`) before Restart or returning to Main Menu (also triggered on Android system back via `PopScope`).
- **`SpectatorChoiceOverlay`:** Shown when human finishes while ≥2 active CPUs remain — offers `WATCH` (enables spectator mode + `1×/2×/3×/4×` speed bar) or `LEAVE` (returns cleanly).
- **Hidden-Timer `UNO!` Button:** Appears **only** while `snapshot.isUnoWindowOpenForViewer` is `true` with **no visible countdown timer/bar**. Triggers `UnoGameEngine.declareUno('human')`.
