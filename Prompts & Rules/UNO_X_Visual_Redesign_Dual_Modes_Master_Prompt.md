# UNO X — Visual Redesign, Audio/Animation and Dual Game Modes
## Master Implementation Prompt for Google Antigravity

You are enhancing an existing, completed and playable Flutter/Dart Android game named **UNO X**. This is NOT a new project and NOT a rewrite from scratch.

The five previous implementation stages have been completed. The current UNO-X game runs on the developer's real Android phone and its custom rules work correctly. However, the developer is unhappy with the current interface and game feel: it lacks the visual polish, sound, animations, effects and satisfying gameplay presentation of a polished card game.

The developer has extracted/decompiled an existing offline UNO web game containing HTML, CSS, JavaScript and image/sprite/audio assets. That extracted game is a **reference only**. Study its interface, visual hierarchy, controls, gameplay presentation, timing, sound-event mapping and Classic rules. Recreate the desired experience natively in Flutter/Dart.

A new mode selection is required:
- **CLASSIC:** follow the Classic rules actually implemented by the supplied reference web game, after inspecting its source.
- **UNO-X:** retain the custom rules already implemented in the existing Flutter project and documented in its project files.

The final app must be a Flutter-native game, not a web wrapper and not a sprite-sheet-based clone.

---

# 1. Non-negotiable constraints

1. Continue in the existing UNO X Flutter workspace. Preserve the working project, application ID, package structure and existing functionality unless a change is necessary.
2. Use Flutter/Dart for UI, rendering, controls, animations and audio integration.
3. Do NOT embed the HTML/CSS/JavaScript game in a WebView.
4. Do NOT port the web game as HTML, CSS or JavaScript.
5. Do NOT use sprite sheets or copied raster images for card faces, card backs, buttons, menus, table, effects or general UI.
6. Do NOT copy the reference game's images, sprites, backgrounds, icons, logos, illustrations or other raster artwork into the final app. The developer explicitly does not want those images reused.
7. Study reference images and recreate their visual language using Flutter widgets, CustomPainter, Canvas, vector shapes, gradients, shadows, typography and original assets. Card faces must be rendered dynamically from card data.
8. Do not package extracted sound files unless the developer confirms the necessary reuse rights/licence. Inspect them to understand sound character and timing, then create or source original/licensed equivalents.
9. Preserve the existing UNO-X rules exactly. Do not simplify, replace or reinterpret them during redesign.
10. Do not invent Classic rules. Derive them from the actual reference implementation and document uncertainties.
11. Both modes must work fully offline. No backend, accounts, internet dependency or online multiplayer.
12. Do not install or use an Android emulator. The only Android test target is the developer's real phone connected by USB/ADB.
13. Maintain and update project documentation. Never claim implementation or testing that has not actually happened.

# 2. Begin with a workspace and source audit

Do not start changing code immediately.

## 2.1 Inspect the existing UNO X project

Read the actual source code and current project documentation, especially:

- `docs/UNO_X_MASTER_SPECIFICATION.md`
- `docs/GAME_RULES.md`
- `docs/UI_UX_SPECIFICATION.md`
- `docs/TECHNICAL_ARCHITECTURE.md`
- `docs/DEVELOPMENT_ROADMAP.md`
- `docs/PROJECT_STATUS.md`
- `docs/CPU_AI_SPECIFICATION.md`
- `docs/QA_TEST_PLAN.md`
- `docs/QA_TEST_RESULTS.md`
- `docs/KNOWN_ISSUES.md`
- previous reports under `docs/phase_reports/`

Discover actual filenames if they differ. Do not assume missing documents are empty or recreate them without checking.

Inspect:
- Flutter/Dart versions and dependencies.
- App architecture, navigation and state management.
- Existing screens and reusable widgets.
- Game engine, deck, card models and rule implementation.
- CPU AI and difficulty handling.
- Event flow and asynchronous behaviour.
- Settings persistence.
- Existing assets, audio and animation systems.
- Existing tests and known issues.
- Android package/application ID, version and orientation settings.

