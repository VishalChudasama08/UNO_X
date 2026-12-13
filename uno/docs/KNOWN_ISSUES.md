# Known Issues & Intentional Parity Preservations

**Last Updated:** 2026-12-13  
**Project:** `uno/` (Native Flutter Android)

---

## 1. Reference Decisions & Fixes Applied

1. **Audio Overlap & BGM Focus Loss Fix (`audio_service.dart`, Fixed 2026-12-13):**
   - **Root Cause:** After reducing `_sfxPoolSize` from `8` to `4` and switching BGM mute/pause from `0.0` volume to `pause()`/`resume()`, two latent issues surfaced in gameplay:
     1. Default `audioplayers` Android context (`AndroidAudioFocus.gain`) on SFX players stole audio focus from `_musicPlayer`, triggering native `pause()` in `audioplayers_android`'s `WrappedPlayer.onLoss` while leaving Dart `player.state == PlayerState.playing`.
     2. Android `SoundPoolPlayer` (`PlayerMode.lowLatency`) emits no `onCompletion`, so pooled slots remained `PlayerState.playing`, tripped `player.stop()` on every blind round-robin reuse across 4 slots, and accumulated stale `urlToPlayers`/`streamId` entries with `ReleaseMode.stop` across repeated games.
   - **Fix:** Added explicit `AudioContext` isolation (`music`: `AndroidAudioFocus.gain`; global & SFX: `AndroidAudioFocus.none` + iOS `mixWithOthers`), restored an 8-slot lazy SFX pool (`6 lowLatency` with explicit release before reuse + `2 mediaPlayer` for long fanfares `action`/`point`/`round`/`winner`/`result`), tracked synchronous `inFlight` + monotonic duration windows without timers so only the oldest active SFX is evicted on exhaustion (never `_musicPlayer`), suspended both music and SFX on pause, and added `AudioBackend`/`NoOpAudioBackend` seam + 6 unit tests in `test/services/audio_overlap_test.dart`.
2. **UNO `"1"` Call 2-Card Penalty Active (User-Approved Enhancement from `uno_vertical/uno`):**
   - In `uno_web/uno_vertical/js/game.js:2796-2806`, `checkCallPenalty()` had its 2-card penalty branch commented out, whereas `uno_web/uno_vertical/uno/index.html` (`CUnoController`) enforces the standard 2-card penalty within `2.0s`.
   - Per user request, the Flutter app enables the `2.0s` UNO call window and 2-card penalty (`PENALTY 2 CARDS` banner + `sound_warning.mp3` + pulsing `button_call.png`), while keeping `button_call.png` / `button_called.png` identical to `uno_vertical`.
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
