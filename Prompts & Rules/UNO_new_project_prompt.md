# MASTER PROMPT — Recreate Original UNO Game in Native Flutter

## 1. Project Objective

Create a completely new Flutter Android application named **UNO** by faithfully recreating the original UNO game available in the extracted `uno_web` folder.

The primary objective is to reproduce the original game as closely as possible, including:

- Every screen and page.
- Original visual design and layout.
- Original card artwork and card backs.
- Original backgrounds and visual assets.
- Original sprites and animations.
- Original sound effects and background music.
- Original buttons, controls, popups and overlays.
- Original player positioning and turn indicators.
- Original game rules, interactions and scoring.
- Original CPU gameplay behaviour.
- Original game transitions and effects.

I do NOT want a generic UNO game or a redesigned interpretation.

I want the original game experience recreated in Flutter, using the original assets wherever legally permitted.

**The final application must be a genuine native Flutter/Dart application, not an HTML game running inside a WebView.**

---

# 2. Existing Workspace — Important

You are working inside the same existing workspace that contains:

- `uno_x/` — my previous Flutter UNO-X project.
- `uno_web/` — extracted original UNO game reference.
- `uno/` — this is the NEW Flutter project you must create.

The expected workspace structure is:

```text
WORKSPACE/
│
├── uno_x/
│   └── Existing UNO-X Flutter project
│
├── uno_web/
│   └── Extracted original UNO games
│       └── uno_vertical/
│           ├── index.html
│           ├── js/
│           ├── assets/
│           └── uno/
│
└── uno/
    └── NEW Flutter application
```

### Mandatory workspace rules

1. Create the new Flutter project inside the existing workspace at `uno/`.
2. Do not create it inside `uno_x/` or `uno_web/`.
3. Do not modify, rename, delete, move or overwrite the existing `uno_x/` project.
4. Treat `uno_x/` as a preserved, independent project.
5. Treat `uno_web/` as a read-only reference.
6. Keep the original extracted reference assets untouched.
7. Do not copy the entire extracted website into the Flutter application.
8. Only copy the specific original assets required by the Flutter implementation, subject to their reuse rights.
9. Do not introduce UNO-X custom rules or cards into this new project.

Before creating anything, verify the workspace paths and ensure `uno/` does not already contain another project. If it already exists, inspect it and ask before overwriting anything.

---

# 3. Reference Game Selection

There are two games inside the extracted reference directory.

## Primary reference

```text
uno_web/uno_vertical/index.html
```

This is the portrait/vertical version.

It is the authoritative reference for:

- Main interface.
- Portrait screen layout.
- Game screens.
- Card designs.
- Player positioning.
- Gameplay controls.
- Game rules.
- Scoring.
- Popups.
- Interaction flow.
- Audio event mapping.

Use this game as the primary reference for the new Flutter application.

## Secondary reference

```text
uno_web/uno_vertical/uno/index.html
```

This is the landscape version.

Inspect it as a supplementary reference for:

- Animations.
- Sprite effects.
- Card movement.
- Special action effects.
- Visual transitions.
- Additional presentation details.

Do not automatically mix its rules or UI with the primary reference.

## Critical rule

Before implementation, inspect the actual HTML, CSS, JavaScript and assets of both games.

Do not assume their implementations are identical merely because they provide a similar gameplay experience.

Document actual differences and use the primary reference as the final authority unless I explicitly approve an exception.

---

# 4. Original Asset Reuse — High Priority

I want to use the original game's actual assets inside the Flutter project wherever reuse is legally permitted.

This is an important requirement, not an optional enhancement.

Inspect the entire reference asset directory.

Identify:

- Card faces.
- Card backs.
- Background images.
- UI buttons.
- Icons.
- Player avatars.
- Sprite sheets.
- Animation frames.
- Special action graphics.
- Particle/effect assets.
- Fonts.
- Sound effects.
- Background music.
- Other visual assets.

Create:

`uno/docs/REFERENCE_ASSET_INVENTORY.md`

The document must contain:

| Asset | Original path | Type | Usage in original game | Flutter destination | Reuse status |
|---|---|---|---|---|---|

### Asset rules

1. Prefer the actual original asset over recreating it.
2. Preserve image quality and transparency.
3. Preserve original aspect ratios.
4. Do not unnecessarily resize or compress assets.
5. Do not replace an original image with an AI-generated approximation.
6. Do not redraw an original sprite if the actual reusable sprite is available and permitted.
7. Reuse original audio files where licensing permits.
8. If rights are unclear, flag the asset and use an appropriately licensed alternative until permission is established.
9. Do not remove attribution or licensing notices.
10. Keep an asset mapping document so every original asset can be traced to its Flutter usage.

Do not assume that possession of extracted files automatically grants redistribution rights.

---

# 5. Reverse Engineering Before Implementation

Do not begin by immediately building screens.

First understand how the original game actually works.

Inspect:

- `index.html`
- All relevant CSS files.
- All JavaScript source files.
- Canvas rendering logic.
- Game-state management.
- Player and CPU logic.
- Card deck construction.
- Turn management.
- Scoring.
- Input handling.
- Popup creation.
- Animation functions.
- Sound triggers.
- Orientation and responsive layout.
- Asset loading.

Trace how the original game transitions between states.

For every important action, identify:

1. Initial game state.
2. User input.
3. JavaScript function handling the input.
4. Game-state changes.
5. Visual feedback.
6. Animation sequence.
7. Audio event.
8. Resulting game state.
9. Next active player.

Do not infer behaviour from generic UNO rules when the source code provides the actual implementation.

Create the following documents:

```text
uno/docs/
├── REFERENCE_VISUAL_ANALYSIS.md
├── REFERENCE_CONTROL_SPECIFICATION.md
├── CLASSIC_GAME_RULES.md
├── REFERENCE_ANIMATION_SPECIFICATION.md
├── REFERENCE_AUDIO_SPECIFICATION.md
├── REFERENCE_ASSET_INVENTORY.md
├── GAME_STATE_FLOW.md
├── FLUTTER_ARCHITECTURE.md
├── IMPLEMENTATION_PLAN.md
├── QA_TEST_PLAN.md
└── PROJECT_STATUS.md
```

These documents must describe the actual reference game, not an imagined implementation.

---

# 6. Native Flutter Architecture

Use Flutter and Dart for the complete application.

Recommended architecture:

```text
uno/
│
├── android/
├── assets/
│   ├── images/
│   ├── cards/
│   ├── sprites/
│   ├── audio/
│   ├── fonts/
│   └── effects/
│
├── lib/
│   ├── main.dart
│   │
│   ├── core/
│   │   ├── constants/
│   │   ├── theme/
│   │   ├── utilities/
│   │   └── configuration/
│   │
│   ├── engine/
│   │   ├── models/
│   │   ├── deck/
│   │   ├── rules/
│   │   ├── turns/
│   │   ├── scoring/
│   │   ├── actions/
│   │   └── events/
│   │
│   ├── cpu/
│   │
│   ├── presentation/
│   │   ├── screens/
│   │   ├── widgets/
│   │   ├── cards/
│   │   ├── overlays/
│   │   ├── animations/
│   │   └── effects/
│   │
│   ├── audio/
│   ├── services/
│   └── settings/
│
├── test/
│
├── docs/
│
└── pubspec.yaml
```

This is a suggested structure. Adjust it when the actual reference analysis identifies a better design.

### Important architecture requirements

- Keep game logic independent from Flutter widgets.
- Use explicit game states and events.
- Keep rendering separate from game rules.
- Use reusable card and player widgets.
- Make animations event-driven.
- Avoid giant monolithic widgets.
- Avoid unnecessary dependencies.
- Keep the application fully offline.

Choose a suitable state-management approach based on project complexity. Do not add a large architecture framework without a clear reason.