The existing UNO-X game is already playable. Treat its working engine and tests as valuable. Do not replace it merely to make the redesign easier.

## 2.2 Locate the extracted UNO web reference

Search the workspace for the extracted reference folder. It may contain:
- HTML such as `index.html`.
- CSS stylesheets.
- JavaScript source or bundles.
- Image and sprite directories.
- Audio directories.
- JSON/configuration files.
- Fonts and other resources.

Search intelligently; do not assume a folder name. Treat reference files as read-only. Never delete, rename, overwrite or modify them.

If multiple candidate reference folders exist, identify the likely one from its contents. If the correct folder cannot be identified confidently, ask the developer to identify it before making reference-dependent assumptions.

## 2.3 Analyse the reference before implementation

Create a reference analysis covering the following.

### Visual design
Inspect:
- Screen composition and proportions.
- Welcome/menu/setup/game screens.
- Table/background.
- Player and CPU positions.
- Card size, shape, border, typography and visual hierarchy.
- Card backs.
- Player hand layout, overlap and spacing.
- Draw and discard piles.
- Player identity/status areas.
- Turn, direction and active-colour indicators.
- UNO call presentation.
- Buttons, toggles, dialogs and overlays.
- Results screen.
- Palette, gradients, lighting, shadows and texture.
- Landscape responsiveness.

### Controls and gameplay interaction
Inspect the actual source and determine:
- How a card is selected.
- How selection is indicated.
- How a card is played.
- How cards are drawn.
- Whether a drawn playable card can be played immediately.
- Whether voluntary drawing is possible when a playable card is held.
- How turn completion works.
- Wild colour selection.
- Penalty choices and confirmation overlays.
- Skip/Reverse feedback.
- UNO declaration.
- CPU turn presentation.
- Pause, restart and exit.
- Player finishing and result flow.
- Invalid action feedback.

Document observed behaviour. Do not infer a control solely from appearance.

### Sound and timing
Inspect audio files and the JavaScript that triggers them. Map:
- Menu/button interaction.
- Card selection.
- Card play and placement.
- Card dealing.
- Card draw.
- Shuffle.
- Wild colour choice.
- Penalty action.
- Skip/Reverse.
- UNO call.
- CPU turn.
- Player finishing.
- Victory/defeat/results.
- Background music and music transitions.

For each, record trigger, approximate duration, character and purpose. Do not reuse extracted proprietary audio without permission/licence. Use the analysis to create original/licensed equivalents.

### Classic rules
Inspect the reference JavaScript and configuration to establish its exact Classic rules. Do not rely only on generic UNO knowledge or assumptions.

Document:
- Deck composition and counts.
- Starting hand size.
- Opening-card handling.
- Matching rules.
- Normal draw behaviour.
- Whether a drawn card may be played immediately.
- Whether voluntary drawing is allowed with a playable card.
- Wild and Wild Draw Four rules.
- +2/+4 stacking behaviour.
- Challenge rules, if any.
- Skip and Reverse behaviour, including two-player games.
- Special cards and house rules.
- UNO declaration and missed-call penalty.
- Finishing and round-ending behaviour.
- Draw-pile recycling.
- Scoring/ranking.
- Relevant CPU behaviour.

Create `docs/CLASSIC_MODE_RULES.md`. For every rule include:
1. Observed rule.
2. Evidence location (source filename and function/config name where possible).
3. Ambiguities.
4. Exact intended implementation.
5. Questions requiring developer clarification.

If the reference supports configurable house rules, document the default and alternatives. Do not silently choose an alternative. If a rule cannot be verified, mark it unresolved and ask the developer rather than inventing it.

Also create:
- `docs/REFERENCE_VISUAL_ANALYSIS.md`
- `docs/REFERENCE_CONTROL_SPECIFICATION.md`

---

# 3. Add the two-mode experience

The app must offer two independent game modes:

