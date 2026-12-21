# Story 021: Main wiring: step 3 action check, step 4 build, teardown

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md`
**Requirement**: `TR-settings-input-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0005)
**ADR Decision Summary**: `Main` checks `data/input/actions.json` with `SettingsInput.check_actions` in the step 3 data pass, then builds Settings & Input at step 4 (after the data pass: it needs its knobs), passing `session`, `events`, the checked actions, its knobs and the settings path. Its `teardown()` is the quit-request save.
**ADR Version**: 2026-12-14 (ADR-0002); 2026-12-14 (ADR-0005)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Settings & Input is a `Node` (it needs `_input`), so it is added as a child after `setup`.

**Control Manifest Rules (this layer)**:
- Required: Build order step 4 is SettingsInput; `setup` before `add_child`; modules that apply a setting read `value()` in their own `setup()` because Settings & Input is built before them.
- Forbidden: Never construct a module anywhere but `Main`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From ADR-0002 Decision 1 and ADR-0005 Decision 2 and Key Interfaces, scoped to this story:*

- [ ] `Main.build()` runs `SettingsInput.check_actions` in the step 3 data pass; a malformed `actions.json` stops the build after step 3 with a `DataReport` naming it.
- [ ] `Main` builds `SettingsInput` at step 4 with `setup(session, events, actions, knobs, settings_path)`, then adds it as a child; a stub module built later reads `value(&"master_volume")` in its own `setup()` and gets the loaded value.
- [ ] `Main.shutdown()` calls `SettingsInput.teardown()` once, in reverse build order.

---

## Implementation Notes

- Uses Session & Composition's build list (its story 005) and shutdown (its story 007), and the ADR-0004 data pass.
- `settings_path` is `user://settings.json` in the game and a temp path in tests.

---

## Out of Scope

- Session & Composition story 009: the full MVP build order

---

## Files

- src/main/main.gd
- tests/integration/settings_input/settings_input_main_wiring_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/settings_input/settings_input_main_wiring_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-001-action-table-and-inputmap.md`, `story-014-settings-file-write.md`; `production/epics/session-composition/story-005-main-composition-root.md`, `story-007-main-shutdown-teardown.md`; `production/epics/event-hub/story-006-main-builds-event-hub.md`; `production/epics/fish-database-spawn-tables/story-003-main-data-pass.md`
- Unlocks: `production/epics/session-composition/story-009-mvp-build-order-and-boot-tail.md`
