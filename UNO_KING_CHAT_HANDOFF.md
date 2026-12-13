# UNO_King Worktree — Chat Handoff & Context Bridge

Use this file to start a new conversation in the **`UNO_King`** worktree with full context from the previous **`UNO_X` (`main`)** session.

---

## 1. Worktree & Git State

- **New Active Worktree:** `D:\Happy_Coding\My_Code_In_Github\UNO_King` (branch: `UNO_King`)
- **Source Worktree (Previous Chat):** `D:\Happy_Coding\My_Code_In_Github\UNO_X` (branch: `main`)
- **Base Commit:** `fe5dc22` (`add readme.md`) — both `main` and `UNO_King` were at `fe5dc22` when this worktree was created.

### Recent Commit History (`fe5dc22` backward)
| Commit | Summary |
| :--- | :--- |
| `fe5dc22` | `add readme.md` — Created repo root `README.md` focused on `uno/` (brief `uno_web/` inspiration note) |
| `dc9ed1f` | `uno add cpu intelligences, toggle hint button` — Per-CPU `0%–100%` AI, Options Page 2 sliders, live gameplay `%` labels, `HINT ON/OFF` Settings toggle |
| `f6711e9` | `uno bug fix make bottom space and heandle android navigation buttons` — Compact `UNO KING` header, responsive side/bottom hand sizing, `PopScope` Back handling, match snapshot persistence |
| `f2e002f` | `uno change add new rotation errow and result table, also change option page 2 and 3` — Title -> `UNO GAMES`, mode-specific How to Play, direction arrow placement, multi-player leaderboard `ResultScreen` |
| `5405938` | `add new png's card back side & direction errow` — Added `uno_card_back_side.png` and `item_arrow_sigle_small.png` |

---

## 2. Workspace Boundaries & Rules

- **Primary Project:** `UNO_King/uno/` (offline native Flutter Android UNO game).
- **Do NOT modify** `uno_x/` or `uno_web/` unless explicitly requested (`uno_web/` is only the original HTML5 reference; `uno_x/` is a separate earlier codebase).
- **Platform & Testing Rules:**
  - Always test Android builds on a **physical USB/ADB device** (never an Android emulator).
  - Physical device tested in previous chat: **`RMX2001`** (`VG45XKGMSKXSZTDI`, Android 11, `1080×2400`, `com.uno.uno`).
  - Windows shell is **Windows PowerShell 5.1**: use `;` + `$LASTEXITCODE` checks instead of `&&`/`||`, and pull screenshots with `adb screencap -p /data/local/tmp/...` + `adb pull` (never PowerShell `>` on `exec-out`).

---

## 3. Current Implemented State of `uno/` (Up to `fe5dc22`)

### A. Game Engine & Rules (`uno/lib/engine/`, `uno/lib/core/`)
- **Modes & Config ([`game_config.dart`](uno/lib/core/configuration/game_config.dart)):**
  - `2–4` players (`minPlayers = 2`, `maxPlayers = 4`), `7` initial cards each.
  - Goal point presets: `[100, 200, 300, 400, 500]` ([`game_constants.dart`](uno/lib/core/constants/game_constants.dart)).
  - Modes: `CLASSIC` (108-card deck), `SPECIAL` (115-card deck adding 7 Special Wild cards: `truesight`, `oneforme`, `devildeal`, `charity`, `targeteddraw2`, `eliminatedplayer`, `frozencolor`), and `UNO X` placeholder (`COMING SOON` on UI; redirects cleanly in engine).
- **Verified Edge Cases & Fairness ([`game_controller.dart`](uno/lib/engine/game_controller.dart)):**
  - Discard recycling shuffles all except top discard and resets Wild colors.
  - Stalemate termination when both draw & discard piles are exhausted with no playable cards.
  - 2-player `Reverse` acts as `Skip`.
  - `+2` / `Wild Draw 4` penalize and skip the victim; winning on `+2` / `Wild Draw 4` deals penalty cards first before round point calculation.
  - Equal 2-card missed-UNO penalty (`lastCardCallTimerMs = 2000`) for Human and CPU; double-tap & out-of-turn action guards across card play, drawing, color picker, and targeting.
- **Match Snapshot Persistence ([`match_state_store.dart`](uno/lib/settings/match_state_store.dart)):**
  - `exportSnapshot()` / `restoreFromSnapshot()` saves config (including `cpuIntelligences`), full hands, piles, active turn/color, freeze/skip badges, scores, and queued actions via `SharedPreferences`.

