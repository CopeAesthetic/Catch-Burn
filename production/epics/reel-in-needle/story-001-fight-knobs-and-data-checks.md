# Story 001: Fight knobs and data checks

> **Epic**: Reel-in Needle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/reel-in-needle.md` (Tuning Knobs; Formulas 1–3)
**Requirement**: `TR-reel-in-needle-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Each system with knobs declares a knob schema in its own code (name, type, safe range from its GDD's Tuning Knobs table, failure policy) and reads `res://data/tuning/<system>.json` at its build step. A value outside its range is refused at load with a report naming the knob. Tuning files hold knobs only.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Tuning values come from `data/tuning/<system>.json` via `knobs` in `setup()`.
- Forbidden: No gameplay value hardcoded in GDScript.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/reel-in-needle.md`, scoped to this story:*

- [ ] **AC-17:** each of these fixtures, with that one fault, fails at load and names the knob: (a) any knob outside its Tuning Knobs range (e.g. `stop_pause_s` 1.5); (b) a `speed_base` that falls as rarity rises; (c) a `green_base`, `blue_base` or `pulls_base` that moves the easy way as rarity rises; (d) a `blue_base` not below its rarity's `green_base`; (e) `pulls_blue` not above `pulls_green`; (f) a `pulls_miss` above `pulls_start`; (g) a `pulls_needed` (any class, trophy or not) not above `pulls_start`; (h) widest geared zones with `green + 2 × blue + 2 × zone_gap + 2 × edge_margin` ≥ 1; (i) a rarity whose best-geared green window, using the loaded per-key limits, is not below the no-gear green window two rarities lower.
- [ ] **AC-17:** the shipped data loads.

---

## Implementation Notes

- Declare the schema in `reel_in_needle.gd`; the cross-knob checks (b)–(i) run after the per-knob range pass. Each check is its own function so each fixture trips exactly one.
- The shipped file is `data/tuning/reel_in_needle.json`. Starting values are the GDD's Tuning Knobs table (`yak_speed_mult` 1.25 is a knob; no ADR names the factor).
- Per-key Gear limits (`needle_speed` floor, zone caps, `flat_max`) are read from Gear's loaded data for checks (h) and (i); use a fake in the unit test.

---

## Out of Scope

- Story 003: using the knobs to set up a fight
- The fight itself (stories 002 onward)

---

## Files

- src/reel_in_needle/reel_in_needle.gd
- src/reel_in_needle/reel_knob_schema.gd
- data/tuning/reel_in_needle.json
- tests/unit/reel_in_needle/reel_in_needle_knob_check_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/reel_in_needle/reel_in_needle_knob_check_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-002-knob-schema.md` (the shared knob-schema pattern)
- Unlocks: every other story in this epic
