# Story 003: Fight numbers (Formulas 1 and 2)

> **Epic**: Reel-in Needle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/reel-in-needle.md` (Formula 1, Formula 2)
**Requirement**: `TR-reel-in-needle-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Gear stats come through Gear's `resolve` with the per-key limits applied there; this system's bases are tuning knobs from `data/tuning/reel_in_needle.json`. Gameplay numbers live in data, never in code.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Knob values come from data; formulas are pure static functions the tests drive directly.
- Forbidden: No gameplay value hardcoded in GDScript.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/reel-in-needle.md`, scoped to this story:*

- [ ] **AC-14:** with no gear, Common is speed 0.55, green 0.26, blue 0.07, spare 0, and Lost Legend speed 1.7, green 0.095, blue 0.035; `needle_speed` −0.40 (clamped −0.25) gives Epic 0.9; `green_zone` +0.5 (clamped +0.25) gives Common 0.325; `line_forgiveness` flats summing 3 (held at `flat_max` 2) give spare 2.
- [ ] **AC-15:** with no trophy, Rare needs 5 pulls; with a trophy, Epic 8 and Legendary 10; a Lost Legend with a trophy flag set by test data needs 10; a Legendary after 4 stops is at 1.7625 (1.45 × 1.05⁴), after 14 stops 2.8709, after 15 and 30 stops 2.9 (the 2× cap); `needle_ramp` 0 never changes the speed.

---

## Implementation Notes

- Write Formula 1 (fight setup) and Formula 2 (pulls needed and the speed-up) as pure static functions taking the resolved gear values and the class; story 002's fight calls them.
- Clamping happens at Gear; assert here that the clamped answers produce the listed numbers, including the clamp cases.
- Junk and YAK LOCKED variants are story 004.

---

## Out of Scope

- Story 004: junk, YAK LOCKED and out-of-range rarity
- Story 008: applying the speed-up after a stop

---

## Files

- src/reel_in_needle/fight_formulas.gd
- tests/unit/reel_in_needle/reel_in_needle_formulas_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/reel_in_needle/reel_in_needle_formulas_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/reel-in-needle/story-001-fight-knobs-and-data-checks.md`, `story-002-fight-start-and-fixed-setup.md`
- Unlocks: `story-004-yak-junk-and-edge-classes.md`, `story-008-speed-up-and-re-zone.md`