### B. Fair Individual CPU Intelligence System (`uno/lib/cpu/`)
- **Evaluator ([`cpu_decision_evaluator.dart`](uno/lib/cpu/cpu_decision_evaluator.dart)):** Strictly non-peeking (`CpuOpponentSummary` only exposes seat index, card count, active status, next/prev flags—never opponent card identities or draw pile contents). Scores playable cards, Wild color dominance, Special targeting, and Charity giveaways.
- **Decision Maker ([`cpu_ai.dart`](uno/lib/cpu/cpu_ai.dart)):** Continuous `0%–100%` rationality via softmax selection (`0%` uniform random legal play, `25%/50%/75%` progressive weighting, `100%` optimal visible play) and UNO call reliability scaling (`55%` at `0%` up to `95%` at `100%`).
- **Config & Persistence:** `GameConfig.cpuIntelligences` + `withPlayerCount()` dynamically trims/adds CPU slots (`defaultCpuIntelligence = 50`). Persisted in `SettingsStore` under `cpu_intelligences_v1`.
- **In-Game HUD:** Opponent nameplates in `PlayerSeatChrome` display each CPU's percentage after its name (e.g., `PLAYER 2 (4%)`, `PLAYER 3 (50%)`, `PLAYER 4 (98%)`).

### C. UI, Options, Settings & Hints (`uno/lib/presentation/`, `uno/lib/settings/`)
- **Main Menu ([`main_menu_screen.dart`](uno/lib/presentation/screens/main_menu_screen.dart)):** Displays `UNO GAMES`, 4 glossy color tiles, `PLAY` button.
- **Options & Tutorial ([`options_screen.dart`](uno/lib/presentation/screens/options_screen.dart)):**
  - Page 1: Player count selector + Goal points selector + `NEXT`.
  - Page 2: Mode selector (`CLASSIC` / `SPECIAL` / `UNO X`), expandable `CPU INTELLIGENCE` dropdown with independent `0%–100%` sliders (`PLAYER 2..N`) positioned safely above `START` and `?`.
  - Page 3 (`HOW TO PLAY?`): Mode-specific tutorial (`10` Classic pages or `15` Special pages).
- **Gameplay Table ([`game_screen.dart`](uno/lib/presentation/screens/game_screen.dart), [`uno_stage.dart`](uno/lib/presentation/widgets/uno_stage.dart), [`player_seat_widget.dart`](uno/lib/presentation/widgets/player_seat_widget.dart)):**
  - Compact `UNO KING` header (`N Players | Mode | N PTS`).
  - Dynamic safe-area card sizing and overlap calculations across all player hands (`2P`, `3P`, `4P`) leaving comfortable open bottom space on tall phones.
  - `uno_card_back_side.png` card backs, `item_arrow_sigle_small.png` turn-direction arrows, active color square below center piles, live `Draw`/`Discard` pile counts, per-player `XC | YP` stats, multi-player ranked `ResultScreen`.
- **Hint ON/OFF Toggle ([`settings_hud.dart`](uno/lib/presentation/widgets/settings_hud.dart), [`settings_store.dart`](uno/lib/settings/settings_store.dart)):**
  - Persisted via `hints_enabled` (default `true`).
  - Placed in the expandable top-right Settings drawer (`HINT ON` / `HINT OFF` pill + circular lightbulb button matching SFX & Music buttons).
  - When **Hint is OFF**: hides yellow blinking `theme_highlight.png` on playable cards & Draw Pile AND stops the size-pulsing animation (`_UnoPulseBadge`) on the UNO **`1`** button—while leaving the `"1"` button visible/tappable (`button_call.png` / `button_called.png`), legal cards playable, and 2-card UNO penalties active.

---

## 4. Verification Baseline (Run After Last Code Edit)

Before creating this worktree from `fe5dc22`, all automated checks in `uno/` passed:
- `flutter analyze --no-pub` → **0 issues found**
- `flutter test --no-pub` → **All 56 tests passed** across 12 test files:
  - `test/cpu/cpu_intelligence_test.dart`
  - `test/engine/edge_cases_audit_test.dart`
  - `test/engine/fairness_audit_test.dart`
  - `test/engine/game_engine_test.dart`
  - `test/engine/match_persistence_test.dart`
  - `test/engine/special_cards_test.dart`
  - `test/presentation/cpu_intelligence_ui_test.dart`
  - `test/presentation/gameplay_widget_test.dart`
  - `test/presentation/hint_toggle_test.dart`
  - `test/presentation/responsive_layout_test.dart`
  - `test/services/settings_audio_test.dart`
  - `test/widget_test.dart`

To re-verify inside `UNO_King\uno`:
```powershell
Set-Location "d:\Happy_Coding\My_Code_In_Github\UNO_King\uno"
flutter analyze --no-pub
flutter test --no-pub
```

---

## 5. How to Start Your Next Chat in `UNO_King`

Open a new chat with `D:\Happy_Coding\My_Code_In_Github\UNO_King` as the active workspace and paste a prompt like:

> Read `UNO_KING_CHAT_HANDOFF.md` to load full context from our previous session in `UNO_X`. Work only inside this `UNO_King` worktree (`uno/` unless asked otherwise). Here is what we want to work on next: ...
