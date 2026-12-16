# Story 007: Stack-cap load check

> **Epic**: Inventory & Storage
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/inventory-storage.md` (Formula 3)
**Requirement**: `TR-inventory-storage-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Content rules are checked once at build step 3 and a broken value stops the game, every error named; a cross-system rule (a cap against another system's grams per hit) is a check in the data pass, not a runtime clamp. Knob ranges live in the owning system's schema.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Tuning values come from `data/tuning/<system>.json` via `knobs`; every failure names the value.
- Forbidden: Never silently repair bad data.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/inventory-storage.md`, scoped to this story:*

- [ ] **AC-22:** with a Chill Meter fake giving 250 mg per hit (reference flower loadout: the One Hitter) and `flower_cap_mg` 7,000 the check passes (28 hits); 400 mg per hit (17.5 hits, under 20) fails naming the strain and the form. A fake giving 100 mg per concentrate hit with the lightest "needs concentrate" item and no mask, `conc_cap_mg` 2,000, passes (20 hits, on the line); 150 mg (13.3 hits) fails. Gear data in which no item needs concentrate skips the concentrate check with one warning. A cap of 0, or `gram_step_mg` above the smallest gram cap, fails naming the knob.

---

## Implementation Notes

- The minimum is 20 hits from a full stack at the lightest reference loadout (GDD Formula 3). With Chill Meter's real defaults (100 mg flower, 80 mg concentrate) the real data passes at 70 and 25 hits; add that as a fixture line once Chill Meter's data exists.
- The check bounds only the lightest loadout; heavy gear is an intended cost (GDD Open Question 3, closed).

---

## Out of Scope

- Story 006: stack behaviour at runtime
- Chill Meter & Smoking epic: the grams per hit data

---

## Files

- src/inventory_storage/cap_check.gd
- tests/unit/inventory_storage/inventory_storage_cap_check_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/inventory_storage/inventory_storage_cap_check_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/inventory-storage/story-006-cooler-stacks-and-room.md`
- Unlocks: None
