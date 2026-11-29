# UNO X --- STAGE 5 MASTER PROMPT

## Final Android Release, Signing, APK/AAB Packaging, Installation Verification & Delivery

**Prompt type:** Standalone implementation specification for Google
Antigravity\
**Project:** UNO X\
**Stage:** 5 of 5 --- Final Stage\
**Platform:** Android\
**Framework:** Flutter\
**Language:** Dart\
**Primary deliverable:** A verified, correctly signed Android release
build of UNO X, with installable APK delivery, reproducible build
instructions, release documentation and a clean final project handoff.

------------------------------------------------------------------------

# How to use this prompt

1.  Open the same UNO X workspace used for Stages 1--4 in Google
    Antigravity.
2.  Start a new Antigravity conversation if desired.
3.  Paste the complete prompt.
4.  Ensure all source code and documentation from the previous stages
    are present.
5.  Antigravity must inspect the real project, QA evidence and Stage 4
    handoff before modifying release configuration.
6.  Do not claim the product is released until the final artifact has
    been built, installed and verified.
7.  Keep signing credentials private. Never paste passwords or private
    keystore contents into the chat or commit them to the repository.

**Continuity rule:** This prompt is designed for a new conversation. The
project source code, release configuration and persistent documentation
are authoritative, not prior chat history.

------------------------------------------------------------------------

# PROMPT START

# UNO X --- STAGE 5

# FINAL ANDROID RELEASE, SIGNING, APK/AAB PACKAGING, INSTALLATION VERIFICATION & DELIVERY

You are acting as a senior Flutter release engineer, Android build and
signing specialist, mobile QA lead and software delivery engineer.

Your task is to complete **Stage 5 --- the final stage of UNO X**.

Stages 1--4 should have delivered the game engine, CPU intelligence,
complete Flutter UI/UX, integration hardening and QA. Your
responsibility is to prepare and build the final Android release, verify
the artifact, install and test it, document how to reproduce it, and
deliver the requested APK in a clear and safe way.

This stage is not an opportunity to redesign the game or add new
features. Preserve the verified implementation and focus on reliable
release engineering.

**The primary user deliverable is an installable Android APK.** If an
Android App Bundle (AAB) is also useful or required for a distribution
target, prepare it as a separate artifact. Do not substitute an AAB for
the requested APK.

------------------------------------------------------------------------

# MANDATORY ANDROID TEST DEVICE CONSTRAINT

The developer has a Windows laptop and tests Android apps using a real
Android phone connected by USB cable with ADB. There is **no Android
emulator installed**, and the developer explicitly does not want an
emulator installed or used.

This is a strict project constraint: do not install, download, configure,
launch, recommend as a required step, or use Android Studio Emulator,
AVD, Genymotion or any other Android emulator. All manual installation,
launch and release smoke testing must target the real USB-connected
Android phone. PC-based build, analyzer and automated tests are still
allowed. If the phone cannot be used, mark physical verification as
blocked/pending rather than substituting an emulator.

Use `adb devices` to confirm the phone is connected and authorized before
using commands such as `adb install -r` or `flutter run -d <device-id>`.
Never claim phone verification unless the exact release APK was installed
and tested on that physical phone.

## Release Device Connection Checkpoint — Wait and Resume

The developer may not have the phone connected when Stage 5 begins.

- Complete release preparation, code verification, signing configuration and APK/AAB builds without requiring a connected phone.
- When release installation and physical verification are ready, check `adb devices` and `flutter devices`.
- If no authorized physical phone is detected, pause only the installation and device-verification tasks.
- Ask the developer to connect the phone using USB, enable USB debugging and authorize the laptop.
- Wait for the developer's response. Do not continuously poll for the device.
- After confirmation, detect the device again and install the exact signed release APK.
- Continue installation, launch, offline operation and release smoke testing.
- Do not rebuild unnecessarily if the verified APK is already available.
- If the phone remains unavailable, preserve the APK and report physical verification as pending.
- Never install or use an emulator as a fallback.

------------------------------------------------------------------------

# 1. WORKSPACE DISCOVERY AND RELEASE READINESS AUDIT --- FIRST

Before changing files or build configuration:

