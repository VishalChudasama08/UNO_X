# UNO X — Visual Redesign, Audio & Dual Game Modes Test Plan

## 1. Scope
Covers all Phase B–F enhancements without regressing any of the 91 Stage 1–5 baseline tests:
- **Dual Game Modes:** `ClassicGameEngine` (`classic`) vs. `UnoGameEngine` (`unoX`) implementing `UnoSessionEngine`.
- **Classic Verified Rules (Q1–Q4 + Scoring):** 108-card deck, opening card effects excluding `Wild +4`, `Wild +4` anytime playability, draw-only-if-no-playable + forced play of drawn playable card, `2000 ms` UNO window with `+2` penalty, and Candidate A cumulative scoring (`100–500` target).
- **Flutter-Native Portrait-First UI:** `Royal Cobalt` backdrop (`TableBackdrop`), vector `UnoCardWidget` faces/backs, `WelcomeScreen`, `MainMenuScreen`, `GameSetupScreen` (mode selector + target score), portrait & compact landscape `GameplayScreen`, `WildColourOverlay`, `ClassicRoundSummaryOverlay`, `HowToPlayScreen` tabs, `ResultsScreen`.
- **Reference Controls & Animations:** Single-tap card play, press lift, horizontal scroll/scrub, invalid tap shake + toast, blocked-draw toast, `ActionEffectBanner`, discard slide/scale snap + colour ripple, finite draw-pile & `UNO!` pulse cues, and reduced-motion gating.
- **Offline Audio & Persistence:** Synthesized `.wav` SFX & background music via `audioplayers`, independent `musicEnabled`/`musicVolume` & `sfxEnabled`/`sfxVolume`, lifecycle pause/resume, and real Android phone hardware (`RMX2001` / `VG45XKGMSKXSZTDI`, API 30).

## 2. Automated Verification Matrix
| Suite / File | Focus | Expected Verification |
|---|---|---|
| `test/engine/classic_rules_test.dart` | Classic 108 deck, Q1–Q4 rules, scoring | Exact deck, Q1 Skip/Reverse/+2/Wild, Q2 +4 anytime, Q3 forced drawn play, Q4 2000ms `+2` timeout, scoring weights |
| `test/engine/mode_isolation_test.dart` | Full Classic & UNO-X isolation | Full seeded 4p Classic multi-round match reaches `100+` goal without `skipEveryone`; UNO-X preserves 116 cards & zero points |
| `test/presentation/mode_selection_test.dart` | Mode setup, HowToPlay, Portrait `400×800` | Classic + 300pt badge, HowToPlay mode tabs, zero overflow across Welcome→Menu→Setup→Gameplay in `400×800` portrait |
| `test/presentation/hand_gestures_and_overlays_test.dart` | Reference Single-Tap Controls & Overlays | Single-tap legal play, invalid tap reject toast, horizontal scrub safety, Wild/+2/NormalDraw overlays |
| `test/presentation/audio_and_settings_test.dart` | Offline Audio, Independent Volumes & Settings | Gesture gating, separate Music/SFX mute & volume sliders, pause/resume lifecycle, `AppSettings` JSON serialization |
| Existing Stage 1–4 Baseline (`91` tests) | UNO-X Engine, CPU AI, QA Matrix | Zero regression across all 91 baseline tests |

## 3. Physical Android Device Testing Protocol (`RMX2001` / `VG45XKGMSKXSZTDI`)
1. Confirm `adb devices` & `flutter devices` show `VG45XKGMSKXSZTDI` online/authorized (zero emulators).
2. Iteratively build debug APK (`flutter build apk --debug`), install (`adb install -r`), launch (`monkey`), exercise both **Classic UNO** and **UNO X Custom** portrait flows + Settings sliders, inspect `adb logcat`, capture ADB PNGs, and verify `dumpsys audio` audio focus.
