# UNO X — Android Release & Signing Guide

## 1. Project Identity & Environment
- **Flutter Project Root:** `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x`
- **Flutter / Dart:** Flutter `3.47.7` (`channel stable`), Dart `3.13.5` (`windows_x64`), DevTools `2.60.0`
- **JDK:** OpenJDK `21` (`C:\Program Files\Java\jdk-21`)
- **Gradle / AGP / Kotlin:** Gradle `9.3.1`, AGP `9.1.0`, `org.jetbrains.kotlin.android` `2.4.0` (`Kotlin 2.2.21`)
- **Application ID:** `com.example.uno_x`
- **Display Name:** `UNO X`
- **Version:** `1.0.0+1` (`versionName = 1.0.0`, `versionCode = 1`)
- **Android SDK (`FlutterExtension.kt`):** `minSdk = 24` (Android 7.0), `targetSdk = 36`, `compileSdk = 36`, `ndkVersion = 28.2.13676358`
- **Orientation:** `sensorLandscape` (landscape left and landscape right only)
- **Permissions:** Zero `INTERNET` or runtime privacy permissions; 100% offline.

---

## 2. Secure Release Signing Setup (Never Commit Secrets)

Release builds in `uno_x/android/app/build.gradle.kts` are **fail-closed**: Gradle refuses to assemble or bundle a release variant without valid release signing credentials (never falls back to debug keys).

### Option A — Generate a Private Android Keystore Locally (First Time Only)
Store your keystore **outside** the tracked repository directory (or in an ignored path), and keep an encrypted offline backup. **Losing your signing keystore prevents publishing future updates under the same Android package identity.**

```powershell
keytool -genkey -v `
  -keystore "$env:USERPROFILE\uno_x_release.jks" `
  -storetype JKS `
  -keyalg RSA `
  -keysize 2048 `
  -validity 10000 `
  -alias uno_x_release
```
`keytool` will prompt interactively for passwords without echoing them into command history or chat logs.

### Option B — Configure Local Untracked `android/key.properties`
Copy `uno_x/android/key.properties.example` to `uno_x/android/key.properties` (already listed in `.gitignore`):
```properties
storeFile=C:\\Users\\<YOUR_USER>\\uno_x_release.jks
storePassword=<ENTER_LOCALLY>
keyAlias=uno_x_release
keyPassword=<ENTER_LOCALLY>
```

### Option C — Or Supply Environment Variables Per Terminal Session
```text
ANDROID_KEYSTORE_PATH
ANDROID_KEYSTORE_PASSWORD
ANDROID_KEY_ALIAS
ANDROID_KEY_PASSWORD
```

---

## 3. Reproducible Release Build Commands

Run from `D:\Happy_Coding\My_Code_In_Github\UNO_X\uno_x`:

```powershell
flutter --version
dart --version
flutter pub get --offline
flutter analyze
flutter test
# Universal installable release APK (recommended for broad offline sharing):
flutter build apk --release
# Or arm64-only APK (for modern 64-bit phones like RMX2001 when other ABIs are uncached offline):
flutter build apk --release --target-platform android-arm64
# Optional store upload bundle (AAB, not directly APK-installable):
flutter build appbundle --release
```

Expected Gradle outputs before copying to `release/`:
- Universal APK: `uno_x/build/app/outputs/flutter-apk/app-release.apk`
- AAB (optional): `uno_x/build/app/outputs/bundle/release/app-release.aab`

Final delivery staging folder:
- `release/UNO_X_v1.0.0.apk`
- `release/UNO_X_v1.0.0.aab` *(if built)*
- `release/SHA256SUMS.txt`
- `release/RELEASE_NOTES.md`

---

## 4. Signature & Integrity Verification Commands

Verify APK signature using Android SDK build-tools (`36.1.0`):
```powershell
& "$env:ANDROID_HOME\build-tools\36.1.0\apksigner.bat" verify --verbose --print-certs "release\UNO_X_v1.0.0.apk"
```

Verify SHA-256 checksum on Windows PowerShell:
```powershell
Get-FileHash "release\UNO_X_v1.0.0.apk" -Algorithm SHA256
```

Install and launch on a USB-connected physical Android phone:
```powershell
adb devices
adb install -r "release\UNO_X_v1.0.0.apk"
adb shell am start -W -n com.example.uno_x/.MainActivity
```

---

## 5. Future Release Updates
1. Increment both parts of `version:` in `uno_x/pubspec.yaml` (for example `1.0.0+1` → `1.0.1+2`; `versionCode` after `+` must strictly increase for every store upload).
2. Run `flutter analyze` and `flutter test` before building.
3. Sign with the exact same release keystore (`uno_x_release`), verify with `apksigner`, update `release/SHA256SUMS.txt` and `release/RELEASE_NOTES.md`, and smoke-test update installation over the prior version on a physical phone.
