# Story 004: Flight and the once-per-cast water test

> **Epic**: Casting & Tangle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/casting-tangle.md` (rules 5, 6)
**Requirement**: `TR-casting-tangle-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `is_water(point)` is a side-effect-free query on Shade Sweet Spots (built before Casting); the line events `line_landed(player, point)` and `line_tangled(player)` go through the hub's wrappers with plain values only. ADR-0003 routes `is_water` but does not state once-per-cast or determinism: this story fixes both as rules.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Flight time runs on `Session.game_dt(delta, player)`; the solo pause freezes it.

**Control Manifest Rules (this layer)**:
- Required: Queries on earlier modules are direct calls; events through `announce_*`.
- Forbidden: Never copy the water outline; never call `is_water` per frame.
- Guardrail: the water test runs once per cast (story 013 measures it).

---

## Acceptance Criteria

*From GDD `design/gdd/casting-tangle.md`, scoped to this story:*

- [ ] **AC-10:** a throw of 5 m and another of 23 m are both Flying at 0.69 s and land at 0.7 s; the solo pause does not advance the flight; `fish` pressed 3 times during the flight leaves the landed line Waiting (not reeled in) or, if tangled, with 0 counted presses.
- [ ] **AC-11:** with a fake `is_water` returning true, the flight ending leaves the line Waiting and raises exactly one `line_landed(player, point)`; returning false leaves it Tangled with exactly one `line_tangled`; a point outside every outline, or a scene with none, is Tangled and a debug build logs the point.

---

## Implementation Notes

*Derived from GDD rules 5–6:*

- Flight lasts `cast_flight_s` (0.7 s) of game time whatever the distance and passes over everything; presses during it are ignored, not buffered.
- At flight end call `is_water(point)` exactly once and keep the answer: the outcome is a function of the point only. There is no shore forgiveness.

---

## Out of Scope

- Story 005: the real `is_water` and the pond fixture
- Story 006: the tangle's mash

---

## Files

- src/casting_tangle/casting_tangle.gd
- tests/unit/casting_tangle/casting_tangle_flight_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/casting_tangle/casting_tangle_flight_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/casting-tangle/story-002-charge-and-release.md`, `story-003-cast-distance-and-landing-point.md`; `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`
- Unlocks: `story-005-water-test-against-shade.md`, `story-006-tangle-press-count.md`, `story-009-reel-in-and-busy.md` (in `production/epics/casting-tangle/`)