---

# 7. Faithful Visual Recreation

The visual target is the original portrait game.

Do not redesign the interface.

Inspect and reproduce:

- Exact screen composition.
- Background artwork.
- Table appearance.
- Card dimensions and proportions.
- Card overlap and hand arrangement.
- Player seats.
- Player avatars.
- Active-player indicators.
- Turn-direction arrows.
- Draw and discard piles.
- Action buttons.
- Dialogs.
- Notifications.
- Hints.
- Score panels.
- Menu screens.
- Settings.
- Results screens.

Use original image assets wherever permitted.

Use Flutter widgets, image rendering, CustomPainter, clipping and transformations to reproduce the original composition.

If the original uses Canvas or CreateJS, translate its visual behaviour into Flutter rendering rather than embedding the original web runtime.

### Screen comparison

For every major screen:

1. Capture a screenshot from the original game.
2. Implement the corresponding Flutter screen.
3. Capture a screenshot from Flutter on the physical phone.
4. Compare proportions, positioning, colours, images and typography.
5. Correct visible differences.

Do not consider a screen complete merely because it looks generally similar.

---

# 8. Faithful Gameplay and Interaction

This is one of the most important requirements.

Reproduce the original game's actual interaction flow.

Inspect the original JavaScript to determine:

- How cards are selected.
- How cards are played.
- How the draw pile works.
- When drawing is allowed.
- What happens when a drawn card is playable.
- How Wild colour selection works.
- When the UNO button appears.
- How UNO declaration timing works.
- How missed UNO penalties work.
- How CPU actions are displayed.
- How turn transitions work.
- How Skip and Reverse work.
- How penalties are applied.
- How the round ends.
- How scoring and match progression work.

### Do not independently invent controls.

For example:

If the original uses a single tap to play a card, reproduce that.

If the original shows a separate popup for a decision, reproduce that.

If the original uses a direction arrow to indicate turn order, reproduce that.

If the original temporarily disables certain controls, reproduce the same behaviour.

The goal is to reproduce the actual game, not simply to implement equivalent functionality.

### Gameplay state machine

Document and implement the complete state flow.

Examples of states to investigate include:

- Game initialization.
- Dealing.
- Player turn.
- Card selection.
- Card animation.
- Wild colour selection.
- Drawing.
- Drawn-card decision.
- CPU turn.
- UNO declaration.
- Penalty resolution.
- Round completion.
- Score summary.
- Match completion.

These are examples, not assumptions about the exact reference implementation.

---

# 9. Original Animations and Effects

The original game uses animation and visual-effect systems.

Inspect the actual implementation, including CreateJS, TweenMax, Canvas and sprite-related code.

Recreate the same visual behaviour using native Flutter animation facilities.

Use:

- AnimationController.
- Tween.
- CurvedAnimation.
- AnimatedBuilder.
- Transform.
- CustomPainter.
- Image sprites and frame rendering where appropriate.
- Appropriate Flutter rendering and animation packages when justified.

Reproduce:

- Card dealing.
- Card movement.
- Card flipping.
- Card selection.
- Card play.
- Card discard.
- Draw-pile animation.
- Player turn transitions.
- Skip effects.
- Reverse effects.
- Wild colour effects.
- Draw penalties.
- UNO effects.
- Special action overlays.
- Menu transitions.
- Round-end effects.
- Other animations present in the original.

### Important

Do not replace the original animation behaviour with generic fade and scale animations.

Study the original animation timing, direction, easing, duration and sequencing.

Use original sprite assets where permitted.

The final Flutter experience should feel as close to the original game as technically possible.

---

# 10. Audio Recreation

Inspect the original JavaScript sound implementation.

Determine:

- Which sound plays for each event.
- When playback starts.
- Whether sounds overlap.
- Whether sounds are interrupted.
- Background music behaviour.
- Volume management.
- Mute controls.
- Game lifecycle handling.

Reuse original audio files when reuse rights are established.