- **CLASSIC** — based on verified rules from the supplied reference game.
- **UNO-X** — the existing custom game and rules from the current Flutter project.

## 3.1 Mode selection UI

Add a polished mode-selection step to the existing setup flow. Provide two clear selectable panels/cards.

### CLASSIC
- Title: `CLASSIC`
- Short description such as “The familiar classic card game”.
- Brief description based only on verified reference rules.
- Original Flutter-rendered card preview.

### UNO-X
- Title: `UNO-X`
- Short description such as “Expanded rules and special UNO X cards”.
- Explain that it uses the custom UNO-X rules.
- Original Flutter-rendered card preview.

Requirements:
- Exactly one mode must be selected before starting a game.
- Make selected/unselected states obvious.
- Neither mode should look disabled.
- Preserve existing CPU count and difficulty setup where applicable.
- Store the selected mode in the game configuration and pass it into the session.
- Starting a new game creates a clean session with only the selected mode's rules.
- Play Again returns to setup with the previous mode and compatible settings preselected, but creates a fresh game.
- Changing the selected mode must never mutate an active session.
- No online or network mode.

## 3.2 Mode-aware rules information

Show a short verified rules summary during setup. Provide a mode-aware How to Play/rules screen:
- Classic shows only rules documented in `CLASSIC_MODE_RULES.md`.
- UNO-X shows the existing custom rules from its current project documentation.
- Do not show UNO-X-only special cards or actions in Classic unless the reference truly contains them.
- Do not show Classic-only rules as applying to UNO-X.
- Keep setup concise; the full rules belong in the detailed help view.

---

# 4. Architecture: separate rule engines, shared presentation

Do not build two separate applications. Share reusable presentation and infrastructure, but isolate rules.

Suggested conceptual structure:

```text
Flutter Presentation
  ├── Welcome / Menu / Setup
  ├── Mode Selection
  ├── Shared Game Table
  ├── Shared Dynamic Card Renderer
  ├── Shared Animation System
  ├── Shared Audio System
  ├── Pause / Results / Settings
  └── Mode-aware Rules Help

Game Session
  ├── Selected GameMode
  ├── Mode-specific configuration
  ├── Mode-specific deck factory
  ├── Mode-specific rules engine
  ├── Mode-specific legal-action resolver
  ├── Mode-specific turn/effect resolver
  └── Shared CPU orchestration where compatible

  ClassicRuleEngine
  UnoXRuleEngine
```

Adapt these concepts to the actual existing architecture. Do not create duplicate abstractions unnecessarily.

Possible typed concepts:
- `GameMode` enum: `classic`, `unoX`.
- `GameModeConfig`.
- Rules-engine interface or equivalent.
- `DeckFactory`.
- `LegalActionResolver`.
- `GameSession`.
- Mode-aware game state and semantic events.

Rules:
- The selected mode is explicit in each game session.
- UI never implements rules; it asks the active engine for valid actions/state.
- CPU decisions must use the active mode's rules.
- Shared animation/audio respond to semantic game events.
- A Classic event must not trigger a UNO-X-only effect, and vice versa.
- Avoid scattered mode conditionals throughout widgets; centralize mode-specific behaviour.
- Keep the existing UNO-X engine and tests. Refactor only as required for safe integration.

## 4.1 Mode isolation

Test and enforce:
- Classic uses only Classic deck/rules.
- UNO-X uses only UNO-X deck/rules.
- No mode-specific cards leak into the other mode.
- Switching mode before a game creates the correct new session.
- Changing setup mode cannot mutate a running game.
- Restart preserves selected mode but resets state.
- Play Again preselects previous mode and creates a fresh session.
- No pending effects, direction, active colour, hand or finishing state leaks between sessions.
- Mode-specific settings are not incorrectly reused.

---

# 5. Visual redesign — Flutter-native, not sprite-based

The goal is a polished mobile card game with a visual feel comparable to the reference. Recreate its layout language and visual hierarchy, not its bitmap artwork.

## 5.1 Visual inventory

