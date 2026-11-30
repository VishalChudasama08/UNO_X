# Known Issues & Intentional Parity Preservations

**Last Updated:** 2026-11-30  
**Project:** `uno/` (Native Flutter Android)

---

## 1. Original Reference Quirks Faithfully Preserved

1. **Missed UNO Call Penalty Disabled in `uno_vertical` v1.0:**
   - In `uno_web/uno_vertical/js/game.js:2796-2806`, `checkCallPenalty()` has the 2-card penalty branch commented out in the reference source, so failing to tap `"1"` (`button_call.png`) within `lastCardCallTimer` (`1.0s`) advances the turn without adding 2 penalty cards.
   - The Flutter engine preserves this exact `uno_vertical` v1.0 behavior.
2. **Single Card Theme (`themes1`):**
   - `themes_arr` in `uno_vertical/js/game.js` only defines `themes1`, so Options Page 2 left/right theme arrows play `sound_click.mp3` and remain on theme `0` (`themes1`).
3. **CPU Wild-Only Color Fallback Bug Fixed:**
   - Original `game.js:1647` referenced `gameData.loopColors.length` (which is `undefined` in JS) when an AI hand held only wild/special cards. Flutter fixes this safely to pick uniformly from `CardColor.values`.
4. **Charity Card Banner Spelling:**
   - Original `cards_arr.specials[3].text` had the typo `'HADN 2 CARDS TO TARGETED PLAYER'`. Flutter renders the clean spelling `'HAND 2 CARDS TO TARGETED PLAYER'`.

---

## 2. Asset Licensing & Unused Reference Files

1. **Asset Redistribution Rights:**
   - No `LICENSE`, `NOTICE`, or attribution file exists inside `uno_web/`. All copied original images, card artwork, font (`bpreplaybold`), and `.mp3` audio files are marked `Verify License / Commercial Rights Before Distribution` in `REFERENCE_ASSET_INVENTORY.md`.
2. **Portrait-First Orientation:**
   - Locked to `DeviceOrientation.portraitUp` on Android phones (`main.dart`) to deliver the primary portrait layout (`768×1024`) cleanly across `9:20` / `9:16` displays without accidental rotation shifts.
3. **Unused Web-Only Features Excluded:**
   - Disabled multiplayer socket hooks (`button_local`, `button_online`), social-share buttons (`shareEnable = false`), and browser fullscreen button (`button_fullscreen`) from `uno_vertical` are intentionally omitted in the offline Android build.