If an asset cannot legally be redistributed, use an appropriately licensed equivalent.

Implement offline audio playback using a compatible Flutter package.

Provide:

- Music volume.
- SFX volume.
- Music toggle.
- SFX toggle.
- Persisted settings.
- Proper lifecycle handling.
- No internet requirement.

Do not generate replacement sounds for assets that are legally available for reuse without a technical reason.

---

# 11. CPU Behaviour

Inspect the original CPU implementation.

Reproduce its actual:

- Turn decisions.
- Card selection.
- Colour selection.
- Draw behaviour.
- UNO declaration.
- Special-card behaviour.
- Thinking delay.
- Player count support.

Do not replace the original CPU with an unrelated generic strategy without documenting the difference.

The CPU should play correctly according to the same rules as the human player.

---

# 12. Responsive Layout and Orientation

The primary reference is portrait-oriented.

Prioritize portrait orientation on Android phones.

Inspect the reference dimensions and relative layout proportions.

The Flutter UI must adapt to different Android phone screen sizes and aspect ratios.

Avoid:

- Overflow.
- Cropped cards.
- Unreadable text.
- Buttons outside the visible area.
- Incorrect card scaling.
- Unusable touch targets.
- Layout shifts during animation.

If the original supports landscape, inspect that behaviour and implement it where practical.

Do not sacrifice the portrait experience to support landscape.

---

# 13. Physical Android Phone Testing — Mandatory

I test applications on my actual Android phone connected to my Windows laptop using USB and ADB.

I do not want an Android emulator.

### Device detection

Check:

```powershell
adb devices
flutter devices
```

Use the actual detected Android device ID for Flutter commands.

### Iterative testing

Do not postpone all physical-device testing until the end.

Test meaningful milestones as they are completed:

- Initial app launch.
- Main menu.
- Setup.
- Game screen.
- Card rendering.
- Gameplay controls.
- Popups.
- Animations.
- Audio.
- Full matches.
- Settings persistence.

For each milestone:

1. Build the Flutter application.
2. Install it on the physical phone.
3. Launch it.
4. Observe actual behaviour.
5. Capture screenshots or screen recordings.
6. Compare with the original.
7. Fix issues.
8. Repeat verification.

### Device unavailable

If the phone is disconnected or unauthorized:

- Continue work that does not require the phone.
- Pause only device-dependent testing.
- Ask me to reconnect or authorize USB debugging.
- Recheck the device after I confirm.
- Do not continuously poll.
- Never switch to an emulator.

---

# 14. Automated Testing and Quality

Build a comprehensive test suite.

Test:

- Deck construction.
- Card distribution.
- Legal card matching.
- Turn progression.
- Reverse.
- Skip.
- Draw Two.
- Wild.
- Wild Draw Four.
- UNO declaration.
- Missed UNO penalty.
- CPU decisions.
- Scoring.
- Round completion.
- Match completion.
- Input locking.
- Animation event sequencing.
- Audio event triggering.
- Settings persistence.

Also test unusual game situations.

Use actual reference behaviour to establish expected results.

Run:

```powershell
flutter analyze
flutter test
```

Resolve all newly introduced errors and test failures.

Do not claim perfect compatibility based only on passing automated tests.

---

# 15. Development Phases

Work in the following order.

## Phase A — Workspace and Reference Audit

- Verify workspace.
- Confirm `uno/` creation location.
- Inspect both reference games.
- Inspect all assets.
- Inspect all source files.
- Document actual rules.
- Document visual design.
- Document controls.
- Document animations.
- Document audio.
- Produce implementation plan.

Do not modify `uno_x`.

## Phase B — New Flutter Foundation

- Create the `uno/` Flutter project.
- Configure Android.
- Set application display name to UNO.
- Establish project structure.
- Configure asset directories.
- Set up tests.
- Verify initial installation on the physical phone.

## Phase C — Core Game Engine