Create `docs/VISUAL_REDESIGN_SPECIFICATION.md` containing:
- Reference screen inventory.
- Screenshot/source evidence where available.
- Layout and proportions.
- Main colours and typography characteristics.
- Card layout and dimensions.
- Interaction details.
- Animation observations.
- Sound-event map.
- Flutter-native recreation plan.
- Original assets to create.
- Extracted assets deliberately not reused.

If Antigravity can open/render the reference HTML locally in a browser, it may do so for inspection only. Do not embed it in the final app.

## 5.2 Native rendering requirements

Use:
- Flutter widgets for layout and controls.
- `CustomPainter`/Canvas for cards, backs, decorative details and effects where appropriate.
- Dynamic drawing from card model data.
- Gradients, clipping, strokes, shadows and vector geometry.
- Original or properly licensed vector assets and fonts.
- Shared design tokens for colour, spacing, radius, elevation and typography.

Do not convert each card into a static image. Card rendering must be data-driven.

Support:
- Four card colours.
- Number cards.
- Coloured action cards.
- Wild cards.
- UNO-X-only special cards.
- Card backs.
- Selected/disabled states.
- Small CPU hand cards.
- Draw/discard pile cards.
- Responsive scaling.

Classic and UNO-X may share a visual language, but cards exclusive to one mode must not appear in the other mode.

## 5.3 Card design quality

Cards are central to the game. Ensure:
- Clear colour identity.
- Readable central number/symbol.
- Balanced corner symbols.
- Consistent typography and border proportions.
- Good contrast.
- Distinct Wild/special-card treatment.
- Consistent small-size rendering.
- Clear card-back design.

## 5.4 Table and other screens

Recreate the reference table composition with Flutter:
- Central play area.
- Draw/discard piles.
- Human hand.
- CPU hands and player status.
- Turn and direction indicators.
- Active colour.
- UNO status.
- Mode indicator.
- Contextual prompts and overlays.

Support landscape-left and landscape-right, safe areas and the real device's aspect ratio. Do not assume one fixed screen size.

Redesign welcome, menu, mode selection, setup, CPU setup, How to Play, pause, settings and results consistently. Preserve useful UNO X features unless they are redundant or conflict with the redesigned flow.

---

# 6. Match the reference gameplay controls

The developer wants the reference game's gameplay control method. Inspect the actual source and document it before implementation.

In `docs/REFERENCE_CONTROL_SPECIFICATION.md`, document:
- Touch/pointer gesture.
- Gesture start/end conditions.
- Selection state.
- Play action.
- Draw action.
- Confirmation overlays.
- Invalid-action feedback.
- Gesture conflicts.
- Behaviour during animations.
- Accessible alternatives.

Implement the observed interaction pattern natively in Flutter:
1. Use Flutter touch/pointer APIs, not WebView.
2. Use appropriate touch target sizes.
3. Give clear feedback on press, selection, drag and release.
4. Prevent accidental card plays.
5. Prevent duplicate actions from rapid taps/gestures.
6. Disable or safely queue conflicting input during critical animations.
7. Keep all legality checks in the active rules engine.
8. Never assume a card is legal in the widget.
9. Support human and CPU turns.
10. Provide accessible alternatives where practical.

If the reference uses a different selection/play gesture from the current UNO X implementation, follow the observed reference behaviour while preserving engine validation. Do not retain the old gesture merely because it already exists if it conflicts with the explicitly requested reference control method. Do not invent gestures not found in the reference.

---

# 7. Animation and game feel

The current app feels static. Implement a coherent animation system where motion communicates meaningful game events. Do not add random movement everywhere.

## 7.1 Required animations

### Deal
- Animate cards from the deck/deal origin to each hand.
- Use controlled staggering.
- Avoid reanimating the entire hand unnecessarily.

### Draw
- Animate the new card from draw pile to the correct hand.
- Add a convincing flip if the reference uses one.
- Existing hand cards must not jump or replay entrance animations.
- Support human and CPU draws.