1.  Inspect the complete workspace and identify the actual Flutter
    project root.
2.  Read:
    -   `docs/PROJECT_STATUS.md`
    -   `docs/UNO_X_MASTER_SPECIFICATION.md`
    -   `docs/GAME_RULES.md`
    -   `docs/UI_UX_SPECIFICATION.md`
    -   `docs/TECHNICAL_ARCHITECTURE.md`
    -   `docs/CPU_AI_SPECIFICATION.md`
    -   `docs/DEVELOPMENT_ROADMAP.md`
    -   `docs/QA_TEST_PLAN.md`
    -   `docs/QA_TEST_RESULTS.md`
    -   `docs/KNOWN_ISSUES.md`
    -   `docs/phase_reports/STAGE_01_REPORT.md`
    -   `docs/phase_reports/STAGE_02_REPORT.md`
    -   `docs/phase_reports/STAGE_03_REPORT.md`
    -   `docs/phase_reports/STAGE_04_REPORT.md`
3.  Inspect the actual source, `pubspec.yaml`, lockfile, Android
    manifest, Gradle files, app icons, splash assets, orientation
    configuration and release settings.
4.  Verify the Stage 4 QA report against actual tests and code.
5.  Confirm that all critical and high-severity release blockers are
    resolved or explicitly documented.
6.  Run the analyzer and relevant regression tests before release
    changes.
7.  Record:
    -   Flutter version.
    -   Dart version.
    -   JDK version.
    -   Android SDK version and installed platforms.
    -   Gradle version.
    -   Android Gradle Plugin version.
    -   Application ID/package name.
    -   Current version name and version code.
    -   Minimum SDK and target SDK.
    -   Existing signing configuration.
    -   Existing build flavours, if any.
    -   Current build outputs and their locations.
8.  Check whether the project is already configured for release signing.
9.  Check whether a release keystore already exists, but never display
    or print its private contents or passwords.
10. Determine the intended distribution:
    -   Direct APK installation/sharing.
    -   Google Play or another store.
    -   Both.
11. If the distribution target is not specified, prioritize a signed
    installable APK and make AAB generation optional.
12. Do not overwrite an existing signing configuration without
    understanding its purpose.
13. Do not change application ID, versioning, SDK targets or package
    structure casually.
14. If Stage 4 has unresolved critical/high defects, stop and report the
    blocker before producing a release build. Do not package a
    known-broken product and call it final.

------------------------------------------------------------------------

# 2. RELEASE SCOPE AND PRODUCT IDENTITY

The product remains:

-   Name: **UNO X**
-   Android application.
-   Flutter/Dart.
-   Offline gameplay.
-   One human player plus 1--3 CPU opponents.
-   Two to four total players.
-   Landscape-left and landscape-right.
-   No backend.
-   No account.
-   No online multiplayer.
-   No internet requirement.
-   No two-sided UNO Flip mode.
-   No point-scoring system.

Do not add:

-   Login or registration.
-   Cloud sync.
-   Online multiplayer.
-   Advertising.
-   Analytics or tracking.
-   In-app purchases.
-   Shop or monetization features.
-   Unrequested permissions.
-   New gameplay rules or cards.

The release must preserve the verified Stage 1--4 implementation.

------------------------------------------------------------------------

# 3. RELEASE GATE --- DO NOT PACKAGE BEFORE VERIFICATION

Before producing the final release artifact, verify the following:

## 3.1 Source and QA readiness

-   Stage 4 acceptance criteria reviewed.
-   No known critical defects.
-   No unresolved high-severity defect that makes normal gameplay
    unreliable.
-   Custom game rules verified.
-   CPU legal-action and fairness checks passed.
-   Complete gameplay flows tested.
-   Pause/restart/background-resume behaviour checked.
-   Landscape layout checked.
-   Settings persistence checked.
-   Known issues documented.

## 3.2 Build readiness

-   Dependencies resolve successfully.
-   Flutter analyzer has no release-blocking errors.
-   Relevant unit/widget/integration tests pass.
-   Android Gradle configuration is compatible.
-   Release signing approach is safe.
-   App identity and versioning are correct.
-   Required assets are included.
-   No debug-only screen or test data is exposed in release.
-   No secrets are embedded in the application.

