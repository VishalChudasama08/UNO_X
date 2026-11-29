# UNO X — Development Roadmap

| Stage | Name | Scope & Primary Deliverables | Status |
|---|---|---|---|
| **1** | **Foundation, Domain Architecture & Complete Game Engine** | Validated Flutter project foundation, pure-Dart UI-independent domain models, exact 116-card deck, centralized turn/penalty/UNO/recycling state machine, typed actions & domain events, public engine API, unit + simulation test suites, persistent docs & Stage 1 report. | **Complete & Verified** |
| **2** | **CPU Intelligence & Strategic AI** | Multi-profile strategic CPU decision engine (`Easy`, `Medium`, `Hard`) consuming Stage 1 engine snapshots and `legalActionsForPlayer(...)` without duplicating rules; colour/hand/opponent-count heuristics; `+2`/`+4`/Skip/Reverse/Skip Everyone/Wild strategy; manual, balanced random & custom-probability difficulty assignment; randomized `0.4s–1.8s` thinking-delay policy; deterministic AI & simulation tests. | **Complete & Verified** |
| **3** | **Complete UI/UX, Gameplay Table & Animations** | Landscape Flutter table UI, custom-painted 116-card artwork, contextual dimmed overlays, hidden-timer UNO interaction, event-driven animations, spectator mode (`WATCH`/`LEAVE`, `1×–4×` speed), exit confirmation, settings & audio hooks. | **Next** |
| **4** | **Integration, Testing, Quality Assurance & Polish** | End-to-end UI + CPU + Engine integration tests, lifecycle/pause/background hardening, spectator & gesture stress testing, performance profiling, accessibility/reduced-motion verification. | Planned |
| **5** | **Final Android Release & APK** | Android release signing configuration, manifest/icon/orientation verification, final full regression suite, release APK build and verification. | Planned |
