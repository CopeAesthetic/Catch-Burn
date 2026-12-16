# Story 008: Drop Box and dock stand interactables

> **Epic**: Deliveries & Drop Box
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/deliveries-drop-box.md` (rules 8, 14; Interaction interaction)
**Requirement**: `TR-deliveries-drop-box-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions (with ADR-0003)
**ADR Decision Summary**: An `Interactable` registers through the area's `bind`; the answers (`query(player)`, `use(player)`) come from its owner, never the object. A module built after Interaction registers `register_owner(owner_kind, query, use)` in its `setup`. An interactable is unusable in the Cutscene / Loading context.
**ADR Version**: 2026-12-16 (ADR-0007); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: Interactables extend `StaticBody3D` and are keyed by instance id (ADR-0007 point 5).

**Control Manifest Rules (this layer)**:
- Required: Register owner handlers in `setup`, with bound methods.
- Forbidden: Never reference anything under `Players` from an area node.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/deliveries-drop-box.md`, scoped to this story:*

- [ ] **AC-17:** in the MVP home and dock scenes the Drop Box is an interactable with "Open" or "Collect" and the dock stand is one with "Call", both usable on foot only and not during the overnight context.
- [ ] *From ADR-0007 point 5:* both owner kinds are registered with Interaction in Deliveries' `setup`, and `query` and `use` answer from Deliveries (the prompt follows `has_waiting(player)` from story 006); an owner id with no registered handler is no target.

---

## Implementation Notes

- The stand's `use` opens the dock screen; until story 011 lands, assert it calls a fake screen opener.
- The Drop Box's `use` opens the box screen the same way.
- The scene nodes (a Drop Box in the shack, a stand on the dock) belong to the area scenes of the Scene Flow epic; this story adds their `owner_kind` and the registration.

---

## Out of Scope

- Story 011: the screens opened
- Interaction epic: the prompt widget and the cast

---

## Files

- src/deliveries/deliveries.gd
- tests/integration/deliveries/deliveries_interactables_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/deliveries/deliveries_interactables_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/deliveries-drop-box/story-006-collect-all.md`; the `interaction` and `scene-flow-loading` epics (fakes until they land)
- Unlocks: `story-011-box-and-stand-screens.md`
