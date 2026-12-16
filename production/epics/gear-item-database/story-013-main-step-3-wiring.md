# Story 013: Main step 3 wiring: Gear loads after Fish DB

> **Epic**: Gear & Item Database
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/gear-item-database.md` (States and Transitions "Load order")
**Requirement**: `TR-gear-item-database-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format (with ADR-0002 for build order)
**ADR Decision Summary**: At build step 3 `Main` loads Fish DB, then Gear DB, then the strain catalogue, then every tuning file. If any fails, `Main.build()` stops after step 3 and returns the `DataReport`; no module past step 3 exists. `GearDB` is a `RefCounted` held by `Main` and injected, never added to the tree.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Only `Main` constructs a module and calls `setup`; build order is the load order.
- Forbidden: Never open a file under `res://data/` outside `DataReader` and build step 3.
- Guardrail: parse and check all content in a few milliseconds at boot.

---

## Acceptance Criteria

*From ADR-0004 Decision 3–4 and Validation Criteria, scoped to this story:*

- [ ] `Main.build()` with clean data reaches Fish DB Ready, then Gear DB Ready, and holds both for injection; Gear DB's `gear_db.json` knobs are validated at the same pass.
- [ ] `Main.build()` with a broken `gear.json` fixture stops after step 3 and returns a report naming the file, path and rule; no module past step 3 exists.
- [ ] With a broken Fish DB fixture, Gear DB stays Unloaded and the report does not hold a Gear tag error.

---

## Implementation Notes

- Fish DB and Main's data pass are built in `production/epics/fish-database-spawn-tables/story-003-main-data-pass.md`; this story adds Gear's slot to it.
- Inject the data root so the test points at `tests/fixtures/data/`.

---

## Out of Scope

- Strain catalogue: its own load
- Session & Composition story 009: the whole MVP build order

---

## Files

- src/main/main.gd
- tests/integration/gear_db/gear_db_main_data_pass_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/gear_db/gear_db_main_data_pass_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/gear-item-database/story-004-load-states-order-and-refused-calls.md`, `story-005-starter-data-and-renames.md`, `production/epics/fish-database-spawn-tables/story-003-main-data-pass.md`
- Unlocks: None
