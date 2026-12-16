# Epic: Interaction (E)

> **Layer**: Core
> **GDD**: design/gdd/interaction.md
> **Architecture Module**: Interaction (E)
> **Status**: Ready
> **Stories**: 12 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Sphere cast and reach (Formula 1) | Logic | Ready | ADR-0006 |
| 002 | Held target reach, walls and tie-breaks | Logic | Ready | ADR-0006 |
| 003 | Interactable registration and the object data | Integration | Ready | ADR-0007, ADR-0003 |
| 004 | Kayak, "Get out" and "Get up" targets | Integration | Ready | ADR-0006, ADR-0007 |
| 005 | Contexts, suspension and held presses | Integration | Ready | ADR-0006, ADR-0005 |
| 006 | One press, one use; refusals and the lockout (Formula 2) | Logic | Ready | ADR-0002, ADR-0003 |
| 007 | Owner answers, states and the prompt model | Logic | Ready | ADR-0002, ADR-0007 |
| 008 | Object tint weight (Formula 3) | Logic | Ready | ADR-0001 |
| 009 | Config knobs and the cast budget | Logic | Ready | ADR-0006, ADR-0004 |
| 010 | Main wiring and handler registrations | Integration | Ready | ADR-0003, ADR-0006, ADR-0007 |
| 011 | Prompt drawing, glyph and dimming | UI | Ready | ADR-0011 |
| 012 | Co-op targets and the host round trip | Integration | Ready | ADR-0015, ADR-0002 |

All 26 GDD acceptance criteria land in one story each (AC-1..3: 001; AC-4..6: 002; AC-15: 003; AC-7, 8, 25: 004; AC-9, 10, 14, 21: 005; AC-11..13: 006; AC-16, 26: 007; AC-19: 008; AC-23, 24: 009; AC-17, 18, 20: 011; AC-22: 012). Stories 003 and 010 add criteria derived from ADR-0007 and ADR-0003.

## Overview

Interaction (E) is the one way the player uses the world. While in the Gameplay context, on foot or in the kayak, it reads Player Controller's `aim_ray`, finds the interactable the player faces within reach, shows that object's prompt with the glyph of the device in use, and on `interact` asks the object's owner to carry out the use. It owns finding and choosing the target, the prompt and the use request, and nothing about what any object does. ADR-0006 fixes one sphere cast per physics step (`cast_motion` plus `get_rest_info`, verified on 4.7.2 with Jolt) and the kayak as a target; ADR-0007 defines `Interactable` and the area's `bind`. The prompt's text and glyph wait for ADR-0011.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0006: Kayak Body and Player Physics | One sphere cast per physics step; use colliders; the berthed kayak as a "Get in" target | HIGH |
| ADR-0007: Scene Structure and Transitions | `Interactable extends StaticBody3D`, registered by the area's `bind`; a hit on a slot's berthed kayak body is the kayak target | MEDIUM |
| ADR-0002: Game Composition, Session and Game Time | `query`/`use` routed to the object's owner; shared objects answered by the host | HIGH (engine version; the APIs used are LOW) |
| ADR-0001: Rendering Pipeline | The focus tint through `RetroTint` | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-interaction-001 | One focused object within reach along `aim_ray`; glyph, verb, name; tint through `RetroTint` | ADR-0006 + ADR-0011 ✅ (the cast in ADR-0006; the prompt in ADR-0011, Accepted 2026-12-16) |
| TR-interaction-002 | `query`/`use` routed to the object's owner; shared objects answered by the host (rule 15) | ADR-0002 ✅ |
| TR-interaction-003 | ≤ 0.1 ms per physics step (AC-24) | ADR-0006 ✅ |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/interaction.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
