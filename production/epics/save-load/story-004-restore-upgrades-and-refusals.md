# Story 004: restore: upgrades, newer versions, missing and unknown sections

> **Epic**: Save/Load (Repack)
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/save-load.md` (rule 11)
**Requirement**: `TR-save-load-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership
**ADR Decision Summary**: `restore(data)` canonicalises `data`, converts saved versions with `int()` after the integral check, and refuses a `format` or section version newer than it knows ("This save is from a newer version of the game") before touching any module. For each registered section present it runs the upgrades from the saved version up, oldest first, then `from_plain`; every upgrade runs before any `from_plain`, so a failed upgrade (`null`) refuses the restore with no module touched. A registered section missing from the data gets `new_game`. Unregistered sections and absent records are kept exactly as read and written back unchanged. A `from_plain` that returns anything but `OK` makes `restore` return that error; the caller discards the session.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW
**Engine Notes**: Verified on 4.7.2: a runtime error inside a Callable makes `.call()` return `null` and the caller continues, so `null` is treated as failure. Still to check here (ADR-0008 Verification Required): the canonical write-back of kept records is byte-stable over two load–save cycles.

**Control Manifest Rules (this layer)**:
- Required: An upgrade step is pure. A section's version goes up whenever its plain shape changes, with an upgrade in the same change.
- Forbidden: Never let an upgrade read live module state. Never compare saves with raw `==`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD AC-15 (section parts) and ADR-0008 Validation Criteria, scoped to this story:*

- [ ] **Upgrades:** a fake section saved at v1 and registered at v3 runs its v1→v2 then v2→v3 steps once each, oldest first, then `from_plain`; the next snapshot holds v3.
- [ ] **Refusals:** a `format` 2 or a section at a version the game doesn't know is refused with "This save is from a newer version of the game" and no `from_plain` called; an upgrade returning `null` refuses the restore with no `from_plain` called; a `from_plain` returning an error makes `restore` return it.
- [ ] **Missing and unknown:** a registered section absent from the data gets its `new_game` and appears in the next snapshot; a section no system registers, and an absent record, are written back byte-identical over two load–save cycles (Verification item, recorded).

---

## Implementation Notes

- The GDD's AC-15 parts about the file (game format version 1 → 2, a section that doesn't parse in a file passing its checksum, falling back to the backup) are story 011's.
- AC-16 (a retired item id loads inert and stays in the file) is Gear & Item Database's integration (its AC-32); this story's unknown-section test is the registry half.

---

## Out of Scope

- Story 011: backup fallback and Damaged slots
- Gear & Item Database epic: AC-16

---

## Files

- src/save/save_registry.gd
- tests/unit/save_registry/save_registry_restore_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/save_registry/save_registry_restore_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/save-load/story-003-new-game-snapshot-and-slots.md`
- Unlocks: `production/epics/save-load/story-011-atomic-write-backup-checksum.md`
