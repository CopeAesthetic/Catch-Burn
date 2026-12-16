# Story 004: Look: mouse and stick formulas, invert, swap sticks

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (Formulas 2 and 3; rule 8 Controls tab)
**Requirement**: `TR-settings-input-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: `axis(&"look")` and `axis(&"move")` return processed values: deadzone, curve, sensitivity, invert and swap applied by Settings & Input, so Player Controller only turns and moves by them.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (input changed in 4.5 SDL3, 4.6 dual focus, 4.7 device ids)
**Engine Notes**: Mouse motion is read from `InputEventMouseMotion.relative`, correct while the mouse is captured; motion is accumulated once per frame by default.

**Control Manifest Rules (this layer)**:
- Required: Settings & Input is the only code that reads devices. Tell devices apart by event class.
- Forbidden: Never write a gameplay value in code (`mouse_deg_per_count`, `stick_deg_per_s` are data).
- Guardrail: Settings & Input ≤ 0.1 ms per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md`, scoped to this story:*

- [ ] **AC-34:** with `mouse_deg_per_count` = 0.07, 100 units of horizontal mouse motion at sensitivity 1.0, 0.1 and 3.0 give yaw changes of 7.0°, 0.7° and 21.0°; 100 units vertical with Invert mouse Y on at 1.0 gives pitch −7.0°. **AC-13:** sensitivity set to 2.0 while Settings is open gives 14.0° for 100 units.
- [ ] **AC-35:** at full tilt with `stick_deg_per_s` = 150, Δt = 1/60 s at sensitivity 1.0 gives 2.5° of yaw; Δt = 0.5 s gives 15.0° (Δt capped at 0.1); Δt = 0.1 s at sensitivity 3.0 gives 45.0°.
- [ ] **AC-46:** with Swap sticks on, the right stick at full tilt and the left centred give `move` length 1.0 and `look` 0; with Invert stick Y on, `stick_deg_per_s` = 150 and sensitivity 1.0, the look stick fully up for 1/60 s gives 2.5° of pitch with the opposite sign to Invert off.

---

## Implementation Notes

*Derived from GDD Formulas 2–3 and ADR-0005 Decision 3:*

- Formulas 2 and 3 as pure static functions in `input_formulas.gd`, with Δt capped at 0.1 s in Formula 3 (Edge Cases: a hitch never swings more than 45° at full tilt, sensitivity 3.0, default rate).
- Sensitivity, invert and swap are player settings read through `value()` (story 011); `mouse_deg_per_count` and `stick_deg_per_s` are knobs in `data/tuning/settings_input.json` with their GDD ranges in `knob_schema()`.
- Formula 3 takes Δt from the caller; it must be game-time Δt from the module that ticks (Player Controller), so the solo pause stops the look.

---

## Out of Scope

- Player Controller epic: applying yaw and pitch to the camera
- Story 011: the setting values themselves

---

## Files

- src/settings_input/input_formulas.gd
- src/settings_input/settings_input.gd
- tests/unit/settings_input/settings_input_look_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/settings_input/settings_input_look_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-003-stick-and-trigger-thresholds.md`, `story-011-setting-values.md`
- Unlocks: None
