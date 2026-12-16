# Story 011: Setting values, defaults and setting_changed

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (rule 8 settings table)
**Requirement**: `TR-settings-input-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File (with ADR-0003 for `setting_changed`)
**ADR Decision Summary**: Settings & Input hands each setting to its owners as a value: each owner reads `value(setting)` once in its own `setup()` (pull by query; Settings & Input is built at step 4, before every owner), and each value applied later announces `setting_changed(setting)`, on which owners re-read it, never by polling.
**ADR Version**: 2026-12-14 (ADR-0005); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: `value()` returns `Variant`; owners convert to their type. Enum-like settings are `StringName` from a closed list.

**Control Manifest Rules (this layer)**:
- Required: A module applying a setting reads `value(setting)` in `setup()` and again on `setting_changed`; it never polls.
- Forbidden: Never pass a `Node` or `Callable` in a signal.
- Guardrail: Settings & Input ≤ 0.1 ms per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md` and ADR-0005, scoped to this story:*

- [ ] With no settings file, `value(setting)` returns rule 8's default for every row (for example Master 100, Ambient 80, Music 60, Field of view 75, Stick deadzone 0.15, Cast charge `&"hold"`, Tangle `&"mash"`, Subtitle size `&"medium"`).
- [ ] Setting a value inside its range applies it at once and announces `setting_changed(setting)` once; a value outside rule 8's range is clamped to it.
- [ ] **AC-47 (logic part):** with Vibration off, a fake rumble requester that checks `value(&"vibration")` vibrates no pad.

---

## Implementation Notes

*Derived from ADR-0005 Decision 9:*

- One closed table of rule 8 rows in code (id, type, range or choice list, default), not data: the ranges are GDD design rules. Display mode and window size are story 020's.
- The settings file (stories 012–014) overlays this table; this story works with no file.
- AC-47's real check comes with the first system that rumbles.

---

## Out of Scope

- Stories 012–014: reading and writing the file
- Story 020: Graphics values that apply through `DisplayServer`
- Owner epics (Audio, Retro Rendering, Player Controller, HUD): applying their values

---

## Files

- src/settings_input/settings_values.gd
- src/settings_input/settings_input.gd
- tests/unit/settings_input/settings_input_values_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/settings_input/settings_input_values_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-010-consumer-formulas.md`; `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`
- Unlocks: `story-004-look-formulas.md`, `story-007-context-exit-cancels-holds.md`, `story-012-settings-file-load.md` (all in `production/epics/settings-input/`)
