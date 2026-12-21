# Story 008: Hull and bow visual

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (rule 11; AC-35)
**Requirement**: `TR-player-controller-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics
**ADR Decision Summary**: The local player's hull and bow visual is a `top_level` node beside the kayak body, placed each rendered frame at the blended kayak pose, so the hull never judders against the camera. The rod and paddle are children of the camera. The hull is drawn on the kayak, not on the camera.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (interpolation behaviour NOT SOURCEABLE locally; own interpolation used)
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Hull visual at the blended kayak pose each rendered frame.
- Forbidden: Never parent the hull to the camera.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md`, scoped to this story:*

- [ ] **AC-35:** with the kayak at rest at pitch 0, retained screenshots at `head_yaw` 0, +90° and −90° show the bow in view at 0° and the hull's edge on the matching side at ±90°, and at all three nothing is drawn higher than 15° below the centre of the view; turning the kayak 90° with `head_yaw` held at +90° moves the hull in view with the heading.
- [ ] The hull visual's transform equals the blended kayak pose each frame, and on `place` it jumps without blending.

---

## Implementation Notes

- Evidence: `production/qa/evidence/player-controller-hull-evidence.md` with lead sign-off.
- Art is a placeholder hull and bow; real art is Presentation's.

---

## Out of Scope

- Final kayak art and animation

---

## Files

- src/player_controller/kayak_hull.gd
- src/player_controller/player_controller.gd
- production/qa/evidence/player-controller-hull-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: retained screenshots + lead sign-off in `production/qa/evidence/player-controller-hull-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-006-camera-interpolation-and-fov.md`, `story-010-kayak-heading-head-yaw-and-holds.md`
- Unlocks: None
