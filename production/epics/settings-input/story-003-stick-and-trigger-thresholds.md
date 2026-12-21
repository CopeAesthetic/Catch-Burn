# Story 003: Stick response, trigger hysteresis and threshold checks

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (Formula 1, Formula 4)
**Requirement**: `TR-settings-input-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File (with ADR-0004 for the knob schema)
**ADR Decision Summary**: Settings & Input applies the GDD's thresholds itself: the trigger's `trigger_press` / `trigger_release`, the stick deadzone (Formula 1). An axis takes the stronger of its keyboard and stick inputs. Knob ranges sit in code in a `knob_schema()`; values come from `data/tuning/settings_input.json`, checked at step 3.
**ADR Version**: 2026-12-14 (ADR-0005); 2026-12-14 (ADR-0004)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (input changed in 4.5 SDL3, 4.6 dual focus, 4.7 device ids)
**Engine Notes**: The engine's per-action stick deadzone is set to 0 (story 001) so it never stacks with Formula 1; if it did, AC-32 would fail.

**Control Manifest Rules (this layer)**:
- Required: Each system declares `static func knob_schema() -> KnobSchema`; values live in `data/tuning/<system>.json`; `Main` passes the knobs in `setup()`.
- Forbidden: Never write a gameplay value in code; safe ranges and closed rule tables from a GDD may be. Never clamp, default or repair a failed content check.
- Guardrail: Settings & Input ≤ 0.1 ms per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md`, scoped to this story:*

- [ ] **AC-32:** with dz = 0.15 and γ = 1.5, raw stick lengths 0.15, 0.5, 1.0 and 1.2 give output lengths 0, 0.26 (± 0.01), 1.0 and 1.0; with dz = 0.40, length 1.0 gives 1.0.
- [ ] **AC-33:** with W and D held, `move` has length 1.0 (± 0.001); with W held and the left stick at length 0.3 to the side, `move` equals the keyboard vector.
- [ ] **AC-36:** with `trigger_press` = 0.5 and `trigger_release` = 0.3, the trigger at 0.49 does not press `fish`, at 0.5 presses it, at 0.31 keeps it held and at 0.29 releases it; a tuning file with `trigger_release` = 0.5 and `trigger_press` = 0.5 is refused, naming `trigger_release`.

---

## Implementation Notes

*Derived from ADR-0005 Decision 3 and GDD Formulas 1 and 4:*

- Formula 1 as a pure static function: `r = min(|v|, 1)`; 0 if `r ≤ dz`, else `((r − dz) / (1 − dz)) ^ γ × v/|v|`. Keyboard `move` is normalised to length 1; `move` takes the longer of the keyboard vector and the stick response.
- Knobs: `stick_curve_exponent` (1.0–3.0, default 1.5), `trigger_press` (0.3–0.8, default 0.5), `trigger_release` (0.1 to `trigger_press − 0.1`, default 0.3). The deadzone is a player setting (0.05–0.40, default 0.15), read through `value(&"stick_deadzone")` (story 011).
- The cross-field check (`trigger_release ≤ trigger_press − 0.1`) refuses the file, as ADR-0004 refuses bad content; story 008 adds the matching `ui_stick_release` check.
- Gameplay values go in `data/tuning/settings_input.json`, not in code.

---

## Out of Scope

- Story 004: look (Formulas 2–3)
- Story 008: stick-to-`ui_*` navigation thresholds

---

## Files

- src/settings_input/input_formulas.gd
- src/settings_input/settings_input.gd
- data/tuning/settings_input.json
- tests/unit/settings_input/settings_input_thresholds_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/settings_input/settings_input_thresholds_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-002-per-action-state.md`; `production/epics/fish-database-spawn-tables/story-002-knob-schema.md`
- Unlocks: `production/epics/settings-input/story-004-look-formulas.md`, `story-008-menu-navigation-pulses.md`
