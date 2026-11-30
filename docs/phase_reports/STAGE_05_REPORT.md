# UNO X — Stage 5 Final Release Report

**Stage:** 5 of 5 — Final Android Release, Signing, APK/AAB Packaging, Installation Verification & Delivery  
**Status:** **Complete & Verified**  
**Release Date:** `2026-11-30`  
**Workspace Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X`  
**Flutter Project Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x`

---

## 1. Executive Summary
Stage 5 completed the production signing configuration, UNO X launcher icon & dark launch splash branding, fail-closed Gradle release verification, Universal release APK build (`release/UNO_X_v1.0.0.apk`), cryptographic signature verification via `apksigner`, SHA-256 integrity manifest (`release/SHA256SUMS.txt`), and fresh-install offline smoke testing on the developer's USB-connected `RMX2001` Android 11 phone.

---

## 2. Pre-Release Audit & Source / Test Status
- Reviewed Stage 4 QA outputs (`STAGE_04_REPORT.md`, `QA_TEST_RESULTS.md`, `KNOWN_ISSUES.md`): zero open Critical/High functional bugs.
- Executed inside `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x` against the final source & Android resources:
  - `flutter analyze` → `No issues found! (ran in 2.5s)`
  - `flutter test` → **`00:17 +91: All tests passed!`** (`91` passed, `0` failed, `0` skipped)
  - Offline dependency check: zero external runtime packages (`flutter` SDK only; `cupertino_icons` removed cleanly in Stage 4).

---

## 3. Toolchain Versions
- **Flutter SDK:** `3.47.7` (`channel stable`, revision `abaf9c5237`)
- **Dart SDK:** `3.13.5` (`windows_x64`)
- **DevTools:** `2.60.0`
- **JDK:** OpenJDK `21` (`C:\Program Files\Java\jdk-21`)
- **Gradle / AGP / Kotlin:** Gradle `9.3.1`, AGP `9.1.0`, `org.jetbrains.kotlin.android` `2.4.0` (`Kotlin 2.2.21`)
- **Android SDK (`FlutterExtension.kt`):** `minSdk = 24` (Android 7.0), `targetSdk = 36`, `compileSdk = 36`, `ndkVersion = 28.2.13676358`

---

## 4. Application Identity & Versioning
- **Application ID / Package Name:** `com.example.uno_x` (verified in `aapt2 dump badging`)
- **Display Name:** `UNO X` (`application-label:'UNO X'`)
- **Version:** `1.0.0+1` (`versionName = 1.0.0`, `versionCode = 1`) — preserved cleanly as the initial `v1.0.0` release.
- **Flavours:** None (`standard` single release variant).

---

## 5. Signing Approach & Verification
- **Keystore Location (Local Private, Untracked):** `C:\Users\visha\uno_x_release.jks` (`keyAlias = uno_x_release`), wired via untracked `uno_x/android/key.properties`.
- **Fail-Closed Gradle Enforcement (`uno_x/android/app/build.gradle.kts`):** Tested that removing credentials causes `assembleRelease` to fail cleanly (`EXIT=1`, `"UNO X release signing is not configured"`) with zero debug-signing fallback.
- **VCS Isolation (`git check-ignore -v`):** Confirmed `uno_x/android/key.properties` and `release/UNO_X_v1.0.0.apk` are excluded by `.gitignore`. No secrets exist in repo files or logs.
- **Signature Verification (`apksigner verify --verbose --print-certs`):**
  - Result: **`Verifies`** (`APK Signature Scheme v2: true`, `Number of signers: 1`)
  - Key Algorithm / Size: `RSA`, `2048` bits
  - Signer Certificate Subject DN: `CN=v8, OU=v8, O=v8, L=v8, ST=v8, C=Unknown`
  - Signer Certificate SHA-256 Digest: `6f61b4f0b43474bc60aeea964562da0a218bda972cc31b6eb5c3fdf3f01ae22d`

---

