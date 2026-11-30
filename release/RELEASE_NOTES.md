# UNO X v1.0.0 (Build 1) — Release Notes

- **Product:** UNO X
- **Version:** `1.0.0` (Build `1`)
- **Release Date:** `2026-11-30`
- **Platform:** Android `7.0+` (API `24+`, Landscape Only)
- **Deliverable Artifact:** `UNO_X_v1.0.0.apk` (`49,864,894` bytes / `47.6 MB`, Universal `arm64-v8a`, `armeabi-v7a`, `x86_64`)
- **SHA-256 Checksum:** `6D3B587AF9599501B66618E3430E225735847F815E9B671C2AD1F839E4A7331E` *(also in `release/SHA256SUMS.txt`)*
- **Connectivity:** 100% Offline (zero backend, accounts, ads, tracking, or internet permissions)

---

## Features & Game Rules Included
- **2–4 Players:** 1 Human player vs. 1–3 CPU opponents on a dark landscape tabletop (`Obsidian Slate` or `Emerald Felt`).
- **Custom 116-Card Deck:** Standard numbered/action cards, `4` Wild, `4` Wild Draw Four (`+4`), and `8` custom circular single-arrow `Skip Everyone` cards.
- **Complete Finalized Rulebook:**
  - Opening colourless Wild/`+4` cards reveal without activating; coloured opening actions set colour only.
  - One-card-per-turn rule with separated Normal Draw **Case A** (play newly drawn card or keep) and **Case B** (voluntary draw ends turn).
  - Strict Wild `+4` (mandatory +4 draw and skip with zero stacking or defence).
  - Flexible cross-colour `+2` stacking (`+2` per stack) with optional **Last-Chance Draw** (`PLAY` or `KEEP` when drawing a `+2`).
  - `Skip`, `Reverse` (including 2-player Skip behaviour), and `Skip Everyone`.
  - Hidden internal UNO declaration window (`~2.5s`) with automatic 2-card penalty on timeout.
  - Point-free finishing order (`Winner`, `2nd Place`, `3rd Place`, `4th Place`) with `WATCH` (`1×/2×/3×/4×` speed) or `LEAVE` spectator mode and discard-pile recycling.
- **Touch Controls & Settings:** Tap to select/play, horizontal swipe to scrub hand, upward swipe on selected card to play (zero separate `PLAY` button), and persisted local preferences (Music hook, SFX, Haptics, Animations / Reduced Motion, Table Theme).

## CPU Difficulty Modes
- **Manual:** Independently assign `Easy`, `Medium`, or `Hard` to each CPU before match start.
- **Balanced Random:** Independent randomized `Easy`/`Medium`/`Hard` per CPU seat.
- **Custom %:** Custom percentage distribution validated to `100%`.
*(CPU difficulties remain hidden during active gameplay.)*

## Known Limitations
- **Unfinalized Rule Policies:** Turn 1 starter uses provisional Seat 0 (`FirstPlayerPolicy`), and extremely rare penalty shortages exceeding all remaining draw + recyclable cards abort cleanly with Restart / Main Menu options (`InsufficientCardsPolicy`).
- **Audio Assets:** Background Music toggle persists as a clean hook without bundled external music files; SFX uses system tactile cues + device haptics.
- **Application ID Note:** Current package ID is `com.example.uno_x` (fully valid for direct APK sharing; future public Google Play Store publishing would require a reverse-domain ID and Play AAB upload).

## Direct APK Installation Instructions
1. Copy or download **`UNO_X_v1.0.0.apk`** onto your Android phone.
2. Open the APK file using Android's Files app or file manager.
3. If Android asks to allow app installs from your file manager/browser, follow that prompt for that source app only.
4. Tap **Install**, then launch **UNO X** from your app drawer or home screen.

### Update Considerations
Future updates (`versionCode > 1`) signed with the same release certificate (`uno_x_release`) can be installed directly over `v1.0.0` while preserving saved local settings.
