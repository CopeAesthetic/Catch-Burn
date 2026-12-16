# Story 001: Weight text, FISH ON and hook-set formulas, config load check

> **Epic**: HUD & Catch Banner
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hud-catch-banner.md` (Formulas 1, 3; tuning knobs)
**Requirement**: `TR-hud-catch-banner-001` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Modules publish events and values on the Event Hub; presentation modules read them and own no gameplay value. The HUD's formatters and timers are pure functions of those inputs, so they are unit-testable with no scene.
**ADR Version**: 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the pure functions are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: The HUD reads `value(setting)` once in `setup()` and again on `setting_changed`.
- Required: Gameplay values are data-driven (HUD config); a bad value is refused at load, naming it.
- Guardrail: ≤ 0.5 ms CPU per frame (story 013).

---

## Acceptance Criteria

*From GDD `design/gdd/hud-catch-banner.md`, scoped to this story:*

- [ ] **AC-16:** weights 0.01, 0.07, 0.5, 0.66, 0.97, 1.0, 2.44 and 15.0 lb give "< 1 oz", "1 oz", "8 oz", "11 oz", "1.0 lb", "1.0 lb", "2.4 lb" and "15.0 lb".
- [ ] **AC-17:** at `fish_on_chevrons` 5, pulls 0 of 2 gives t 0, red `#D8342B`, no chevron lit; 3 of 5 gives t 0.6 and 3 lit; 2 of 2 gives t 1, green `#8CF25A`, 5 lit; a 1.5 s window gives the hook-set bar 1.0 at 1.5 s left, 0.667 at 1.0 s, 0 at 0; `pulls` 7 of 5 lights 5 of 5 with t 1 and `pulls` −1 lights 0 with t 0.
- [ ] **AC-18:** a config with `banner_hold_s` 1.9 or 8.1, `message_queue_max` 5, `fish_on_chevrons` 2, `banner_max_width_frac` 0.5, `fade_s` 0, or `info_hold_s` 1 with `fade_s` 1 is refused naming the value; the defaults load.

---

## Implementation Notes

- Pure helpers in `hud_formulas.gd` and `hud_config.gd`; no scene or node.
- Values come from the string table and tuning data, never hardcoded.

---

## Out of Scope

- Story 009: where the elements are drawn

---

## Files

- src/hud/hud_formulas.gd
- src/hud/hud_config.gd
- tests/unit/hud/hud_formulas_test.gd
- tests/unit/hud/hud_config_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/hud/hud_formulas_test.gd` and `tests/unit/hud/hud_config_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `story-002`, `story-004`, `story-008`
