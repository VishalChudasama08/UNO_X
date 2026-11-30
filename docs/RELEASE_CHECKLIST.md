# UNO X — Stage 5 Release Gate & Checklist

**Final Approval State:** **APPROVED & RELEASED (Direct Signed APK)** — `UNO X v1.0.0 (Build 1)` verified cleanly on `2026-11-30`.

---

## 1. Release Gate (Source & Automated QA)
- [x] Stage 4 QA status reviewed (`91/91` tests pass, `88.3%` coverage, zero open Critical defects).
- [x] `flutter analyze` → `No issues found! (ran in 2.5s)`.
- [x] `flutter test` → `00:17 +91: All tests passed!`.
- [x] Offline dependencies verified (`flutter` SDK only; `cupertino_icons` removed cleanly).
- [x] Custom rules, CPU legal-action/fairness boundaries, overlays, hidden UNO timer, spectator `1×–4×`, pause/background safety verified.

## 2. Identity, Orientation, Assets & Security
- [x] `applicationId`: `com.example.uno_x` (verified in `aapt2 dump badging`).
- [x] Display label: `UNO X` (`application-label:'UNO X'`).
- [x] Version: `1.0.0+1` (`versionName = 1.0.0`, `versionCode = 1`).
- [x] Orientation: `sensorLandscape` (landscape-left and landscape-right only).
- [x] App Icon: Branded adaptive UNO X vector (`mipmap-anydpi-v26`) + legacy `mdpi`–`xxxhdpi` PNGs (`0` Flutter template icon left).
- [x] Splash Screen: Dark Obsidian Slate `#0E131B` (`launch_background.xml`, `Theme.Black.NoTitleBar`).
- [x] Security / Privacy: Zero `INTERNET` permission, zero debuggable flag, zero analytics, zero hard-coded secrets; `git check-ignore -v` verified `uno_x/android/key.properties` and `release/UNO_X_v1.0.0.apk` ignored.
- [x] Fail-Closed Signing Guard Verified: Release build fails closed when signing credentials are removed.

## 3. Signing, Packaging & Physical Device Verification
- [x] Private release keystore provisioned locally (`C:\Users\visha\uno_x_release.jks`) and wired via untracked `uno_x/android/key.properties`.
- [x] Signed Universal Release APK built (`flutter build apk --release`, `204.8s`, icons tree-shaken `99.7%`).
- [x] Copied unmodified artifact to `release/UNO_X_v1.0.0.apk` (`49,864,894` bytes / `47.6 MB`, ABIs `arm64-v8a`, `armeabi-v7a`, `x86_64`).
- [x] Verified signature cleanly via Android SDK `apksigner verify`: **Verifies** (`APK Signature Scheme v2: true`, `RSA 2048`, cert SHA-256 `6f61b4f0b43474bc60aeea964562da0a218bda972cc31b6eb5c3fdf3f01ae22d`).
- [x] Generated `release/SHA256SUMS.txt` (`6D3B587AF9599501B66618E3430E225735847F815E9B671C2AD1F839E4A7331E`).
- [x] Installed cleanly onto physical `RMX2001` (`VG45XKGMSKXSZTDI`, Android 11 API 30) after fresh uninstall of prior debug build (`Performing Streamed Install / Success`).
- [x] Offline release smoke test executed (`svc wifi disable; svc data disable` during live match): Welcome → Settings (`Emerald Felt`) → Draw/CPU turns → Back Pause overlay → OS `force-stop` relaunch persistence (`919 ms` cold start, zero Flutter/Dart `logcat` errors).
- [x] Release notes (`release/RELEASE_NOTES.md`), Release Guide (`docs/RELEASE_GUIDE.md`), Known Issues (`docs/KNOWN_ISSUES.md`), Project Status (`docs/PROJECT_STATUS.md`), and Stage 5 Report (`docs/phase_reports/STAGE_05_REPORT.md`) complete.