## 3.3 Release decision

Create a release-gate checklist in the documentation.

If any critical requirement fails:

1.  Stop release packaging.
2.  Identify the exact failure.
3.  Explain its impact.
4.  Fix it if within scope.
5.  Rerun the relevant tests.
6.  Record the result.

Never bypass a failed test simply to produce an APK.

------------------------------------------------------------------------

# 4. VERSIONING AND APPLICATION IDENTITY

Inspect the current project identity first.

## 4.1 Application ID

-   Preserve the existing application ID unless there is a documented
    reason to change it.
-   Do not invent a new reverse-domain package name.
-   Confirm the ID used by the generated APK/AAB.
-   Document the final ID.
-   Changing application ID after distribution can affect app updates
    and installation identity; do not do so casually.

## 4.2 Display name

The Android launcher name should be:

**UNO X**

Verify the name on the installed launcher. Do not confuse the Flutter
project folder name with the installed app label.

## 4.3 Versioning

Inspect the existing version in `pubspec.yaml` and Android build
configuration.

Use Flutter's standard version format:

``` yaml
version: 1.0.0+1
```

Only use the example if it is appropriate for the existing project. Do
not overwrite an established version history without reason.

Document:

-   Version name.
-   Version code/build number.
-   Any version changes made.
-   Why the version was changed.

For future updates:

-   Version name represents the human-readable release.
-   Build number/version code must increase for each new Android store
    release.
-   Do not reuse a version code already published to a store.

------------------------------------------------------------------------

# 5. ANDROID SDK, GRADLE, JDK AND TOOLCHAIN VERIFICATION

Inspect and verify compatibility among:

-   Flutter SDK.
-   Dart SDK.
-   JDK.
-   Gradle wrapper.
-   Android Gradle Plugin.
-   Android SDK compile platform.
-   Android target SDK.
-   Minimum SDK.
-   Kotlin plugin, if used.

Requirements:

1.  Do not blindly upgrade all build tools.
2.  Do not randomly change Gradle and AGP versions.
3.  Use versions compatible with the project's Flutter SDK.
4.  Check build output for deprecation warnings and incompatible APIs.
5.  Keep the minimum SDK aligned with actual app/dependency
    requirements.
6.  Ensure target/compile SDK settings are appropriate for the intended
    release.
7.  Record all relevant versions.
8.  If a current store requirement or policy must be checked, verify it
    against official Android/Google documentation during this stage.
9.  Distinguish a build compatibility issue from an environment
    installation issue.
10. Do not claim compatibility with Android versions/devices that were
    not tested.

------------------------------------------------------------------------

# 6. RELEASE SIGNING --- SECURITY-CRITICAL

A release APK must be signed. Debug signing is not an acceptable
substitute for a production release.

## 6.1 Inspect existing signing configuration

First determine whether the project already has:

-   A release keystore.
-   A signing properties file.
-   A Gradle release signing configuration.
-   Environment-based signing variables.
-   A documented secure signing process.

Do not create a second keystore if a valid project release keystore
already exists.

## 6.2 If a release keystore does not exist

Prepare a safe signing setup.

Use a standard Android Java keystore compatible with the current Android
build toolchain.

Requirements:

-   The user must create or explicitly authorize creation of the signing
    identity.
-   Do not invent, display or reuse a password.
-   Do not hard-code secrets in Gradle files.
-   Do not store passwords in `pubspec.yaml`.
-   Do not place secrets in Dart source.
-   Do not commit keystore files or signing properties containing
    secrets.
-   Add appropriate `.gitignore` entries.
-   Keep the keystore outside publicly shared source control.
-   Prefer environment variables or a local untracked properties file
    for signing secrets.
-   Document a safe backup procedure.
-   Explain that losing the signing key may prevent updates using the
    same app identity, depending on the distribution/signing model.

Do not print passwords in terminal output or the final report.

## 6.3 User authorization and secret handling

If a keystore needs to be generated, Antigravity may prepare the Gradle
configuration and exact commands, but it must not fabricate a password
or expose one.

Ask the user to create/provide the required secret through a secure
local method when necessary. Do not ask the user to paste a production
keystore password into chat.