### Selection
- Subtle lift/highlight with quick smooth transition.
- Avoid excessive scaling that disrupts layout.

### Play
- Animate card from hand to discard pile.
- Track the card during transition.
- Update discard state at the correct point.
- Prevent flicker or duplicate card rendering.

### Piles
- Give the top discard a satisfying landing response.
- Show previous discard partly underneath if consistent with reference.
- Do not show an unlimited history stack.

### Special actions
- Wild colour choice.
- +2/+4 penalties only where supported by the active mode.
- Skip, Reverse and direction changes.
- UNO call.
- UNO-X-only special cards.
- Player finishing and results.

### UI
- Screen transitions.
- Modal/overlay entrance and exit.
- Button feedback.
- Menu transitions.
- Results reveal.
- CPU turn indication.

## 7.2 Animation quality

- Use consistent durations and easing.
- Prefer smooth, purposeful motion.
- Avoid excessive bounce, flash, shake or screen movement.
- Keep animations lightweight.
- Respect reduced-motion/animation-off settings.
- State changes must remain clear when animations are disabled.
- Animation timing must never determine game rules.
- Do not block the engine while animation plays.
- Cancel or safely finish animations on restart, exit or app background.
- Prevent stale animations and unbounded queues/controllers.
- Test rapid card plays and repeated turns.

Create a reusable event-driven presentation/animation layer instead of scattering unrelated controllers across widgets.

## 7.3 Visual effects

Use restrained, original Flutter-rendered effects:
- Card landing glow/impact.
- Active-player highlight.
- Direction-change feedback.
- UNO emphasis.
- Finishing/result emphasis.
- Small confetti/particles only where useful.

Never obscure card values or controls. Avoid expensive full-screen blur or effects that hurt performance on ordinary Android devices.

---

# 8. Audio system

The game currently lacks sound. Add a complete configurable audio experience.

## 8.1 Reference audio analysis

Inspect extracted audio and the JavaScript that triggers it. Create `docs/AUDIO_DESIGN_SPECIFICATION.md` with:
- Event name.
- Trigger point.
- Approximate duration.
- Sound character.
- UI/gameplay/music category.
- Proposed original/licensed replacement.

Do not copy/package extracted copyrighted sounds unless the developer confirms reuse rights/licence. If rights are not established, create or source original/licensed equivalents.

## 8.2 Required sound events

At minimum:
- Menu/button press.
- Mode selection.
- Card selection.
- Card draw.
- Card deal.
- Card play/placement.
- Shuffle.
- Wild colour choice.
- Penalty action.
- Skip/Reverse or equivalent special action.
- UNO call.
- CPU turn.
- Player finishing.
- CPU finishing.
- Game result/victory.
- Invalid-action warning if appropriate.

Only play sounds for meaningful user-facing events. Avoid noisy playback on every state update.

## 8.3 Music

If the reference includes music:
- Study its purpose and transitions.
- Use original or properly licensed music, not an unlicensed copy.
- Support menu/game music transitions if appropriate.
- Loop cleanly.
- Avoid abrupt restarts when overlays open.
- Keep music volume separate from SFX.

If suitable licensed music is unavailable, keep music optional and off/quiet by default. Do not use unlicensed audio.

## 8.4 Audio implementation

Choose a maintained Flutter-compatible audio package after checking compatibility with the current Flutter/Dart versions.

Implement a central audio service (adapt names to existing architecture) supporting:
- UI/game sound playback.
- Music playback/stop.
- Independent music and SFX volume.
- Mute.
- Lifecycle handling.
- Correct disposal and error handling.

Requirements:
- Preload frequently used short effects where appropriate.
- Avoid noticeable playback latency.
- Prevent repeated overlapping sounds from becoming noisy.
- Persist settings locally.
- Honour mute and app lifecycle.
- Missing/failed audio must not crash the app.
- The game remains fully usable with audio disabled.
- No internet dependency.

## 8.5 Settings

Provide:
- Music on/off and volume.
- SFX on/off and volume.
- Vibration/haptics on/off.

