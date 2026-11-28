# UNO X — Master Specification

## 1. Product Identity
- **Product Name:** UNO X
- **Platform:** Android phones
- **Framework / Language:** Flutter & Dart
- **Connectivity:** 100% offline core gameplay (no account, server, backend, or internet dependency)
- **Orientation:** Landscape left and landscape right
- **Players:** 2–4 total players (1 human player vs. 1–3 CPU opponents)
- **Gameplay Style:** Custom UNO-inspired colour-and-symbol matching card game
- **Initial Release Scope:** Single-device Human-vs-CPU offline gameplay
- **Out of Scope for Initial Release:**
  - Online multiplayer / accounts / servers
  - Points/scoring totals (ranking is purely by finishing order)
  - Two-sided UNO Flip-style mechanic (noted only as a possible future-version idea)

## 2. Visual & Experience Direction (Hybrid Style)
Agreed visual direction for Stage 3 UI/UX:
- Familiar classic UNO-inspired card identity paired with a modern, premium dark table interface.
- Four vibrant suit colours (Red, Green, Blue, Yellow) plus distinct colourless Wild / Wild +4 treatments and the custom circular single-arrow Skip Everyone card.
- 2D Flutter custom painting / vector rendering with subtle 2.5D depth, layering, shadows, highlights, and restrained glow (no Unity, Unreal Engine, or heavy 3D runtime).
- Card faces recreated programmatically in Flutter rather than displaying raw reference photos.
- Smooth, readable card movement, contextual overlays, and responsive landscape layout.

## 3. Five-Stage Development Plan
1. **Stage 1 — Foundation, Domain Architecture & Complete Game Engine:** Pure-Dart, UI-independent domain models, 116-card deck, state machine, all finalized rules, domain events, public engine API, and comprehensive unit + simulation tests.
2. **Stage 2 — CPU Intelligence & Strategic AI:** Strategic multi-difficulty CPU decision engine operating solely through the Stage 1 public engine API and safe perspective snapshots, with realistic randomized thinking delays (`0.4s–1.8s`).
3. **Stage 3 — Complete UI/UX, Gameplay Table & Animations:** Landscape table UI, custom-drawn card faces, contextual dimmed overlays, hidden-timer UNO control, animations, spectator mode (`WATCH` / `LEAVE`, `1×–4×` speed), exit confirmation, and settings.
4. **Stage 4 — Integration, Testing, Quality Assurance & Polish:** End-to-end integration testing, widget/golden/performance verification, edge-case hardening, and accessibility/motion polish.
5. **Stage 5 — Final Android Release & APK:** Release signing configuration, Android manifest/icon/orientation hardening, final QA regression, and release APK build.
