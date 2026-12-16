# Story 012: Main wiring: step 6, tick, registrations

> **Epic**: Day, Night & Sleep
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/day-night-sleep.md`
**Requirement**: `TR-day-night-sleep-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: `Main` builds Day, Night & Sleep at step 6 (after SaveRegistry, before RetroFrame and Scene Flow), passing only earlier modules (`session`, `events`, `settings_input`, `save`) and its knobs; ticks it from `Main._process`. Later modules reach it by registration: Scene Flow's `register_transitions`, Player Controller's wake placer and bed handlers, Bite Timing's and Casting's catch reporters, the overnight step handlers. `Services` gains `day` for scene props (ADR-0007).
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Build order step 6 is DayNightSleep; `setup` before `add_child`. Direct calls go only to modules built earlier.
- Forbidden: Never let two modules hold references to each other.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From ADR-0002 Decisions 1 and 7, ADR-0003 Decision 2 and ADR-0007 point 4, scoped to this story:*

- [ ] `Main` builds Day, Night & Sleep at step 6 with only earlier modules in `setup`, adds it as a child, and `Main._process` ticks it in build order; it implements no `_process` of its own.
- [ ] A stub module built later registers a catch reporter, a wake placer and an overnight step in its own `setup`, and each is called at the right point of a test overnight.
- [ ] `Services` gains a typed `day` field that `Main` fills; the `day` save section is registered in this module's `setup`.

---

## Implementation Notes

- Uses Session & Composition's build list (its story 005) and tick driver (its story 006).
- The `day` field on `Services` was left for this epic by Session & Composition story 008.

---

## Out of Scope

- Session & Composition story 009: the full MVP build order

---

## Files

- src/main/main.gd
- src/session/services.gd
- tests/integration/day_night_sleep/day_night_sleep_main_wiring_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/day_night_sleep/day_night_sleep_main_wiring_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/day-night-sleep/story-001-clock-advance.md`, `story-009-day-save-section.md`; `production/epics/session-composition/story-006-main-tick-drivers.md`, `story-008-services-bundle-and-bind.md`; `production/epics/settings-input/story-021-main-wiring.md`
- Unlocks: `production/epics/session-composition/story-009-mvp-build-order-and-boot-tail.md`
