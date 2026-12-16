# Story 002: The box through step 1 and a blackout

> **Epic**: Deliveries & Drop Box
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/deliveries-drop-box.md` (rules 4, 7)
**Requirement**: `TR-deliveries-drop-box-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions (with ADR-0003)
**ADR Decision Summary**: The overnight runs through Scene Flow's Hold in a fixed order: context first, steps 1–4, wake-up save, step 5. Step 1 spoils only fish outside the box; a blackout does not run the overnight. A handler registered in a slot runs on the host.
**ADR Version**: 2026-12-16 (ADR-0007); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Overnight steps are handlers registered with Day, Night & Sleep; a Feature module never calls it.
- Forbidden: Never leave a line, wait or catch alive into overnight steps 1–4.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/deliveries-drop-box.md`, scoped to this story:*

- [ ] **AC-4:** with a fresh fish in the box and one on the stringer, step 1 spoils the stringer fish and the boxed one is still fresh when step 2 hands it to Economy; a fish dropped during the midnight grace is fresh at step 2.
- [ ] **AC-8:** with a box holding catches, a pending order line, a waiting payout and an arrived item, a blackout leaves every one unchanged.

---

## Implementation Notes

- Spoilage is Inventory & Storage's (step 1 handler); this story proves the box is not touched by it. The drop path (story 001) must work in the grace window.
- Fakes for the step runner and the blackout event (`blacked_out`) until Day, Night & Sleep and Hunger land.
- The box takes no action on `blacked_out`; assert by snapshotting the section before and after.

---

## Out of Scope

- Story 003, 004: steps 2 and 3
- Hunger, Munchies & Drunk epic: the blackout itself

---

## Files

- src/deliveries/deliveries.gd
- tests/integration/deliveries/deliveries_overnight_spoilage_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/deliveries/deliveries_overnight_spoilage_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/deliveries-drop-box/story-001-drop-and-take-back.md`
- Unlocks: `story-003-step-2-payout.md`