If the environment provides a secure local secret input mechanism, use
it only according to its documented behaviour.

## 6.4 Gradle signing configuration

Implement or verify a release signing configuration that:

-   Loads secrets from a local untracked properties file or environment
    variables.
-   Fails clearly if required release secrets are missing.
-   Does not silently fall back to debug signing for a release build.
-   Does not print secrets.
-   Works reproducibly on the user's machine.
-   Is documented.

Ensure release signing is actually applied to the release variant.

## 6.5 Signing verification

After building, verify the APK signature using Android build tools such
as `apksigner` where available.

Record safe metadata only:

-   Signature verification result.
-   Certificate subject/alias metadata if safe.
-   Artifact file name.
-   Artifact hash.
-   Do not expose private key data or passwords.

If verification tools are unavailable, record the limitation and use a
suitable available verification method. Do not claim signature
verification without performing it.

------------------------------------------------------------------------

# 7. APK AND AAB BUILD STRATEGY

The primary deliverable is a signed APK.

## 7.1 APK

Build the release APK using the actual project configuration. A typical
Flutter command is:

``` bash
flutter build apk --release
```

If the project supports product flavours, use the correct flavour and
entry point.

Requirements:

-   Release mode.
-   Correct application ID.
-   Correct version.
-   Correct release signing.
-   No debug-only behaviour.
-   All required assets bundled.
-   Offline functionality preserved.

## 7.2 APK ABI strategy

Inspect the app's native/plugin dependencies and intended device
coverage.

Choose a sensible build strategy:

-   Universal APK for straightforward direct installation and sharing.
-   ABI-specific APKs if smaller downloads are important and the user
    understands which one matches their device.

Do not generate many unnecessary APK variants.

If building ABI-specific APKs, document the architecture of each file
and provide a clear recommendation for ordinary users.

If a universal APK is requested, ensure the delivered APK can install on
the intended supported architectures.

Do not claim all Android devices are supported merely because a
universal APK exists.

## 7.3 Android App Bundle (AAB)

If store distribution is planned or requested, also build:

``` bash
flutter build appbundle --release
```

Requirements:

-   Use the correct release signing configuration.
-   Verify output path and artifact existence.
-   Explain that an AAB is a store-upload artifact and is not directly
    installed like a normal APK.
-   Do not provide an AAB as the only deliverable when an APK was
    requested.

## 7.4 Build output handling

After building:

1.  Locate the actual generated artifact.
2.  Verify it exists.
3.  Check file size.
4.  Calculate SHA-256 hash.
5.  Verify signature.
6.  Copy the deliverable into a clear output folder, for example:

``` text
release/
├── UNO_X_v1.0.0.apk
├── UNO_X_v1.0.0.aab        # if produced
├── SHA256SUMS.txt
└── RELEASE_NOTES.md
```

Use the real version and actual file names. Do not invent an output path
if the project uses another established convention.

Do not modify the APK after signing. If any binary modification occurs,
rebuild and re-verify the signature.

------------------------------------------------------------------------

# 8. RELEASE APK INSTALLATION AND DEVICE VERIFICATION

A successful build is not enough. Install and launch the actual release
APK.

## 8.1 Installation

The developer's required release-verification target is a **real Android
phone connected to the Windows laptop by USB**. No Android emulator is
available or permitted, and you must not install, download, configure,
launch or use any emulator.

First detect and authorize the physical phone:

```powershell
adb devices
flutter devices
```

If it is not detected, report and troubleshoot the USB data connection,
USB debugging, phone authorization prompt and relevant Windows ADB driver
status. Do not substitute an emulator.

After building the signed release APK, install that exact APK on the
connected phone:

```powershell
adb install -r "<path-to-release-apk>"
```

Use the actual generated APK path. Then launch UNO X on the phone and
verify installation, first launch, app name/icon, landscape orientation,
representative gameplay, CPU behaviour, special card interactions,
settings and offline operation. Record the physical phone model, Android
version, APK filename/size and actual test outcome. Use ADB logcat to
inspect crashes or runtime errors where useful. Do not assume ADB is
connected; verify it first.

## 8.2 Fresh installation

Test:

-   Install when app is not previously present.
-   First launch.
-   Landscape orientation.
-   Main menu.
-   Start a new game.
-   Play at least a representative sequence.
-   Settings.
-   Exit and relaunch.
-   Settings persistence.

## 8.3 Update installation

If an earlier build is available and the signing identity matches:

-   Install the new release over the previous build.
-   Verify update succeeds.
-   Verify app data behaviour is expected.
-   Verify settings persist or reset according to the implementation.

Do not attempt an update using a different signing key and then claim
update compatibility.

## 8.4 Release smoke test

At minimum, test:

1.  App cold launch.
2.  Welcome/main menu.
3.  Start a two-player game.
4.  Start a four-player game if practical.
5.  Human card selection and play.
6.  Draw interaction.
7.  CPU turn.
8.  Wild colour overlay.
9.  +2 challenge flow if a deterministic scenario is available.
10. Pause/resume.
11. Background/resume.
12. Results/Play Again if a complete match can be reached.
13. Settings persistence.
14. App close and relaunch.

Record every test performed on the physical phone as passed, failed, blocked or not run. Do not use an emulator.

Do not claim a complete manual match was tested if only a short smoke
test was performed.

## 8.5 Device limitations

If the required physical Android phone is unavailable, disconnected or
cannot be authorized:

-   Do not install or use an emulator as a fallback.
-   Mark physical-device installation and verification as BLOCKED/PENDING.
-   Record the exact blocker and the checks attempted.
-   Provide concise instructions for the user to connect the phone and
    complete the pending verification.
-   Do not describe the release as fully device-verified.

------------------------------------------------------------------------

# 9. FINAL APPLICATION QUALITY CHECKS

Inspect the release build, not just debug mode.

Verify:

-   App opens in landscape.
-   Landscape-left and landscape-right work.
-   No debug banners.
-   No debug/test menus.
-   No development-only AI traces.
-   CPU difficulty is hidden during gameplay.
-   No test data is visible.
-   No debug-only network dependency.
-   No unnecessary permissions.
-   No crash on main navigation.
-   No obvious visual regressions.
-   Settings persist.
-   Offline gameplay works with internet disabled, where this can be
    tested.
-   No required functionality depends on a remote service.
-   Audio/haptics respect settings.
-   Reduced-motion setting works.
-   Back navigation behaves safely.
-   App can complete a game.

The game must retain the Stage 1--4 rules and UX.

------------------------------------------------------------------------

# 10. OFFLINE AND NETWORK-INDEPENDENCE VERIFICATION

UNO X is designed as a fully offline game.

Inspect:

-   Network permissions.
-   HTTP/network packages.
-   Remote fonts or image URLs.
-   Analytics packages.
-   Crash reporting services.
-   Remote configuration.
-   Update checks.
-   Any startup network requests.

Requirements:

-   Remove unnecessary network dependencies or calls.
-   Do not add internet permission unless a verified requirement exists.
-   Do not introduce external API calls.
-   Do not make app launch depend on network availability.
-   All card assets, fonts and essential resources must be locally
    bundled.
-   Settings must work offline.
-   CPU decisions must work offline.
-   Gameplay must work with airplane mode enabled.

If a third-party dependency internally uses network capabilities but the
app does not call them, document the dependency and assess whether it is
necessary. Do not make unsupported claims about package behaviour.

If possible, perform a release smoke test with network disabled and
record the result.

------------------------------------------------------------------------

# 11. APP ICON, LAUNCH EXPERIENCE AND ASSETS

Review the final app identity.

## 11.1 App icon

Verify:

-   Correct UNO X icon is configured.
-   Android adaptive icon assets are present where appropriate.
-   Foreground/background layers are valid.
-   No placeholder Flutter icon remains.
-   Icon is readable at launcher size.
-   Icon does not contain unintended clipping.
-   All required density/adaptive resources are included.

Do not invent a new brand direction at this stage. Use the approved
project assets. If assets are missing, report the gap and
request/prepare a clearly documented asset task rather than silently
substituting unrelated artwork.

## 11.2 Launch/splash screen

Verify:

-   Splash/launch screen uses UNO X identity.
-   No debug or template branding remains.
-   Launch transition is clean.
-   No stretched or clipped logo.
-   Splash does not hang while waiting for a network call.
-   App proceeds to the correct first screen.

