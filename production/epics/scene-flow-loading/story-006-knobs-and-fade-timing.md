# Story 006: Scene Flow knobs and fade-kind timing

> **Epic**: Scene Flow & Loading
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/scene-flow-loading.md` (Formula 1, Tuning Knobs, load checks)
**Requirement**: `TR-scene-flow-loading-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format (with ADR-0007 point 3)
**ADR Decision Summary**: Scene Flow's six knobs (`cover_fade_s`, `pushoff_s`, `climbout_s`, `skip_hold_s`, `load_min_s`, `hold_cap_s`) live in `res://data/tuning/scene_flow.json`, declared by `SceneFlow.knob_schema()` with ranges in code, and are read only through `DataReader` at build step 3.
**ADR Version**: 2026-12-14 (ADR-0004); 2026-12-16 (ADR-0007)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: Every JSON number parses as `float`.

**Control Manifest Rules (this layer)**:
- Required: Each system declares `knob_schema()`. All tuning is JSON under `res://data/tuning/`, read only through `DataReader` at build step 3.
- Forbidden: Never write a gameplay value in code. Never open a file under `res://data/` outside `DataReader`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/scene-flow-loading.md`, scoped to this story:*

- [ ] **AC-18 (range fallback):** `skip_hold_s` 1.2, `load_min_s` 6.0 or `hold_cap_s` 10, one at a time, each falls back to its default while the others load unchanged, and the data check names it; the in-range extremes `skip_hold_s` 1.0, `pushoff_s` 2.0, `load_min_s` 5.0 and `hold_cap_s` 20 load unchanged.
- [ ] **AC-16 (fade kinds):** a non-load kind with `owner_s` 0 takes 0.8 s (± 1 frame) with at least one fully black frame before Reveal; at `cover_fade_s` 0.1 and `owner_s` 0 it takes 0.2 s.

---

## Implementation Notes

- The GDD's policy is "out of range falls back to the default" for each knob. Check that `DataReader` offers a per-knob default fallback; if its policies are only `refuse` and `CLAMP`, raise it at `/story-readiness` (ADR-0004 owns the policy list).
- AC-16's cutscene and Repack totals are stories 012 and 016; AC-18's skip and Repack behaviour checks go with those stories.

---

## Out of Scope

- Story 012: cutscene totals (4.8 s, 3.3 s, 1.6 s)
- Story 016: Repack totals

---

## Files

- src/scene_flow/scene_flow.gd
- data/tuning/scene_flow.json
- tests/unit/scene_flow/scene_flow_knobs_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/scene_flow/scene_flow_knobs_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/scene-flow-loading/story-002-transition-phases.md`; `production/epics/fish-database-spawn-tables/story-001-data-reader-and-report.md`, `story-002-knob-schema.md`
- Unlocks: None
