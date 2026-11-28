# UNO X — UI/UX Specification (For Future Stages)

> **Stage 1 Status:** UI/UX is **not implemented** in Stage 1. This document captures the agreed UI/UX requirements from the rulebook and Stage 1 specification for Stage 3 implementation.

## 1. Platform & Orientation
- Target platform: Android phones (offline).
- Supported orientations: **Landscape left** and **landscape right** only.
- Card artwork: Recreated programmatically in Flutter using custom widgets, vector shapes, `CustomPainter`, gradients, shadows, and highlights (reference photos are never displayed directly as raw assets).

## 2. Visual Style (Hybrid Direction)
- Classic UNO-inspired card clarity combined with a modern dark premium table.
- Four vibrant suit colours (Red, Green, Blue, Yellow) + distinct Wild and Wild +4 artwork.
- Custom **Skip Everyone** symbol: circular design with **one arrow**, visually distinct from Reverse (two arrows) and normal Skip (barred circle).
- 2D rendering with subtle 2.5D elevation, shadows, highlights, and restrained glow.

## 3. Contextual Gameplay Controls & Overlays
- Show temporary decision controls only when required by `GamePhase` / `PendingDecision` (via engine state and `legalActionsForCurrentPlayer()`):
  - **Wild / Wild +4:** 4-colour chooser (`Red`, `Green`, `Blue`, `Yellow`).
  - **+2 Challenge:** Stack held `+2` (enabled only if legal), Accept Penalty, or Last-Chance Draw.
  - **Last-Chance Draw (+2 revealed):** `PLAY +2` vs `KEEP +2 & ACCEPT PENALTY`.
  - **Normal Draw Case A (playable card drawn):** Play drawn card vs Keep card.
  - **Human Finished Early (while CPUs remain):** `WATCH` vs `LEAVE`.
  - **Pause / Exit:** Confirmation dialog warning about unsaved progress loss.
- Darken/dim the background table while a mandatory decision overlay is active, disabling unrelated interactions until resolved.

## 4. Hidden UNO Timing Requirement
- When the human drops from 2 cards to 1, an internal ~2–3 second UNO window runs.
- **No visible countdown bar or permanent reminder** may be shown; the human must remember to trigger UNO during the window.
- Stage 3 will design the discoverable UNO trigger control while invoking `UnoGameEngine.declareUno(...)` and driving `UnoGameEngine.checkUnoTimeout()`.

## 5. Animation & Audio Synchronization Principles
- UI subscribes to typed `GameEvent`s emitted by `UnoGameEngine` (and `ActionResult.events`) to drive animations for dealing, playing, drawing, multi-card penalties, `+2` stacking, Wild colour transitions, Reverse direction flips, Skip, one-by-one Skip Everyone opponent skips, UNO calls, finishing badges, and spectator transitions.
- **Critical Architecture Rule:** Animation completion must **never** decide or mutate game rules; the engine remains the sole authority.
- Spectator mode (`WATCH`) adds a speed bar (`1×`, `2×`, `3×`, `4×`) affecting presentation timing only.
- CPU thinking delays (`0.4s–1.8s` natural variance) belong to Stage 2/3 orchestration, not inside the pure Stage 1 rule engine.
