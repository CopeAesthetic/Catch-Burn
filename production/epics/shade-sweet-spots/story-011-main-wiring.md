# Story 011: Main wiring at step 10

> **Epic**: Shade Sweet Spots
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/shade-sweet-spots.md` (Interactions with Other Systems)
**Requirement**: `TR-shade-sweet-spots-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0007 for the pond scene)
**ADR Decision Summary**: `Main` is the only code that constructs a module or calls its `setup`, in build order; Core modules are built at step 10. Shade is told the pond's casters, `pond_north_deg` and water outline by the area when it loads (`area_ready`), and reads the clock, `is_night` and the sun through references given to `setup`.
**ADR Version**: 2026-12-14 (ADR-0002); 2026-12-16 (ADR-0007)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: `Main` calls `setup(...)` with exactly the references the module needs; `teardown()` on shutdown.
- Forbidden: Never call a module built later; never reach the world from `bind`.
- Guardrail: ≤ 0.2 ms with 128 casters and 100 tests a frame.

---

## Acceptance Criteria

*From ADR-0002 Decision 1 and ADR-0007 Decision 4, scoped to this story:*

- [ ] `Main.build()` constructs Shade at step 10 with its knobs (story 007), the Day, Night & Sleep clock and the sun source, and a loaded area's casters, `pond_north_deg` and water outline reach it on `area_ready` and are cleared when the area unloads.
- [ ] After `area_ready` on the greybox pond, `is_water` and `in_shade` answer from that pond's data; in the home scene (no pond) `in_shade` is false and `is_water` is false without an error.
- [ ] `Main.shutdown()` calls `teardown()` and leaves no orphan nodes.

---

## Implementation Notes

- Casters are markers in the pond scene (ADR-0007 point 3); read their transforms and `h`/`cw` exports after `add_child`.
- Pond switching replaces the data; no state carries over.

---

## Out of Scope

- Session & Composition story 009: the whole MVP order

---

## Files

- src/main/main.gd
- src/shade/shade_sweet_spots.gd
- tests/integration/shade/shade_main_wiring_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/shade/shade_main_wiring_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/shade-sweet-spots/story-007-config-knobs.md`, `story-002-shade-test-and-water.md`, `production/epics/session-composition/story-006-main-tick-drivers.md`
- Unlocks: `production/epics/session-composition/story-009-mvp-build-order-and-boot-tail.md`