## 6. Build Commands & Deliverable Artifact Details
- **Command Executed:** `flutter build apk --release` (`204.8s` in `uno_x`)
- **Primary Artifact Path:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\release\UNO_X_v1.0.0.apk`
- **Exact File Size:** `49,864,894` bytes (`47.6 MB` Universal APK)
- **Bundled Native ABIs (`aapt2 dump badging`):** `arm64-v8a`, `armeabi-v7a`, `x86_64`
- **SHA-256 Checksum (`release/SHA256SUMS.txt`):**
  `6D3B587AF9599501B66618E3430E225735847F815E9B671C2AD1F839E4A7331E  UNO_X_v1.0.0.apk`
- **AAB Status:** Not built (`APK` direct installation prioritized per distribution target; `flutter build appbundle --release` is ready & documented in `docs/RELEASE_GUIDE.md` if Google Play upload is ever requested).

---

## 7. Size & Asset Optimizations
- Branded adaptive vector UNO X launcher icon (`mipmap-anydpi-v26/ic_launcher.xml`, `ic_launcher_round.xml`, `drawable/ic_launcher_foreground.xml`, `ic_launcher_background.xml`) + fallback PNGs (`mipmap-mdpi`..`xxxhdpi`), eliminating Flutter's placeholder logo.
- Dark Obsidian `#0E131B` launch theme (`launch_background.xml`, `Theme.Black.NoTitleBar`), eliminating white launch flash.
- Flutter Material icon tree-shaking reduced `MaterialIcons-Regular.otf` from `1,645,184` to `4,292` bytes (`99.7%` reduction).
- Zero external runtime dependencies (`cupertino_icons` removed in Stage 4); Universal fat APK totals `49,864,894` bytes across 3 ABIs.

---

## 8. Installation, Device & Offline Verification (`RMX2001`)
- **Device:** `RMX2001` (`VG45XKGMSKXSZTDI`, `android-arm64`, Android `11` API `30`, `2400x1080` landscape) — zero Android emulators installed or used.
- **Fresh Installation:** Uninstalled prior debug-signed build (`adb uninstall com.example.uno_x`), installed exact signed `UNO_X_v1.0.0.apk` (`Performing Streamed Install / Success`).
- **Offline Smoke Test (`svc wifi disable; svc data disable` during gameplay):**
  - Landscape lock (`SurfaceOrientation: 1`) confirmed on cold launch.
  - Navigated Welcome → Settings (selected `Emerald Felt`) → Main Menu → 4-player Match Setup → Active Gameplay (`DRAW (86)`, `CPU 3 played red 1`, rotated `previousDiscard` under `1 Red` top discard, highlighted newly drawn `+4`, hidden CPU difficulties).
  - Pressed Android Back (`KEYCODE_BACK`) → `Game Paused` dimmed overlay appeared cleanly.
  - Executed OS `am force-stop com.example.uno_x` + cold relaunch (`TotalTime: 919 ms`, Impeller OpenGLES backend): **Emerald Felt** theme persisted across process kill and new match dealt cleanly (`Opening YELLOW Reverse` set starting colour `YELLOW` without activating Reverse).
  - Checked `adb logcat`: **zero Flutter or AndroidRuntime errors/exceptions**; Wi-Fi & mobile data restored cleanly afterwards.
- **Manual Sensory Checks (`QA-MAN-01`, `QA-MAN-02`):** Physical 180° wrist orientation flip and human speaker/haptics feel remain noted as human-manual items in `docs/QA_TEST_RESULTS.md`.

---

## 9. Offline & Security Review
- `aapt2 dump badging` confirmed **zero `INTERNET` permission** and **zero `application-debuggable` flag**.
- Zero remote assets, fonts, analytics, crash reporters, or accounts exist anywhere in source.
- Zero signing passwords, keystores, or private data exist in tracked files or logs.

---

## 10. Known Issues & Limitations
- **`KI-001` / `KI-002`:** Unfinalized turn-1 starter policy (`ProvisionalFirstPlayerPolicy`) and insufficient-card penalty abort policy (`UnresolvedInsufficientCardsPolicy`) remain isolated per Stages 1–4.
- **`KI-003`:** Background Music toggle persists as a clean audio hook without bundled audio assets; SFX uses system tactile audio + haptics.
- **`com.example.uno_x` ID:** Ready for direct sideloading/sharing; update package ID prior to initial Google Play Store submission if publishing under a developer domain later.

---

## 11. Artifact Paths & Reproduction
- **APK:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\release\UNO_X_v1.0.0.apk`
- **Checksums:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\release\SHA256SUMS.txt`
- **Release Notes:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\release\RELEASE_NOTES.md`
- **Release Guide & Checklist:** `docs/RELEASE_GUIDE.md`, `docs/RELEASE_CHECKLIST.md`
- **Reproduce Build:** Ensure `uno_x/android/key.properties` or `ANDROID_KEYSTORE_*` env vars are set, then run `flutter pub get --offline && flutter analyze && flutter test && flutter build apk --release` in `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x`.

---

## 12. Final Delivery Status
**RELEASED & VERIFIED FOR DIRECT ANDROID APK INSTALLATION (`UNO X v1.0.0+1`).**
