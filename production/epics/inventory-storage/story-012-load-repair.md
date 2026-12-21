# Story 012: Load repair: retired ids, unknown items and over-capacity saves

> **Epic**: Inventory & Storage
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/inventory-storage.md` (Edge Cases; Formula 4)
**Requirement**: `TR-inventory-storage-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership
**ADR Decision Summary**: `from_plain` must validate what it reads: clamp or repair a bad value the way its GDD says, keep unknown ids (a retired id loads inert), never raise an event, and return `OK` or an error for data it cannot use.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW at MVP
**Engine Notes**: None beyond story 011's integral-float rule.

**Control Manifest Rules (this layer)**:
- Required: `from_plain` keeps unknown ids and repairs as the GDD says; unknown content logs exactly one warning.
- Forbidden: Never raise an event from `from_plain`; never discard a stack or catch because the capacity shrank.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/inventory-storage.md`, scoped to this story:*

- [ ] **AC-23:** a save with a retired rod id in the rod slot loads with Grandpa's Cane Pole in it; a save with a stack whose strain id is unknown loads showing "Unknown item", logs exactly one warning, `take_mg` on it returns 0, and it can be moved home.
- [ ] **AC-24:** a save with 10 catches and a stringer capacity of 8 keeps all 10, and the next landing's keep-the-best runs against the lowest of the 10; a save with 6 Cooler stacks (one a part-full Reggie flower stack) and capacity 4 keeps all 6 with `free_slots` 0, more Reggie flower fills only the part-full stack, and a kind with no stack moves 0 and shows "No room in the Cooler".

---

## Implementation Notes

- Over-capacity is never trimmed at load; `free_slots` is clamped at 0 and Formula 4's `room` at 0 (story 006).
- An unknown id keeps its stack as plain data so a later data update can understand it; moving it home is the only action allowed on it.

---

## Out of Scope

- Story 011: the normal round trip

---

## Files

- src/inventory_storage/inventory_section.gd
- tests/unit/inventory_storage/inventory_storage_load_repair_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/inventory_storage/inventory_storage_load_repair_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/inventory-storage/story-006-cooler-stacks-and-room.md`, `story-011-player-section-round-trip.md`
- Unlocks: None
