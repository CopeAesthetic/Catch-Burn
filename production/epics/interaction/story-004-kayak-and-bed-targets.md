# Story 004: Kayak, "Get out" and "Get up" targets

> **Epic**: Interaction (E)
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/interaction.md` (rule 5; Edge Cases)
**Requirement**: `TR-interaction-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics (with ADR-0007)
**ADR Decision Summary**: A berthed kayak is the one target that is not an `Interactable`: when `player_controller.kayak_slot(info.collider_id)` is 0 or more, the target is that slot's kayak, and its query and use are Player Controller's handlers, which Interaction registers in its own `setup`. In the kayak there is no cast on the water: "Get out" is the target whenever `at_berth` is true, refused while any paddle hold is up.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (Jolt default since 4.6)
**Engine Notes**: None beyond story 001.

**Control Manifest Rules (this layer)**:
- Required: A berthed kayak is recognised by `kayak_slot(collider_id)`.
- Forbidden: Never make an area node an `Interactable` for a kayak; never call a module built later.
- Guardrail: ≤ 0.1 ms per local player per step.

---

## Acceptance Criteria

*From GDD `design/gdd/interaction.md`, scoped to this story:*

- [ ] **AC-7:** a kayak player with `at_berth` true and `head_yaw` 90° has "Get out" as the target and the prompt model shows; with `at_berth` false and a Tackle Box on the aim line at 1.5 m there is no target; with `at_berth` true and the state Capsized, none; in co-op a player on foot facing a friend's kayak at its berth 1.5 m ahead has no target, and facing their own, "Get in" is Ready.
- [ ] **AC-25:** with `at_berth` true and a stub Casting & Tangle holding the paddle, "Get out" is the target in Refused with the text "Line is out" and no tint; `interact` sends no `use` and raises one `use_refused`, the state staying Kayak; when the stub lets go (no change signal) the prompt is Ready on the next step because `kayak_get_out` is asked every step, and a press sends `use` for `kayak_get_out`; with two holds from two named owners it stays Refused until both let go.
- [ ] **AC-8:** a co-op player reported In Bed by a stub Day, Night & Sleep has "Get up" as the target whatever the view faces; when the stub reports the overnight has begun, Interaction is Suspended and a press sends nothing.

---

## Implementation Notes

- "Get out" has `id` `kayak_get_out`, owned by Player Controller; "Get up" carries the bed's own `id` `bed`.
- Neither is cast, so neither takes part in the tie-break.
- A friend's kayak is solid to the cast and never the target.

---

## Out of Scope

- Player Controller: starting Boarding or Disembarking (its story 012)
- The prompt's look (story 011)

---

## Files

- src/interaction/interaction.gd
- src/interaction/special_targets.gd
- tests/integration/interaction/interaction_kayak_and_bed_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/interaction/interaction_kayak_and_bed_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interaction/story-002-held-reach-walls-and-ties.md`, `story-003-interactable-registration-and-data.md`, `production/epics/player-controller/story-012-boarding-berth-and-disembarking.md`
- Unlocks: `story-010-main-wiring-and-registrations.md`
