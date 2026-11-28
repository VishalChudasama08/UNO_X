# UNO X — Authoritative Game Rules

Source of truth: `Prompts & Rules/Custom_UNO_Complete_Detailed_Rulebook.txt` (Version 2.0) and Stage 1 Master Specification.

---

## 1. Players & Setup
- **Player Count:** 2, 3, or 4 total players:
  - 2 players: 1 human + 1 CPU
  - 3 players: 1 human + 2 CPUs
  - 4 players: 1 human + 3 CPUs
- **Initial Deal:** Build and shuffle the complete 116-card deck, then deal **7 cards** to each player. Remaining cards form the face-down draw pile.
- **Opening Discard Card:**
  - Reveal cards from the draw pile until a **coloured** card is found.
  - Any revealed colourless `Wild` or `Wild +4` cards are placed in the discard pile **without activating any effect**, and revealing continues.
  - The first coloured card becomes the opening discard card and sets the initial **active colour**.
  - If that opening coloured card is an action card (`Skip`, `Reverse`, `+2`, or `Skip Everyone`), **its action effect is NOT activated at game start**; only its colour establishes the starting colour.

---

## 2. Exact 116-Card Deck Composition
Four suit colours: **Red**, **Green**, **Blue**, **Yellow**.

| Category | Per Colour | Total |
|---|---|---|
| Number `0` | 1 | 4 |
| Numbers `1`–`9` (2 of each) | 18 | 72 |
| **Number Cards Subtotal** | **19** | **76** |
| `Skip` | 2 | 8 |
| `Reverse` | 2 | 8 |
| `Draw Two (+2)` | 2 | 8 |
| **Normal Coloured Actions Subtotal** | **6** | **24** |
| `Skip Everyone` (custom) | 2 | 8 |
| **Coloured Cards Total** | **27** | **108** |
| Ordinary `Wild` (colourless) | — | 4 |
| `Wild Draw Four (+4)` (colourless) | — | 4 |
| **Deck Grand Total** | — | **116** |

---

## 3. Card Matching & One-Card-Per-Turn Rule
- **General Matching:** On a normal turn, a card is playable if it:
  - Matches the current **active colour**, OR
  - Matches the **number** of the top discard card, OR
  - Matches the **action type/symbol** of the top discard card (e.g., Red Skip → Green Skip; Blue Reverse → Yellow Reverse), OR
  - Is a `Wild` or `Wild +4`.
- **Special +2 Stacking Exception:** During an active `+2` challenge, **any colour `+2` may stack on any other colour `+2`**.
- **One Card Per Turn:** A player may play at most **one** card in a single turn. Cards granting another turn (`Skip Everyone`, 2-player `Skip`, 2-player `Reverse`, or 2-player `+4`) start a **separate new turn** (`turnNumber` increments).

---

## 4. Normal Drawing Rules
Normal drawing rules never override a pending `+2` challenge or `+4` resolution.

- **Case A — Player has NO playable card:**
  1. Draw exactly **1** card.
  2. If the newly drawn card is playable, the player may choose to **play ONLY that newly drawn card immediately**, or **keep it and end the turn**.
  3. If the newly drawn card is not playable, the player keeps it and the turn ends immediately.
  4. The player **cannot** draw and then play a different card previously held in hand.
- **Case B — Player HAS at least one playable card, but chooses to draw:**
  1. Draw exactly **1** card.
  2. Keep the drawn card and **end the turn immediately**.
  3. The player **cannot** play any card during that turn, including the newly drawn card.

---

## 5. Special & Custom Card Rules

### 5.1 Ordinary Wild
- Playable regardless of active colour.
- Player selects `Red`, `Green`, `Blue`, or `Yellow`; that colour becomes active.
- **No** penalty cards, **no** skipped player.
- Next active player may play another Wild or match the chosen colour (or draw).

### 5.2 Wild Draw Four (+4) — Strict Automatic Penalty
- Playable regardless of active colour.
- Player selects `Red`, `Green`, `Blue`, or `Yellow`.
- The next active player **automatically draws 4 cards** and **their turn is skipped**.
- **No stacking** (`+4` or `+2`), **no challenge**, **no defence**, **no escape** (even if holding matching colour, `+2`, `Wild`, or `+4`).
- **Finishing on Final +4:** Finishing position is awarded **immediately**, the player still chooses the active colour, and the 4-card penalty + skip still applies to the next active player.

### 5.3 Skip
- Skips the next active player in the current rotation.
- With **2 active players**, skips the opponent and grants the playing player a separate new turn.

### 5.4 Reverse
- Flips the current rotation direction (`clockwise` ↔ `counterClockwise`).
- Example (4 players): `P1 → P2 → P3 → P4` becomes `P1 → P4 → P3 → P2`.
- With **2 active players**, Reverse behaves like Skip: skips the opponent and grants the playing player a separate new turn.

