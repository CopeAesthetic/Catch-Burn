# Story 012: Wait averages with the real Shade and clock

> **Epic**: Bite Timing
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/bite-timing.md` (rules 2, 13; Formulas 1, 2)
**Requirement**: `TR-bite-timing-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: Waits draw from the session's `wait` stream with an injected fixed seed; Shade and Day, Night & Sleep publish `in_shade` and `is_night` as queries on earlier modules, so the test uses the real ones with a fake clock.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Shade Sweet Spots is drawn in the water shader (ADR-0001) but `in_shade` is a pure query; the test builds the wedge data directly.

**Control Manifest Rules (this layer)**:
- Required: Fixed seeds in tests; no real time.
- Forbidden: Never use a wall-clock or unseeded source in a test.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/bite-timing.md`, scoped to this story:*

- [ ] **AC-18:** with the real Shade and a fake clock at 10:00, a bobber in a wedge and one in open water, 1,000 fixed-seed waits average 2.0 ± 0.05 s and 5.0 ± 0.05 s; with `is_night`, open water averages 7.5 ± 0.05 s. *Pairs with Shade Sweet Spots AC-11 and Day, Night & Sleep AC-7.*

---

## Implementation Notes

- The Shade epic has no stories yet: build the check with a fake wedge and switch to the real Shade when it lands; this story stays Ready on that basis.

---

## Out of Scope

- Story 003: the formulas' table cases

---

## Files

- tests/integration/bite_timing/bite_timing_wait_averages_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/bite_timing/bite_timing_wait_averages_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/bite-timing/story-003-wait-formulas.md`; `production/epics/day-night-sleep/story-003-phases-and-published-values.md`
- Unlocks: None
