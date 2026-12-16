# Story 007: Tangle Hold mode and the assist mash rate

> **Epic**: Casting & Tangle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/casting-tangle.md` (rule 7, Formula 5)
**Requirement**: `TR-casting-tangle-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: Accessibility modes (Tangle Hold mode, `assist_mash_rate`) reach this module through `SettingsInput.value(setting)`, read in `setup()` and again on `setting_changed`. Settings & Input owns the Formula 6 function that turns a held press into extra counted presses; this module keeps the hold timer and passes it in.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for input (4.5 SDL3, 4.6 dual focus, 4.7 device ids)
**Engine Notes**: The hold timer runs on game time; it resets when the hold is released, cancelled or the tangle ends.

**Control Manifest Rules (this layer)**:
- Required: Apply a setting by reading `value(setting)` in `setup()` and on `setting_changed`.
- Forbidden: Never poll a setting; never read `held` in a physics step through an edge.
- Guardrail: ≤ 0.05 ms with four lines (story 013).

---

## Acceptance Criteria

*From GDD `design/gdd/casting-tangle.md`, scoped to this story:*

- [ ] **AC-16:** in Tangle Hold mode with `assist_mash_rate` 5 and a tangle needing 15, one press held 2.85 s frees it; `fish` pressed 7 times a second with each press held under 0.2 s frees it on the 15th press; releasing a hold and pressing again counts that press as 1 with its timer at 0. *Answers Settings & Input AC-45.*
- [ ] **AC-17:** a Hold-mode tangle freed with `fish` still down is Idle after `line_recover_s` (0.4 s) with no charge started; releasing and pressing `fish` then starts a charge.

---

## Implementation Notes

- In Hold mode a press counts as in Mash mode plus the presses Settings & Input's Formula 6 adds while `fish` is held.
- The press that frees the line is consumed; a `fish` held through Recovering is not a new press.

---

## Out of Scope

- Story 006: Mash mode
- Settings & Input epic: Formula 6 itself (`production/epics/settings-input/story-010-consumer-formulas.md`)

---

## Files

- src/casting_tangle/casting_tangle.gd
- tests/unit/casting_tangle/casting_tangle_hold_mode_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/casting_tangle/casting_tangle_hold_mode_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/casting-tangle/story-006-tangle-press-count.md`; `production/epics/settings-input/story-010-consumer-formulas.md`
- Unlocks: None