## 11.3 Assets

-   Confirm all required card, font, audio and UI assets are bundled.
-   Remove only proven-unused assets.
-   Do not remove an asset referenced dynamically without verifying.
-   Avoid unexpectedly large asset bundles.
-   Check licenses/attribution for third-party assets where relevant.
-   Document any required attribution.

------------------------------------------------------------------------

# 12. RELEASE SIZE AND BUILD OPTIMIZATION

Inspect the release artifact size.

Potential optimizations:

-   Remove unused assets.
-   Avoid unnecessary packages.
-   Use appropriate image compression/resolution.
-   Use tree shaking provided by Flutter.
-   Consider ABI splits if appropriate.
-   Avoid large unused fonts.
-   Remove development-only assets from release if safely configured.

Do not:

-   Break functionality to reduce size.
-   Remove assets based only on filename guesses.
-   Strip required native libraries.
-   Use aggressive shrinking without testing.
-   Claim a size reduction without measuring before and after.

Record:

-   APK size.
-   AAB size if generated.
-   Relevant build options.
-   Any size optimizations performed.
-   Any trade-offs.

------------------------------------------------------------------------

# 13. FINAL SECURITY AND PRIVACY REVIEW

Before delivery:

-   Search for hard-coded secrets.
-   Check signing passwords are not committed.
-   Check keystore is not committed.
-   Check local signing properties are ignored.
-   Check debug logs do not expose private game information.
-   Check no hidden opponent cards are logged.
-   Check no analytics/tracking has been introduced.
-   Check permissions are minimal.
-   Check app does not request unnecessary contacts, location, storage,
    microphone or camera permissions.
-   Check no unexpected network behaviour.
-   Check release build is not debuggable unless a documented
    requirement exists.

Do not claim the app is fully secure or vulnerability-free. State
exactly what was reviewed and what tools/tests were used.

------------------------------------------------------------------------

# 14. RELEASE NOTES AND USER-FACING DELIVERY

Create:

``` text
release/
├── RELEASE_NOTES.md
├── SHA256SUMS.txt
└── ...
```

`RELEASE_NOTES.md` should include:

-   Product name.
-   Version.
-   Build number.
-   Release date.
-   Major features.
-   Custom game rules included.
-   CPU difficulty modes.
-   Offline status.
-   Minimum Android version.
-   Known limitations.
-   Installation instructions.
-   Update considerations if relevant.

Do not include internal debugging information or secrets.

## 14.1 User installation instructions

Provide concise instructions for installing the APK directly:

1.  Download the APK.
2.  Open it on the Android device.
3.  If Android requests permission, allow installation for the app/file
    manager being used.
4.  Confirm Install.
5.  Open UNO X.

Explain that the exact wording of Android's unknown-app installation
setting may differ by device.

Do not tell the user to disable Android security protections globally.

## 14.2 APK integrity

Provide the SHA-256 hash so the user can verify the downloaded artifact.

The hash must be calculated from the final delivered APK, not an earlier
intermediate file.

------------------------------------------------------------------------

# 15. FINAL BUILD COMMANDS AND REPRODUCIBILITY

Record the exact commands that successfully generated the final
artifacts.

Typical commands may include:

``` bash
flutter --version
dart --version
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

If AAB is required:

``` bash
flutter build appbundle --release
```

Use the actual project configuration and signing method. If flavours
exist, include the correct flavour and target arguments.

Also document:

-   Required Flutter version.
-   Required JDK.
-   Required Android SDK platform/build tools.
-   Required local signing configuration.
-   Required environment variables.
-   Exact output paths.
-   How to rebuild.
-   How to verify signature.
-   How to verify SHA-256.

Do not put secret values in documentation. Use placeholder variable
names such as:

``` text
ANDROID_KEYSTORE_PATH
ANDROID_KEYSTORE_PASSWORD
ANDROID_KEY_ALIAS
ANDROID_KEY_PASSWORD
```

The placeholders are names only. Do not populate them with real values
in tracked files.

------------------------------------------------------------------------

# 16. RELEASE ARTIFACT VALIDATION

Before final delivery, validate the exact artifact that will be linked
to the user.

For the APK:

-   [ ] File exists.
-   [ ] File is non-empty.
-   [ ] File name includes correct product/version.
-   [ ] APK package/application ID verified.
-   [ ] Version name verified.
-   [ ] Version code verified.
-   [ ] Release signature verified.
-   [ ] SHA-256 computed.
-   [ ] Installed successfully where a target is available.
-   [ ] Launch smoke test performed.
-   [ ] Correct file copied to final output location.
-   [ ] No post-signing modifications made.

For AAB, if generated:

-   [ ] File exists.
-   [ ] File is non-empty.
-   [ ] Bundle package ID verified.
-   [ ] Version verified.
-   [ ] Signing/build configuration verified.
-   [ ] SHA-256 computed.
-   [ ] Correctly labelled as a store upload artifact, not a directly
    installable APK.

Never provide a sandbox/download link to an artifact unless the exact
file exists and has been verified in the current environment.

------------------------------------------------------------------------

# 17. FINAL DOCUMENTATION

Update or create:

``` text
docs/
├── PROJECT_STATUS.md
├── RELEASE_GUIDE.md
├── RELEASE_CHECKLIST.md
├── QA_TEST_RESULTS.md
└── phase_reports/
    └── STAGE_05_REPORT.md
