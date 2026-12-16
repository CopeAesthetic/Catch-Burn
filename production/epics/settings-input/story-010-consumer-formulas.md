# Story 010: Consumer formulas: UI scale, tangle assist, volume

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (Formulas 5, 6 and 7; rule 8 UI scale default)
**Requirement**: `TR-settings-input-???` — no registered TR covers Formulas 5–7; they are this GDD's pure functions that other systems call (HUD and menus, Casting & Tangle, Audio).
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File (with ADR-0004 for the knobs)
**ADR Decision Summary**: Settings & Input hands values to their owners, which read them through `value(setting)`; the formulas it owns are pure functions with ranges in code and values in `data/tuning/settings_input.json`.
**ADR Version**: 2026-12-14 (ADR-0005); 2026-12-14 (ADR-0004)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; these are pure functions (LOW)
**Engine Notes**: Detecting a Steam Deck for the first-run UI scale is not in the engine reference (GDD Open Question 1 touches Deck detection); keep the check behind one function so tests can inject it.

**Control Manifest Rules (this layer)**:
- Required: Each system declares `knob_schema()`; values live in `data/tuning/<system>.json`.
- Forbidden: Never write a gameplay value in code.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md`, scoped to this story:*

- [ ] **AC-37:** a 1280×800 window at UI scale 1.25 draws a 32 px element at 40 px; 1920×1080 at 1.0 draws it at 48 px; 1280×720 at 1.5 draws an 853 × 480 px panel at 1279.5 × 720 px and it fits; 2560×1080 and 960×540 at 1.5 each fit the same panel inside the window.
- [ ] **AC-17:** with `assist_mash_rate` = 5, `assist_presses(time_held_s)` returns 0, 0, 1 and 15 for 0, 0.19, 0.21 and 3.0.
- [ ] **AC-38:** with `volume_curve` = 2.0, sliders at 100, 80, 50, 10 and 0 give 0 dB, −3.88 dB, −12.04 dB, −40.0 dB (each ± 0.05) and muted.
- [ ] **AC-15:** with no settings file, UI scale defaults to 125% on a Steam Deck and 100% on a desktop.

---

## Implementation Notes

*Derived from GDD Formulas 5–7:*

- Pure static functions in `input_formulas.gd`; take every knob as a parameter so tests pass the AC values. Read the formulas' exact definitions from the GDD's Formula 5, 6 and 7 sections.
- This system owns `assist_mash_rate` and Formula 6; Casting & Tangle owns the hold timer, reset and running count (AC-45).
- The Deck check is one injectable predicate; at MVP the platforms are macOS and Windows, so desktop is the tested default.

---

## Out of Scope

- HUD & Catch Banner, menus: drawing at the scale (ADR-0011)
- Audio epic: applying the bus volume
- Casting & Tangle epic: AC-45

---

## Files

- src/settings_input/input_formulas.gd
- data/tuning/settings_input.json
- tests/unit/settings_input/settings_input_consumer_formulas_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/settings_input/settings_input_consumer_formulas_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-002-knob-schema.md`
- Unlocks: `production/epics/settings-input/story-011-setting-values.md`
