# Story 010: The quit queue

> **Epic**: Save/Load (Repack)
> **Status**: Blocked — BLOCKED: ADR-0012 (save files) and ADR-0013 (loading) are not written. The queue's rules depend on when a file is written and when a scene load runs. Write and accept both ADRs, then add them to this story's ADR fields.
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/save-load.md` (rule 6; States table)
**Requirement**: `TR-save-load-003` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0012 and ADR-0013 (not written), with ADR-0007 for `transition_finished`
**ADR Decision Summary**: ADR-0007: Scene Flow announces `transition_finished` when a transition returns to Idle and `load_started`/`load_finished` for load kinds (ADR-0013). A quit during the overnight or a Travel is queued and runs after it; during Repack, Start before its first save, and back to the menu it exits at once; an aborted overnight's queued quit exits without saving.
**ADR Version**: 2026-12-16 (ADR-0007); ADR-0012, ADR-0013 unversioned (not written)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW for the logic; loading is NOT SOURCEABLE
**Engine Notes**: None until the ADRs.

**Control Manifest Rules (this layer)**:
- Required: Quit-time work lives in `teardown()`, called only by `Main.shutdown()`.
- Forbidden: Never put quit-time work in `_exit_tree`.
- Guardrail: `quit_wait_cap_s` 10 s.

---

## Acceptance Criteria

*From GDD `design/gdd/save-load.md`, scoped to this story:*

- [ ] **AC-8:** a quit during the overnight (before or after the wake-up save starts) gives exactly one save and an exit with no fade up; during an aborted overnight, no file is written; during a Travel load, the quit runs after `transition_finished`, saving the destination; a load that never finishes exits at `quit_wait_cap_s` with nothing written; at the main menu or a slot still Loading it exits at once.
- [ ] **AC-26:** a Turn & Burn during a running save joins it (one write in total); a quit during a save lets it finish, then exits; a quit while "Couldn't save" is up counts as Quit without saving.
- [ ] **AC-33:** a quit during a Repack load exits at once with the slot and backup unchanged; during New Sesh's first-save write, the write finishes then the game exits; a failed first save with a quit waiting exits with no notice and nothing written.

---

## Implementation Notes

- Day, Night & Sleep story 014 and Scene Flow stories 015–017 test the same rules from their side; keep the fakes shared.
- GDD Open Question 12 of Scene Flow (a Travel's quit against `quit_wait_cap_s`) must be settled before the Travel case.

---

## Out of Scope

- Pond & Area Travel: real Travel loads

---

## Files

- src/save/save_load.gd
- tests/unit/save_load/save_load_quit_queue_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/save_load/save_load_quit_queue_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: ADR-0012, ADR-0013 (not written); `production/epics/save-load/story-009-save-moments.md`
- Unlocks: None