Persist settings across app restarts and style them consistently with the redesign.

---

# 9. Haptics

Where supported, add subtle optional feedback for:
- Card selection.
- Successful card play.
- Draw.
- Important special action.
- UNO call.
- Invalid action.
- Game completion.

Haptics must be configurable, restrained and safe on devices that do not support a particular operation.

---

# 10. CPU integration

Preserve existing Easy/Medium/Hard difficulty, manual per-CPU selection, balanced random assignment and custom distribution where already implemented.

- CPU decisions must be legal under the selected mode.
- CPU must not access hidden opponent hands or future draw order.
- Thinking delay is presentation timing, not game logic.
- CPU turn animations/sounds use the shared presentation layer.
- Do not reveal CPU difficulty during gameplay if existing design hides it.

The game table asks the active engine which actions are available. For example:
- Last Chance Draw appears only in UNO-X if defined by its rules.
- Classic +4 challenge UI appears only if the reference Classic rules support it.
- Stacking controls follow the active mode.
- Mode-exclusive cards/actions never leak into the other mode.

Do not hardcode mode rules into presentation widgets.

---

# 11. Preserve existing UNO-X rules

The current UNO-X mode was implemented and tested in the five previous stages. Its existing specification and actual tests are the authority.

Before changing it:
1. Read current `GAME_RULES.md` and master specification.
2. Inspect the actual engine and tests.
3. Compare code with documented rules.
4. Preserve behaviour unless a confirmed defect exists.
5. If architecture changes are necessary, prove they do not alter gameplay semantics.

Important UNO-X features include its custom 116-card deck, Skip Everyone, flexible +2 stacking and optional Last Chance Draw, specific Wild Draw Four behaviour, normal-draw rules, finishing order/spectator behaviour and CPU configuration. The complete rules are in the existing project documentation; read them rather than reconstructing them from this summary.

Add regression tests for every UNO-X rule affected by refactoring.

---

# 12. Persistence and lifecycle

- Keep the game offline.
- Persist user settings locally.
- Persist selected mode as a setup preference if appropriate.
- Do not introduce game-save behaviour unless the existing project supports it.
- Preserve restart/exit warning if there is no save/resume feature.
- Restore mode, settings and CPU setup correctly.
- Ensure new sessions start with clean mode-specific state.
- Release audio/animation resources when leaving a session.
- Handle background/resume without duplicate turns or sounds.
- Restart must cancel old asynchronous events and animations before creating a fresh session.

---

# 13. Testing strategy

Do not rely on visual inspection alone.

## 13.1 Classic rules tests
For every reference-derived Classic rule:
- Unit tests for rule engine.
- Valid/invalid action tests.
- Turn order/effect tests.
- Two-player edge cases where relevant.
- Draw-pile recycling.
- Game completion.
- CPU legal actions.
- UI cannot bypass engine validation.

Do not blindly port JavaScript bugs or structure. Implement verified intended behaviour cleanly in Dart.

## 13.2 UNO-X regression tests
Run existing tests before and after changes. Cover:
- Deck composition.
- All special card rules.
- +2 stack and Last Chance Draw.
- Wild Draw Four.
- Skip/Reverse/Skip Everyone.
- Normal draw cases.
- UNO declaration.
- Finishing/spectator behaviour.
- Draw-pile recycling.
- CPU legality.

Expected behaviour comes from existing project specification/tests.

## 13.3 Mode isolation tests
Verify:
- Each mode uses its correct deck/rules.
- No exclusive cards leak between modes.
- No pending penalty/turn state leaks between sessions.
- Restart preserves mode but resets state.
- Play Again preselects previous mode and starts fresh.
- Setup switching works.
- Rules/help content matches mode.
- CPU actions are legal in both modes.

## 13.4 UI/interaction tests
Test mode selection, setup, card gestures, drawing, overlays, pause/resume, results, settings persistence, both landscape directions, screen sizes, touch targets, invalid actions, rapid gestures, animation overlap, reduced-motion mode, audio controls and app lifecycle.

