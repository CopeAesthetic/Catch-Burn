# Epic: Player Controller

> **Layer**: Core
> **GDD**: design/gdd/player-controller.md
> **Architecture Module**: Player Controller
> **Status**: Ready
> **Stories**: 21 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Bodies, collision layers and the physics budget | Logic | Ready | ADR-0006 |
| 002 | Tuning file and knob schema | Logic | Ready | ADR-0006, ADR-0004 |
| 003 | Walking on foot (Formula 1) | Logic | Ready | ADR-0006 |
| 004 | Movement only in Gameplay; frozen steps | Integration | Ready | ADR-0006, ADR-0002 |
| 005 | Look angles, eye height and focus loss | Logic | Ready | ADR-0006 |
| 006 | Camera, interpolation above 60 Hz and field of view | Visual/Feel | Ready | ADR-0006, ADR-0001 |
| 007 | Kayak sway and the aim ray | Visual/Feel | Ready | ADR-0006 |
| 008 | Hull and bow visual | Visual/Feel | Ready | ADR-0006 |
| 009 | Kayak speed, drag and equipped kayak stats (Formula 4) | Logic | Ready | ADR-0006 |
| 010 | Kayak heading, free look and paddle holds | Logic | Ready | ADR-0006 |
| 011 | Bank slide (Formula 5) and water plants | Integration | Ready | ADR-0006 |
| 012 | Boarding, the berth and disembarking (Formula 8) | Integration | Ready | ADR-0007, ADR-0006 |
| 013 | `place`, wake points and load placement | Integration | Ready | ADR-0006, ADR-0007 |
| 014 | Pushes, the tip threshold and the capsize (Formula 6) | Logic | Ready | ADR-0006 |
| 015 | A capsize costs no items; solo never tips | Integration | Ready | ADR-0006, ADR-0003 |
| 016 | Home scene walkable safety and on-foot pass-through | Integration | Ready | ADR-0006 |
| 017 | Stuck placement and the player fade | Integration | Ready | ADR-0006 |
| 018 | In Bed: `lie_down` and `get_up` | Integration | Ready | ADR-0006, ADR-0007 |
| 019 | Published state and footstep events | Logic | Ready | ADR-0003 |
| 020 | Main wiring at step 10 and the tick drivers | Integration | Ready | ADR-0006, ADR-0002 |
| 021 | Remote pushes and co-op controller state | Integration | Ready | ADR-0015, ADR-0006 |

All 40 GDD acceptance criteria land in one story each (AC-1..3: 003; AC-4, 5: 004; AC-6, 8, 11: 005; AC-9, 36: 006; AC-10, 30: 007; AC-35: 008; AC-12..14, 19: 009; AC-7, 15, 16: 010; AC-17, 18, 39: 011; AC-20..22: 012; AC-23..25: 013; AC-26..28: 014; AC-29, 37: 015; AC-31, 33: 016; AC-32: 017; AC-40: 018; AC-38: 019; AC-34: 001). Story 021 has no GDD criterion: rule 21 has none that can run before Multiplayer (GDD QA gap), so it carries derived ones. Co-op parts left to Multiplayer (Alpha).

## Overview

Player Controller is the player's body and eyes. It turns `move` and `look` into first-person walking in the shack and on the dock and into paddling the kayak on the pond, and it places and aims the camera that every other system reads: the cast goes where the camera points, the interaction prompt reads what it faces, and the world is drawn from it. Per player it owns the body, camera and state (On foot, Kayak, Boarding, Disembarking, Capsized, In Bed), the kayak's base `paddle_speed` and `tip_resistance`, and `place`, `lie_down`, `get_up` and `apply_push`. ADR-0006 settles the body (a kinematic body on a flat water plane), interpolation above 60 Hz, and the per-step budget. The ramp, AC-36, `top_level` and the budget measurement are owed in the first stories.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0006: Kayak Body and Player Physics | Body type; physics interpolation vs per-frame integration; pushes and the soft capsize; `aim_ray` (`aim_origin`, `aim_direction`); the Interaction sphere cast; the `placeholder_fade_s` fade stays here (point 10) | HIGH (Jolt default since 4.6; interpolation moved to `SceneTree` in 4.5, behaviour NOT SOURCEABLE locally) |
| ADR-0007: Scene Structure and Transitions | `place` in Hold, wake points, the push-off and climb-out transitions, area facts read on `area_ready` | MEDIUM |
| ADR-0003: Event Hub and Interface Contracts | `state()` and `player_state_changed` | HIGH (engine version; the APIs used are LOW) |
| ADR-0001: Rendering Pipeline | The camera renders through the frame | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-player-controller-001 | Walking and paddling from `move`/`look`, bank slide, no fall or stuck state; smooth camera above 60 Hz (AC-36) | ADR-0006 ✅ |
| TR-player-controller-002 | `aim_ray` for every other system | ADR-0006 ✅ |
| TR-player-controller-003 | Published states: On foot, Kayak, Boarding, Disembarking, Capsized, In Bed | ADR-0006 ✅ |
| TR-player-controller-004 | `place(point)` is the only placement; `lie_down`, `get_up` | ADR-0006, ADR-0007 ✅ |
| TR-player-controller-005 | `apply_push(impulse, source)`; soft capsize that costs no items | ADR-0006 ✅ (host only; remote pushes are ADR-0015's) |
| TR-player-controller-006 | One wake point per player slot (rule 17) | ADR-0007 ✅ |
| TR-player-controller-007 | ≤ 0.2 ms per physics step for four controllers on the host (AC-34) | ADR-0006 ✅ (measured in the first story) |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/player-controller.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