### 5.5 Custom Skip Everyone
- 8 cards total (2 per colour); distinct circular single-arrow symbol.
- Skips **every other active player**, regardless of current rotation direction.
- Already-finished players are excluded (not treated as skipped active players).
- The player who played `Skip Everyone` receives a separate new turn (unless they just emptied their hand).

### 5.6 Draw Two (+2) — Flexible Stacking & Last-Chance Draw
- Playing a `+2` starts an accumulated penalty of **2** against the next active player.
- Each stacked `+2` (any colour) adds **+2** to the accumulated penalty and passes the challenge to the next active player.
- A player facing an active `+2` challenge has three options:
  - **Option A — Play Held +2:** Play one `+2` of any colour from hand; add 2 to penalty; pass challenge.
  - **Option B — Accept Penalty:** Draw the full accumulated penalty, keep all cards, and skip turn.
  - **Option C — Last-Chance Draw (optional, even if holding a +2):** Draw **1** card:
    - If **not `+2`**: keep the drawn card AND draw the entire accumulated penalty (`1 + penalty` cards added to hand); skip turn.
    - If **`+2`**: choose **PLAY** (play the drawn `+2` immediately, add 2 to penalty, pass challenge; card is not added to hand) or **KEEP** (keep the drawn `+2` in hand, draw the full accumulated penalty, and skip turn). Players are never forced to play a drawn `+2`.
- **Finishing on Final +2:** Immediately awards finishing position, removes finisher from active rotation, adds 2 to the penalty, and passes the challenge to the next eligible active player.

---

## 6. UNO Declaration
- When the **human** plays a card and drops from **2 cards to 1 card**, an internal declaration window opens for **approximately 2–3 seconds** (default `2500 ms` in engine).
- The timer is **internal** (no visible countdown or permanent reminder in gameplay UI; the human must remember to declare UNO).
- If declared before expiry, no penalty is applied.
- If the window expires without declaration, **2 penalty cards** are automatically added to the human's hand.
- **CPU** players automatically declare UNO upon reaching 1 card.
- **Finishing on Final Card:** Emptying the hand awards finishing position immediately; any open UNO window is cleared without delaying or reversing finishing.

---

## 7. Finishing, Continuation, Spectator Mode & Draw Pile Recycling
- **No Points System:** Players are ranked `1st`, `2nd`, `3rd`, `4th` in the exact order they empty their hands.
- **Continuous Play:** Finishing removes a player from active rotation; remaining active players continue until the game ends.
- **Last Remaining Active Player Rule (Engine Invariant):** When only **1** active player remains (after resolving any pending final-card Wild/+4/+2 effect), that lone remaining player has no opponent to play against and automatically receives the final finishing position, completing the match.
- **Spectator Mode Eligibility:** When the human finishes while >= 2 CPUs remain active, the application offers **WATCH** (spectator mode; CPUs continue automatically) or **LEAVE** (return to main menu).
- **Draw Pile Recycling:** When the draw pile empties:
  1. Keep the top discard card in place.
  2. Shuffle all other discard cards into a new draw pile.
  3. Continue the in-progress action while preserving active colour, direction, pending `+2`/`+4`, and turn state.

---

## 8. Unresolved Decisions (TO DECIDE LATER — Not Finalized)

> [!IMPORTANT]
> The following gameplay rules have **NOT** been finalized by the user and must **NOT** be treated as final rules without explicit user confirmation:

1. **First-Player Selection Policy:**
   - Exact randomization/selection rule for who takes turn 1 is not finalized.
   - **Stage 1 Provisional Isolation:** Behind `FirstPlayerPolicy` (`ProvisionalFirstPlayerPolicy` defaults to seat 0; `RandomFirstPlayerPolicy` and `FixedFirstPlayerPolicy` are also provided for testing).
2. **Insufficient Cards for a Penalty or Draw:**
   - Exact behaviour when a penalty/draw requires more cards than remain in the draw pile plus all recyclable discard cards is not finalized.
   - **Stage 1 Provisional Isolation:** Behind `InsufficientCardsPolicy` (`UnresolvedInsufficientCardsPolicy` aborts atomically, preserves full game state and 116-card conservation invariant, emits `InsufficientPenaltyCards`, and returns `ActionStatus.unresolvedInsufficientCards`).
3. **Application / Stage 2–3 Unresolved Items (from Rulebook Part 19):**
   - Exact CPU difficulty selection UX (Easy / Medium / Hard).
   - Quick Play vs. Custom Game mode offerings.
   - Player name/avatar customization, table backgrounds, card-back designs, audio assets, settings layout, and save/resume persistence.
