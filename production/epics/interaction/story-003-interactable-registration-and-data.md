# Story 003: Interactable registration and the object data

> **Epic**: Interaction (E)
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/interaction.md` (rules 6, 7)
**Requirement**: `TR-interaction-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions (with ADR-0003 for `register_owner`)
**ADR Decision Summary**: An `Interactable` extends `StaticBody3D` with `id`, `owner_kind: StringName` and verb and name keys into data; the area root's `bind` calls `services.interaction.add_interactable(self)`, and `unbind()` removes them before the free. Owners later than Interaction register `register_owner(owner_kind, query, use)`. `bind` reads only references and ids, never a global transform.
**ADR Version**: 2026-12-16 (ADR-0007); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (ADR-0007)
**Engine Notes**: A cast can hit a freed area's body in the frame of the free (verified); key by instance id and treat a null `instance_from_id` as no target.

**Control Manifest Rules (this layer)**:
- Required: An `Interactable` is a `StaticBody3D` registered by the area root's `bind`; owners answer `query`/`use` via `register_owner`.
- Forbidden: Never reference the `Players` subtree from an area node; never make an area node an `Interactable` for a kayak.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/interaction.md` and ADR-0007 Decision 5, scoped to this story:*

- [ ] **AC-15:** on loading the home scene, each interactable that exists at the current tier exists with a verb and a name from the data file (at MVP: the bed, The Drop Box, the Tackle Box, the Cooler, the kayak and the stand); the test lists the tier's set, so a later object is not a failure and an extra one is; an interactable whose owner is absent loads dimmed with no text, a warning naming its `id` is logged and the game continues.
- [ ] `add_interactable` and `remove_interactable` key by instance id; after `unbind` a cast that still hits the freed body gives no target and no error.
- [ ] An unknown interactable `id` (not in the data file) fails the area check with a named report.

---

## Implementation Notes

- The verbs and names are rows in the interactables data file (ADR-0004 format, tuning of Interaction is separate); text is provisional (GDD Open Question 4).
- `register_owner` may be called after Interaction's `setup` by modules built later; an owner registering late undims its objects on the next step.

---

## Out of Scope

- Story 007: how `query` answers drive the state
- The area scenes themselves (Scene Flow / level work)

---

## Files

- src/interaction/interaction.gd
- src/interaction/interactable.gd
- data/content/interactables.json
- tests/integration/interaction/interaction_registration_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/interaction/interaction_registration_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interaction/story-001-sphere-cast-and-reach.md`, `production/epics/scene-flow-loading/story-007-area-contract.md`
- Unlocks: `story-004-kayak-and-bed-targets.md`, `story-007-owner-answers-and-states.md`
