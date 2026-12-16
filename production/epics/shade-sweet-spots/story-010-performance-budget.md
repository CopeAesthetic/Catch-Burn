# Story 010: Performance budget with 128 casters

> **Epic**: Shade Sweet Spots
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/shade-sweet-spots.md` (AC-14; rule 3)
**Requirement**: `TR-shade-sweet-spots-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline (the wedge handoff is part of the frame budget); no ADR covers the module's own budget, which `architecture.md` sends to this story as an acceptance criterion
**ADR Decision Summary**: The wedge handoff is the raw quads each frame with no per-frame union or clip, so the module's cost is a few dozen floating-point operations per caster. The budget is measured against the 16.67 ms frame.
**ADR Version**: 2026-11-30

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (rendering; see ADR-0001)
**Engine Notes**: The GDD's AC-14 names a Steam Deck; the platform decision (2026-12-14) makes the target min-spec Mac and Windows hardware, so run the same budget there and record the machine. A Steam Deck figure waits for that hardware.

**Control Manifest Rules (this layer)**:
- Required: Measure on min-spec hardware; performance tests state a threshold and fail if exceeded.
- Forbidden: Never add a per-frame polygon union or clip to meet the budget.
- Guardrail: ≤ 0.2 ms added to the frame with 128 casters and 100 tests a frame.

---

## Acceptance Criteria

*From GDD `design/gdd/shade-sweet-spots.md`, scoped to this story:*

- [ ] **AC-14:** with a pond of `max_casters` (128) casters, computing shapes every frame and running 100 `in_shade` tests in one frame adds no more than 0.2 ms to the frame, as the mean and the worst of 600 profiled frames on min-spec hardware (the machine recorded), with no per-frame polygon union or clip.

---

## Implementation Notes

- A fixture pond of 128 generated casters; the test fails if the mean or the worst exceeds the threshold.
- Run it again after stories 008 and 009 land, since the handoff cost joins it.

---

## Out of Scope

- The 2 s versus 5 s bite difference (Bite Timing)

---

## Files

- tests/unit/shade/shade_performance_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/shade/shade_performance_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/shade-sweet-spots/story-002-shade-test-and-water.md`, `story-008-wedge-quad-handoff.md`
- Unlocks: None
