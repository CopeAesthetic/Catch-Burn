# Story 011: Bank slide (Formula 5) and water plants

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (rule 14; Formula 5)
**Requirement**: `TR-player-controller-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics
**ADR Decision Summary**: The kayak's bank slide is our code: a floating `move_and_slide` never changes `velocity`, so after it Player Controller applies Formula 5 to the stored 2D velocity once per slide collision, `v ← v − min(0, v · n) × n`, with the normal's `y` removed and renormalised. The kayak has `wall_min_slide_angle = 0`; a sloped bank acts as a vertical wall; the body's `velocity` is never read back.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (Jolt default since 4.6)
**Engine Notes**: Verified on 4.7.2 with Jolt: 4.5 m/s keeps 3.18 m/s along a 45° bank, 0.78 m/s at 10°, stops head-on. The figures were not recorded against a named shape; record them here for the kayak's `CylinderShape3D`.

**Control Manifest Rules (this layer)**:
- Required: Apply Formula 5 per slide collision with the normal flattened to the water plane.
- Forbidden: Never rely on the engine's floating `move_and_slide` to slide the kayak velocity.
- Guardrail: ≤ 0.2 ms per physics step for four controllers.

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md`, scoped to this story:*

- [ ] **AC-17:** a kayak at 4.5 m/s meeting the bank at 45° has 3.18 m/s along the bank afterwards; head-on it has 0 with no velocity away from the bank (no bounce).
- [ ] **AC-18:** a kayak paddled into the tightest corner of Lil' Puffin' Pond's bank and dock, with `move.x` held either way for 2 s then `move.y` −1 for 3 s, reports 0 contacts on the final frame.
- [ ] **AC-39:** a kayak at a steady 4.5 m/s driven through a lily-pad patch and a reed bed fires no `hull_contact` event and its speed does not change.

---

## Implementation Notes

- Pure `slide_velocity(v, normals)` for the formula; the integration test uses the real Lil' Puffin' Pond collision scene.
- Lily pads and reeds have no collision (rule 14).
- A fake audio sink counts `hull_contact` events.

---

## Out of Scope

- Pushes and capsize (story 014)
- Audio's use of `hull_contact`

---

## Files

- src/player_controller/kayak_movement.gd
- tests/unit/player_controller/player_controller_bank_slide_test.gd
- tests/integration/player_controller/player_controller_bank_corner_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/player_controller/player_controller_bank_corner_test.gd` — must exist and pass (with `tests/unit/player_controller/player_controller_bank_slide_test.gd` for the formula)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-010-kayak-heading-head-yaw-and-holds.md`, `production/epics/scene-flow-loading/story-007-area-contract.md`
- Unlocks: `story-015-capsize-costs-nothing.md`
