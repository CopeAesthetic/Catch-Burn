# Story 002: KnobSchema: refuse, fallback and clamp

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (data rule 8; owner decision 2026-11-16: refuse, not clamp)
**Requirement**: `TR-fish-database-spawn-tables-001` (this story builds ADR-0004's shared knob schema, used by every system with knobs)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Each system declares `static func knob_schema() -> KnobSchema` with name, type, the GDD's safe range, and a failure policy. Knobs are a float or int with a range, a bool, or a closed list of choices (`enum_knob`, read as `StringName`). Values live only in `res://data/tuning/<system>.json`. Policy `REFUSE` (default): out of range or missing fails the load. `FALLBACK`, only where a GDD says so: the bad value is reported and the knob takes the declared start value. `CLAMP`, only for the settings file: a number is clamped, a missing or mistyped value or a choice not in the list takes its start value; each repair is reported; it never fails.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version); APIs LOW
**Engine Notes**: Every JSON number is a `float`; an `int` knob must be checked integral before conversion.

**Control Manifest Rules (this layer)**:
- Required: Each system declares `knob_schema()`; `Main` checks every tuning file at step 3 and passes each system its own knobs in `setup()`.
- Forbidden: Never write a gameplay value in code. Never let data widen a range. Never use `CLAMP` under `res://data/`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From ADR-0004 Decision 5 and Validation Criteria, scoped to this story:*

- [ ] A `REFUSE` schema with `float_knob(&"junk_chance", 0.0, 0.8)` accepts 0.4, and refuses 1.0 or a missing value with the file, knob and range named; an `int_knob` holding `3.5` is refused as not integral.
- [ ] A `FALLBACK` schema reports an out-of-range value and returns the declared `start` value; the other knobs load unchanged.
- [ ] A `CLAMP` schema clamps an out-of-range number to its range, gives a mistyped bool, a missing value and an unknown `enum_knob` choice their start values, reports each repair, and never makes `ok()` false.
- [ ] An unknown key in a tuning file is reported (a typo never silently keeps the default).

---

## Implementation Notes

- Fluent builder (`float_knob(...).start(...)`) returns the schema, as in ADR-0004's interface.
- Whether an unknown key fails a `REFUSE` load or only warns isn't stated in ADR-0004; the AC reports it. Settle the severity at `/story-readiness`.
- Scene Flow's six knobs use `FALLBACK` (its GDD's AC-18); Settings & Input's settings file uses `CLAMP`.

---

## Out of Scope

- Story 003: `Main` running every schema at step 3
- Story 007: Fish DB's own knobs

---

## Files

- src/content/knob_schema.gd
- tests/unit/content/content_knob_schema_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/content/content_knob_schema_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-001-data-reader-and-report.md`
- Unlocks: `story-003-main-data-pass.md`, `story-007-fish-db-knobs-and-tier-weights.md` (in `production/epics/fish-database-spawn-tables/`); every system's knob story (e.g. `production/epics/scene-flow-loading/story-006-knobs-and-fade-timing.md`, `production/epics/day-night-sleep/story-001-clock-advance.md`, `production/epics/settings-input/story-011-setting-values.md`)