## 13.5 Audio/animation tests
- Each semantic event triggers the intended sound once.
- Mute suppresses playback.
- Music and SFX volume are independent.
- Missing audio assets do not crash.
- Audio lifecycle works.
- Animations complete without blocking the engine.
- Repeated events do not create unbounded queues.
- Disabling animation preserves correct state and feedback.

---

# 14. Real Android phone only — no emulator

The developer does not have an Android emulator and explicitly does not want one installed or used.

The only Android test target is the developer's real phone connected to the Windows laptop by USB/ADB.

Never install Android emulator images, create/start an AVD, install Genymotion or use any emulator as fallback.

Use:

```powershell
flutter doctor -v
adb devices
flutter devices
```

Run on the connected phone:

```powershell
flutter run -d <device-id>
```

Use logs when needed:

```powershell
adb logcat
```

## 14.1 Device connection checkpoint

The phone may not be connected when this work begins.

- Continue code inspection, reference analysis, implementation, documentation and automated tests that do not require the phone.
- Before physical-device testing, check `adb devices` and `flutter devices`.
- If no authorized physical phone is detected, pause only device-dependent work.
- Ask the developer to connect the phone using USB, enable USB debugging and authorize the laptop.
- Wait for the developer's response. Do not poll continuously or indefinitely.
- After confirmation, check device detection again.
- If detected and authorized, resume the pending task without repeating completed work.
- If unavailable, mark device testing pending.
- Never use an emulator as a substitute.

## 14.2 Physical-device checks

On the real phone test:
- Landscape-left/right.
- Card readability and hand layout.
- Card animation smoothness.
- Audio latency/volume.
- Haptics.
- Touch responsiveness.
- CPU turn presentation.
- Full games in both modes.
- Pause/resume.
- Settings persistence.
- Offline operation.
- Memory/performance during longer sessions.

If screen mirroring is available, it may be used to inspect/control the real phone. It must mirror the physical phone, not an emulator.

Record actual phone model, Android version, test date and results. Clearly identify tests not performed.

---

# 15. Performance

Target a smooth, responsive 2D card game on ordinary Android hardware.

- Do not introduce a heavy 3D engine.
- Avoid unnecessary high-complexity full-screen rendering.
- Use `RepaintBoundary` only where useful.
- Avoid excessive rebuilds during card movement.
- Keep card rendering efficient.
- Dispose controllers, players, streams and timers.
- Avoid memory leaks.
- Do not decode or package unused reference images/sprites.
- Keep startup/navigation responsive.
- Test long sessions and repeated restarts.
- Avoid unnecessary dependencies.

Measure on the real phone. Do not claim a frame rate or memory target without evidence.

---

# 16. Documentation and continuity

Create or update:
1. `docs/REFERENCE_VISUAL_ANALYSIS.md`
2. `docs/REFERENCE_CONTROL_SPECIFICATION.md`
3. `docs/CLASSIC_MODE_RULES.md`
4. `docs/AUDIO_DESIGN_SPECIFICATION.md`
5. `docs/MODE_ARCHITECTURE.md`
6. `docs/VISUAL_REDESIGN_SPECIFICATION.md`
7. `docs/REDESIGN_TEST_PLAN.md`
8. `docs/REDESIGN_TEST_RESULTS.md`
9. `docs/KNOWN_ISSUES.md`
10. `docs/PROJECT_STATUS.md`
11. A detailed report under `docs/phase_reports/`, e.g. `VISUAL_REDESIGN_AND_DUAL_MODES_REPORT.md`.

Update existing equivalent documents instead of creating confusing duplicates.

Every report must distinguish:
- Implemented and verified.
- Implemented but not physically verified.
- Partially implemented.
- Not implemented.
- Blocked/awaiting developer decision.

Record architectural decisions and unresolved questions.

---

# 17. Recommended implementation order

Work in controlled phases. Do not make one huge unverified change.