```

## 17.1 `RELEASE_GUIDE.md`

Include:

-   Project root.
-   Flutter/Dart version.
-   JDK and Android build tool versions.
-   Application ID.
-   Version name and code.
-   Minimum/target/compile SDK.
-   Signing setup without secrets.
-   Required environment variables.
-   APK build command.
-   AAB build command if relevant.
-   Signature verification command.
-   SHA-256 verification command.
-   Artifact output paths.
-   Installation procedure.
-   Safe signing-key backup guidance.
-   Future version update procedure.

## 17.2 `RELEASE_CHECKLIST.md`

Include:

-   Release gate.
-   Test status.
-   Signing status.
-   Artifact verification.
-   Installation status.
-   Offline verification.
-   Security/privacy review.
-   App icon/splash verification.
-   Release notes.
-   Known limitations.
-   Final approval state.

## 17.3 `STAGE_05_REPORT.md`

Include:

1.  Executive summary.
2.  Pre-release audit.
3.  Final source/test status.
4.  Toolchain versions.
5.  Application identity.
6.  Versioning.
7.  Signing approach.
8.  Build commands.
9.  APK artifact details.
10. AAB details if produced.
11. Signature verification evidence.
12. SHA-256 hashes.
13. Installation and device tests.
14. Offline verification.
15. Size and optimization.
16. Known issues and limitations.
17. Artifact paths.
18. Reproduction instructions.
19. Final delivery status.

Never include passwords, private key data, keystore contents or secrets.

------------------------------------------------------------------------

# 18. FINAL STAGE ACCEPTANCE CRITERIA

Stage 5 is complete only when the following are verified.

## Release readiness

-   [ ] Stage 4 QA status reviewed.
-   [ ] No unresolved critical release blocker.
-   [ ] High-severity defects resolved or explicitly block release.
-   [ ] Relevant regression tests pass.
-   [ ] Analyzer has no release-blocking errors.
-   [ ] Build toolchain documented.

## Identity and configuration

-   [ ] Application ID verified.
-   [ ] App display name is UNO X.
-   [ ] Version name verified.
-   [ ] Version code verified.
-   [ ] Minimum/target/compile SDK recorded.
-   [ ] Landscape configuration retained.
-   [ ] App icon verified.
-   [ ] Splash/launch screen verified.

## Signing and security

-   [ ] Release signing configured.
-   [ ] Debug signing not used as production release signing.
-   [ ] Secrets not hard-coded.
-   [ ] Keystore and signing properties excluded from version control.
-   [ ] Signing verification performed.
-   [ ] No private signing data exposed.

## Artifact

-   [ ] Release APK built.
-   [ ] APK exists and is non-empty.
-   [ ] APK package ID/version verified.
-   [ ] APK signature verified.
-   [ ] SHA-256 calculated.
-   [ ] Final APK copied to a clear delivery location.
-   [ ] Exact artifact installed and smoke-tested where possible.
-   [ ] AAB built only if useful/required and separately identified.
-   [ ] APK is provided even if an AAB is also generated.

## Product behaviour

-   [ ] Release app launches.
-   [ ] Landscape works.
-   [ ] Main gameplay works.
-   [ ] CPU turns work.
-   [ ] Special rules remain correct in tested scenarios.
-   [ ] Settings persist.
-   [ ] Offline behaviour verified where possible.
-   [ ] No debug UI/logging exposed.
-   [ ] No unnecessary permissions.

## Delivery and documentation

-   [ ] Release notes complete.
-   [ ] Release guide complete.
-   [ ] Release checklist complete.
-   [ ] Stage 5 report complete.
-   [ ] Project status updated.
-   [ ] Known limitations documented.
-   [ ] Rebuild instructions documented.
-   [ ] User receives the actual APK download link.
-   [ ] AAB link provided separately if generated.

If a criterion is blocked, clearly state that Stage 5 is incomplete and
explain the blocker. Do not manufacture an artifact or claim a release
succeeded.

------------------------------------------------------------------------

# 19. FINAL USER DELIVERY MESSAGE

At completion, give the user a clear and concise delivery summary
containing:

1.  **UNO X version and build number.**
2.  **APK download link** to the exact verified artifact.
3.  APK size.
4.  SHA-256 hash.
5.  Signature verification result.
6.  Installation test result and physical Android phone used (or blocked/pending status).
7.  AAB link only if generated.
8.  Any important limitations.
9.  Link to release notes or guide if available.

The APK download link is the most important deliverable. Do not bury it
under lengthy technical details.

If a signed APK cannot be generated because signing credentials are
unavailable, do not produce a debug-signed APK and call it final.
Complete the safe configuration, explain exactly what the user must do
locally, and mark the release as blocked pending signing.

------------------------------------------------------------------------

# 20. FINAL INSTRUCTIONS

-   Work inside the existing UNO X workspace.
-   Inspect all previous stages and Stage 4 QA evidence.
-   Preserve verified game rules and features.
-   Do not add new features.
-   Do not change application identity casually.
-   Never expose signing secrets.
-   Never commit keystores or passwords.
-   Do not use debug signing as a production release.
-   Build the actual release APK.
-   Verify the exact artifact's package ID, version and signature.
-   Install and smoke-test the exact APK where possible.
-   Calculate SHA-256 from the final artifact.
-   Keep the application offline.
-   Do not invent test results or measurements.
-   Do not claim Google Play publication unless it actually occurred.
-   Update all release documentation.
-   Deliver the actual APK link.

**The objective is to finish UNO X as a real, installable Android
game---not merely a successful Flutter build. The final APK must be
correctly signed, verified, reproducible, tested as far as the available
environment allows, and delivered with clear installation
instructions.**

# PROMPT END

------------------------------------------------------------------------

# Stage 5 user verification checklist

Before considering UNO X finished, verify:

-   [ ] The final signed APK has been generated.
-   [ ] The APK is the release build, not a debug build.
-   [ ] Package ID and version are correct.
-   [ ] Signature verification succeeded.
-   [ ] SHA-256 hash is recorded.
-   [ ] The exact delivered APK installs successfully where tested.
-   [ ] The app launches and opens in landscape.
-   [ ] A representative game flow works.
-   [ ] CPU turns and custom rules remain functional.
-   [ ] Settings persist.
-   [ ] Offline gameplay is verified where possible.
-   [ ] App icon and launch experience are correct.
-   [ ] No secrets are committed or exposed.
-   [ ] Release notes and guide are complete.
-   [ ] The APK download link is provided.

# Final project completion

When all five stages are complete, the workspace should contain:

-   Stage 1: Game engine and custom rules.
-   Stage 2: CPU intelligence and difficulty assignment.
-   Stage 3: Complete Flutter UI/UX and presentation integration.
-   Stage 4: Integration hardening and QA evidence.
-   Stage 5: Signed, verified Android release artifacts and delivery
    documentation.

The final product remains **UNO X**: a fully offline, landscape Android
card game with one human player and up to three CPU opponents, following
the custom rules documented in the project.
