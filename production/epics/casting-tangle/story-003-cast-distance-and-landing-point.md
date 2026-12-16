# Story 003: Cast distance and the landing point

> **Epic**: Casting & Tangle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/casting-tangle.md` (rule 4, Formulas 2, 3)
**Requirement**: `TR-casting-tangle-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File (with ADR-0006 for `aim_origin` and `aim_direction`)
**ADR Decision Summary**: The cast reads the aim from Player Controller's two sway-free queries `aim_origin(player)` and `aim_direction(player)` (ADR-0006 D6: never any sway, bob or roll); gear values resolve through `GearDB.resolve(stat_key, base, loadout)`. Settings values (such as Cast charge) are read through `value()`.
**ADR Version**: 2026-12-14 (ADR-0005); 2026-12-16 (ADR-0006)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used (`Vector3`, `Vector2`) are LOW
**Engine Notes**: Work in `Vector2` on the water plane; keep the distance in meters; never read the body's `velocity`.

**Control Manifest Rules (this layer)**:
- Required: `aim_origin`/`aim_direction` never include sway, bob or roll; gameplay values come from data via `knobs`.
- Forbidden: Never hardcode `cast_base_max_m`, `cast_min_m` or the cap.
- Guardrail: ≤ 0.05 ms with four lines (story 013).

---

## Acceptance Criteria

*From GDD `design/gdd/casting-tangle.md`, scoped to this story:*

- [ ] **AC-8:** with an eye at (10, 20) and an `aim_ray` whose horizontal part is (0.36, −0.48), tilted down 30°, a cast of 14 m lands at `L` (18.4, 8.8); with the view level at the same heading `L` is the same; with `head_yaw` 90° the cast goes along the camera direction, not the bow.
- [ ] **AC-9:** with a throw at time 0, `aim_ray` turning 90° during the flight leaves the landing point unchanged.
- [ ] **AC-27:** with `R` 23, `c` 0, 0.5 and 1 give `d` 5.0, 14.0 and 23.0 m; the Baitcaster (`R` 28.75) gives 5.0, 16.875 and 28.75 m; a +50% modifier with the cap at +0.30 gives `R` 29.9.

---

## Implementation Notes

*Derived from GDD rule 4 and Formulas 2–3:*

- The point is fixed at release from the horizontal part of `aim_direction` on the water plane at distance `d`, measured from the eye: looking up or down never changes the distance.
- `R = cast_base_max_m * (1 + min(modifier, cast_distance_cap))`; `d` rises from `cast_min_m` (5.0 m) to `R` with `c` (Formula 2).
- Compute the point once at release and store it on the line; the flight never re-reads the aim.

---

## Out of Scope

- Story 004: flight time and the water test
- Story 012: the load checks on the knobs

---

## Files

- src/casting_tangle/casting_tangle.gd
- src/casting_tangle/cast_math.gd
- tests/unit/casting_tangle/casting_tangle_distance_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/casting_tangle/casting_tangle_distance_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/casting-tangle/story-002-charge-and-release.md`; the Player Controller epic for `aim_origin`/`aim_direction` (stories not yet created: use a fake)
- Unlocks: `story-004-flight-and-water-test.md` (in `production/epics/casting-tangle/`)
