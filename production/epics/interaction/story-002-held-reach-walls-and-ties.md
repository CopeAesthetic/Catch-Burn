# Story 002: Held target reach, walls and tie-breaks

> **Epic**: Interaction (E)
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/interaction.md` (rules 3, 4; Formula 1; Edge Cases)
**Requirement**: `TR-interaction-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics
**ADR Decision Summary**: As story 001: one sphere cast per local player per step; the first hit is an interactable or anything solid (walls, furniture, the dock edge, other players and kayaks, and doors), so a wall hides a target behind it.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (Jolt default since 4.6)
**Engine Notes**: A tie between equal-distance hits needs a stable order; do not rely on the physics server's order (not stated in the local reference).

**Control Manifest Rules (this layer)**:
- Required: Use the direct space state only inside `physics_tick`; step once after building a scene.
- Forbidden: Never use `RayCast3D` or `ShapeCast3D`.
- Guardrail: ≤ 0.1 ms per local player per step.

---

## Acceptance Criteria

*From GDD `design/gdd/interaction.md`, scoped to this story:*

- [ ] **AC-4:** a target held at 1.9 m stays at 2.1 m and is dropped at 2.3 m; looking away and back at 2.1 m gives no target until 2.0 m or closer; with `reach_exit_factor` 1.0 it is dropped when it passes 2.0 m; a nearer interactable's face at 2.05 m hides the held target at 2.1 m and does not take over (no target), and at 1.95 m it is the target.
- [ ] **AC-5:** a wall 1.0 m ahead hides an interactable 1.5 m ahead (no target); a solid prop moving between eye and target loses the target while it is in the way and returns it when it moves.
- [ ] **AC-6:** two interactables with `id` "bed" and "fridge" at the same distance on the sphere's path give "bed" as the target on 100 of 100 runs (ties go to the lowest `id`).

---

## Implementation Notes

- The extended reach is `reach_m × reach_exit_factor`; only the held target may use it (Formula 1).
- Tie-break: sort equal-distance hits by `id` (`StringName` compare), never by instance id or physics order.

---

## Out of Scope

- Kayak and bed targets (story 004)

---

## Files

- src/interaction/target_cast.gd
- tests/unit/interaction/interaction_held_target_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/interaction/interaction_held_target_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interaction/story-001-sphere-cast-and-reach.md`
- Unlocks: `story-004-kayak-and-bed-targets.md`
