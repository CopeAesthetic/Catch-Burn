# Story 013: Frame cost with four lines

> **Epic**: Casting & Tangle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/casting-tangle.md` (AC-30)
**Requirement**: `TR-casting-tangle-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: `Main._process(delta)` calls each game-time module's `tick(delta)` in build order and each module asks `Session.game_dt` for its own scaled delta; a game-time module never implements `_process`. The budget itself has no ADR (a budget with no architectural content): it is this story's acceptance criterion.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Time many ticks with `Time.get_ticks_usec()` and assert on the maximum per frame.

**Control Manifest Rules (this layer)**:
- Required: Performance tests state thresholds and fail if exceeded. Min-spec is Mac M1 / GTX 1060-class.
- Forbidden: Never run the water test per frame.
- Guardrail: ≤ 0.05 ms per frame with four lines.

---

## Acceptance Criteria

*From GDD `design/gdd/casting-tangle.md`, scoped to this story:*

- [ ] **AC-30:** with four players each with a line, one in every active state, a frame at 60 fps on min-spec hardware (platform decision 2026-12-14) adds under 0.05 ms from this system and the water test runs once per cast, never per frame.

---

## Implementation Notes

- The GDD names the Steam Deck-class target; the platform decision puts Mac and Windows first and moves the Deck run to the Linux/Deck milestone. Measure on min-spec Mac M1 / GTX 1060-class now; the Deck-class run is out of scope until that milestone.
- Count `is_water` calls on a fake: exactly one per cast.
- Record the measured numbers in `production/qa/evidence/casting-frame-cost.md`.

---

## Out of Scope

- Steam Deck-class measurement (deferred with the platform)

---

## Files

- tests/unit/casting_tangle/casting_tangle_performance_test.gd
- production/qa/evidence/casting-frame-cost.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/casting_tangle/casting_tangle_performance_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/casting-tangle/story-004-flight-and-water-test.md`, `story-006-tangle-press-count.md`
- Unlocks: None
