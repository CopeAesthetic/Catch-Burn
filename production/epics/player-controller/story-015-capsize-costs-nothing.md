# Story 015: A capsize costs no items; solo never tips

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (rules 18, 20)
**Requirement**: `TR-player-controller-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics (with ADR-0003 for the `capsized` event)
**ADR Decision Summary**: The capsize is a state and a timer plus a camera dip, moving no body; fish, Cooler, strains and gear are untouched. A catch in progress is lost like any failed catch: Casting & Tangle is told through an event and ends the catch. Nothing in a solo game calls `apply_push`.
**ADR Version**: 2026-12-16 (ADR-0006); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (Jolt default since 4.6)
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Events carry slot ids and content ids, never nodes or records.
- Forbidden: Never call a module built later (Casting & Tangle reacts to the event).
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md`, scoped to this story:*

- [ ] **AC-29:** in a solo game, a scripted driver paddling at full speed into each class of collider (bank, dock, post, rock) from 8 headings each never reaches the Capsized state and never calls `apply_push`.
- [ ] **AC-37:** with a catch in progress when a capsize begins, Casting & Tangle (a fake consumer until it exists) is told and the catch ends as failed; the stringer, Cooler, strains and gear are unchanged item for item.

---

## Implementation Notes

- The fake consumer subscribes to `capsized` through the Event Hub; the real one is the Casting & Tangle epic's.
- Item-for-item comparison uses the real Inventory snapshot when that module exists, otherwise a fixture of the same shape.

---

## Out of Scope

- Casting & Tangle epic: how it ends the cast
- Multiplayer: what a capsize looks like to others

---

## Files

- tests/integration/player_controller/player_controller_capsize_cost_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/player_controller/player_controller_capsize_cost_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-011-bank-slide.md`, `story-014-push-tip-and-capsize.md`, `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`
- Unlocks: None