### Phase A — Audit and reference study
Inspect project/docs, locate reference, analyse visuals, controls, audio and Classic rules. Document evidence. Ask about unresolved rules before implementing ambiguous behaviour.

### Phase B — Architecture and Classic mode
Design mode separation. Preserve UNO-X engine. Implement Classic from verified reference rules. Add mode selection and mode-aware setup. Add tests for both modes and isolation.

### Phase C — Visual system and card rendering
Define design tokens. Implement Flutter-native card faces/backs. Implement table, hands, piles and player indicators. Redesign menus, setup, pause, settings and results.

### Phase D — Reference-style controls
Implement observed selection/draw/play controls natively. Add feedback and invalid-action handling. Test both engines.

### Phase E — Animation and effects
Implement deal/draw/play/selection and special-action animations. Verify event ordering and timing.

### Phase F — Audio and haptics
Implement original/licensed audio, music/SFX settings, haptics and persistence. Verify lifecycle and mute behaviour.

### Phase G — Integration and QA
Run automated tests. Play complete games in both modes. Verify CPU, animation, audio, settings and lifecycle. Test on the real phone only. Fix issues and update reports.

Do not proceed past critical defects that make later work unreliable. Independent work may continue while phone connection is pending.

---

# 18. Definition of done

## Modes
- [ ] Mode selection offers Classic and UNO-X.
- [ ] Classic follows verified reference rules.
- [ ] UNO-X retains its previous custom rules.
- [ ] Correct deck/action set in each mode.
- [ ] CPU legal in both modes.
- [ ] No cross-mode state leakage.
- [ ] Rules/help changes with mode.

## Visuals
- [ ] Redesigned based on reference analysis.
- [ ] Flutter-native dynamic card rendering.
- [ ] No copied reference sprite/card/background images packaged.
- [ ] Coherent menus and game table.
- [ ] Polished hands, piles and turn indicators.
- [ ] Both landscape directions supported.

## Controls
- [ ] Reference control method inspected/documented.
- [ ] Equivalent native Flutter controls implemented.
- [ ] Reliable touch interaction.
- [ ] Invalid/duplicate actions handled safely.

## Animation
- [ ] Deal/draw/play animations.
- [ ] Selection and special-action feedback.
- [ ] Smooth and rule-independent animations.
- [ ] Reduced/disabled animation works.
- [ ] No stale animations after restart.

## Audio/haptics
- [ ] UI/gameplay sounds present.
- [ ] Music original/licensed if included.
- [ ] No unlicensed extracted sound packaged.
- [ ] Independent music/SFX controls.
- [ ] Settings persist.
- [ ] Haptics configurable.

## Quality
- [ ] Existing UNO-X regression tests pass.
- [ ] Classic tests pass.
- [ ] Mode isolation tests pass.
- [ ] UI/interaction tests pass.
- [ ] No critical known issue remains.
- [ ] Real-phone tests performed and documented, or marked pending.
- [ ] No emulator installed or used.

---

# 19. Final instructions

Act as a senior Flutter game developer, game UX designer, animation engineer and QA engineer.

Be evidence-driven:
- Inspect before changing.
- Understand the reference before recreating.
- Preserve the existing UNO-X engine and rules.
- Derive Classic rules from the supplied source.
- Recreate the reference visual/control experience with original Flutter-native rendering.
- Do not copy images or sprites.
- Do not reuse extracted sound without established permission.
- Build a maintainable dual-mode architecture.
- Test each mode independently.
- Use the real Android phone only.
- Ask the developer when a source location or rule is genuinely ambiguous.
- Never invent successful test results.

At the beginning, inspect the workspace and identify the extracted reference folder. Produce a concise audit summary and implementation plan. If the reference folder is missing or ambiguous, ask the developer to identify it before making reference-dependent design or rule assumptions.

Do not stop at mockups or a plan. After the audit and essential clarifications, implement the enhancement in the existing Flutter project, test it, update documentation and provide a truthful completion report.