- Implement actual reference rules.
- Implement deck.
- Implement players.
- Implement turns.
- Implement CPU.
- Implement scoring.
- Add comprehensive unit tests.

## Phase D — Original Visual Interface

- Reproduce all major screens.
- Integrate original assets where permitted.
- Implement cards and player areas.
- Implement menus and overlays.
- Compare with original screenshots.

## Phase E — Gameplay Controls and Interactions

- Implement all original controls.
- Implement popup flows.
- Implement input locking.
- Implement turn indicators.
- Verify complete gameplay sequences.

## Phase F — Animations and Effects

- Recreate original animation behaviour.
- Integrate original sprite assets where permitted.
- Implement all major visual effects.
- Compare timing and presentation with original.

## Phase G — Audio

- Implement original or appropriately licensed audio assets.
- Implement event mapping.
- Implement music and SFX controls.
- Verify offline playback.

## Phase H — Full QA

- Run all automated tests.
- Test full matches.
- Test unusual situations.
- Compare screens and gameplay.
- Test on physical Android phone.
- Fix issues and repeat.

## Phase I — Final Documentation

Create:

- `PROJECT_STATUS.md`
- `KNOWN_ISSUES.md`
- `REFERENCE_PARITY_REPORT.md`
- `QA_TEST_RESULTS.md`
- `FINAL_IMPLEMENTATION_REPORT.md`

Report what has actually been implemented and verified.

---

# 16. Resource and Performance Constraints

My development laptop has limited resources.

Use a resource-conscious development approach.

- Avoid unnecessary dependencies.
- Avoid unnecessarily large asset copies.
- Avoid expensive continuous repainting.
- Dispose animation controllers correctly.
- Dispose audio players correctly.
- Avoid memory leaks.
- Optimize large sprite sheets.
- Avoid decoding unnecessary high-resolution images.
- Keep gameplay smooth on ordinary Android phones.

Do not sacrifice visual fidelity without first evaluating reasonable optimization options.

---

# 17. Strict Restrictions

These requirements are mandatory:

1. Do not modify `uno_x`.
2. Do not modify `uno_web`.
3. Do not use WebView.
4. Do not port the HTML/CSS/JavaScript game as a web application.
5. Do not build a generic UNO interface.
6. Do not invent different rules.
7. Do not invent different controls.
8. Do not replace original assets with generated assets when permitted original assets are available.
9. Do not introduce UNO-X custom cards or rules.
10. Do not use an Android emulator.
11. Do not claim that something has been tested on a phone unless it actually has.
12. Do not claim exact parity without comparison.
13. Do not silently skip screens, animations, sounds or gameplay features.
14. Do not overwrite existing workspace content.

If an original feature cannot be reproduced exactly in Flutter, document the technical limitation and implement the closest faithful alternative.

---

# 18. Definition of Success

The project is successful when:

- A new Flutter application exists at `uno/`.
- The application runs offline on a physical Android phone.
- All major original screens are reproduced.
- Original assets are reused wherever permitted.
- Card artwork and layout match the original.
- Gameplay controls match the original.
- Rules and scoring match the original.
- CPU behaviour matches the original.
- Animations and effects closely reproduce the original.
- Audio events match the original.
- Complete matches can be played.
- No critical interaction bugs remain.
- Automated tests pass.
- Physical-device verification is documented.
- Existing `uno_x/` and `uno_web/` remain untouched.

**Final objective: Recreate the original UNO game as faithfully as possible in native Flutter, preserving its original visual assets and gameplay experience wherever permitted.**

---

# 19. First Action

Start with Phase A.

First inspect the existing workspace and identify:

- The exact workspace root.
- The existing `uno_x/` project.
- The `uno_web/` reference directory.
- Both candidate game implementations.
- The original assets and their usage.
- Whether `uno/` already exists.

Then provide me with a concise audit summary and the Phase A documentation plan.

Do not start modifying the existing projects.

Do not rush into coding before understanding the original game.

The priority is fidelity, correctness and a reliable foundation.