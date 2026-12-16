# Story 012: Knob load checks

> **Epic**: Casting & Tangle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/casting-tangle.md` (Formulas 1, 2, 4, 5; Tuning Knobs)
**Requirement**: `TR-casting-tangle-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Each system with knobs declares a `static func knob_schema() -> KnobSchema` (name, type, range from its GDD, policy `refuse` by default) so `Main` checks `data/tuning/<system>.json` at step 3 before the system exists; a refused value fails the load and every error names the value. A cross-knob rule is a check in the same pass.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; no engine API beyond `JSON`/`FileAccess` reading
**Engine Notes**: The GDD labels these criteria Config; they are code (refusal logic), so the story is Logic with unit tests.

**Control Manifest Rules (this layer)**:
- Required: Tuning values come from `data/tuning/casting_tangle.json` via `knobs` in `setup()`.
- Forbidden: Never silently repair a refused knob.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/casting-tangle.md`, scoped to this story:*

- [ ] **AC-28:** with the defaults `cast_max_m` is 29.9 and the data loads with `fog_start_m` 32; `cast_base_max_m` 23.1 is refused naming Retro Rendering's Formula 4 constraint; `cast_distance_cap` 0 with a rod at +0.10, or a rod at +0.35 with the cap at 0.30, is refused naming the item.
- [ ] **AC-29:** `cast_charge_s` 0.2, `cast_base_max_m` 6 with a floor of −0.5, and `tangle_presses_base` 15 with a floor of −0.7 are each refused at load, and the message names the rule broken.

---

## Implementation Notes

- Defaults (sketch-derived, untuned): `cast_base_max_m` 23, `cast_min_m` 5, `cast_flight_s` 0.7, `tangle_presses_base` 15, `line_recover_s` 0.4, `cast_distance_cap` +0.30.
- The `fog_start_m` constraint reads Retro Rendering's data; until that data exists use a fixture value of 32.

---

## Out of Scope

- Gear & Item Database epic: the rod and line ladders (the item-naming check runs on its data)

---

## Files

- src/casting_tangle/casting_tangle.gd
- data/tuning/casting_tangle.json
- tests/unit/casting_tangle/casting_tangle_knobs_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/casting_tangle/casting_tangle_knobs_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-002-knob-schema.md`
- Unlocks: None
