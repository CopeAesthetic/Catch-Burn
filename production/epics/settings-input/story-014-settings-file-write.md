# Story 014: Settings file write and quit-time save

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (rule 15; Edge Cases: If writing the file fails)
**Requirement**: `TR-settings-input-005`, `TR-settings-input-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File (with ADR-0002 for `teardown()`)
**ADR Decision Summary**: The file is written when Settings closes, on a forced exit and on a quit request while Settings is open, to `settings.json.tmp` and then renamed over the old file, so a crash leaves a whole file. A display change awaiting confirmation is never written. The quit-request save runs in Settings & Input's `teardown()`, which only `Main.shutdown()` calls.
**ADR Version**: 2026-12-14 (ADR-0005); 2026-12-14 (ADR-0002)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; `FileAccess.store_*` return `bool` since 4.4
**Engine Notes**: Whether Windows renames over an existing file atomically is NOT SOURCEABLE locally; the tmp-read fallback on load (story 012) covers a crash between the two steps. Check `DirAccess.rename` on macOS here and note Windows as owed.

**Control Manifest Rules (this layer)**:
- Required: Write `settings.json.tmp`, then rename; never write an unconfirmed display change.
- Forbidden: Never put quit-time work in `_exit_tree` or a module's own close-request notification; it lives in `teardown()`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md` and ADR-0005 Validation Criteria, scoped to this story:*

- [ ] The file round-trips through tmp + rename: changed values and bindings written and read back give the same settings, with the old file replaced only after the tmp is complete.
- [ ] **AC-48:** with a settings folder that cannot be written, changing Settings and closing it twice keeps both changes in effect for the session, and "Couldn't save settings" is raised exactly once.
- [ ] **AC-51:** with Settings open and Master changed to 40, a quit request (`Main.shutdown()` → `teardown()`) writes the file, and the next load starts with Master at 40.
- [ ] **AC-25 (persistence part):** changed volumes, sensitivity and one rebind survive a restart (a fresh `SettingsInput` reading the same file). *The "a different save is loaded" half waits on Save/Load.*

---

## Implementation Notes

*Derived from ADR-0005 Decision 9 and GDD rule 15:*

- `save()` writes tmp then renames. Unknown keys kept from load (story 012) are written back unchanged.
- The pending display mode and window size (story 020) are excluded: the file holds the last confirmed values.
- Tests write to a temp folder via `settings_path`, never the real `user://`; the unwritable case uses a path that cannot be created.
- The "Couldn't save settings" message is raised as a one-time flag the UI reads; its look is the screens' (story 023).

---

## Out of Scope

- Story 019: the forced-exit write (step 5 of rule 20)
- Save/Load epic: proving a save load never changes settings (AC-25 second half)

---

## Files

- src/settings_input/settings_file.gd
- src/settings_input/settings_input.gd
- tests/integration/settings_input/settings_input_file_write_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/settings_input/settings_input_file_write_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-012-settings-file-load.md`; `production/epics/session-composition/story-007-main-shutdown-teardown.md`
- Unlocks: `production/epics/settings-input/story-019-forced-exits.md`, `story-020-display-settings-and-countdown.md`
