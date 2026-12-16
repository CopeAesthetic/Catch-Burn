# Story 016: Main wiring: step 11, tick and registrations

> **Epic**: Casting & Tangle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/casting-tangle.md` (rules 1, 10, 12)
**Requirement**: `TR-casting-tangle-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0003)
**ADR Decision Summary**: `Main` builds Casting at step 11 after Hunger, passing only modules already built; `Main._process` calls its `tick(delta)` in build order. Casting registers a `catch_in_progress` reporter with Day, Night & Sleep in `setup` and connects its `overnight_started` listener there.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: `setup()` runs once (asserted). A game-time module never implements `_process`.

**Control Manifest Rules (this layer)**:
- Required: Listeners connect in `setup()` only; Casting registers its reporter in `setup`.
- Forbidden: Never hold a reference to Bite Timing (built after): it reaches Casting by calls, and Casting reaches it by events.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*Derived from ADR-0002 and ADR-0003 (the GDD has no acceptance criterion for build wiring); scoped to this story:*

- [ ] `setup()` is given only earlier modules (Session, EventHub, SettingsInput, Day, Night & Sleep, Player Controller, Shade, Hunger, Gear DB), asserts it runs once, and connects its listeners as bound methods in `setup` only.
- [ ] After the build, Casting's `catch_in_progress` reporter is registered with Day, Night & Sleep, and `Main` ticks it once per frame in build order after Hunger.
- [ ] Bite Timing's `bite_started` and `catch_ended` calls reach this module (a fake Bite Timing calls them through a reference `Main` hands Bite Timing, not the reverse).

---

## Implementation Notes

- Bite Timing is built after Casting and holds a reference to it; Casting never holds one to Bite Timing.
- `Main`'s build code is `production/epics/session-composition/story-009-mvp-build-order-and-boot-tail.md`.

---

## Out of Scope

- Session & Composition epic: `Main` itself

---

## Files

- src/casting_tangle/casting_tangle.gd
- tests/integration/casting_tangle/casting_tangle_main_wiring_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/casting_tangle/casting_tangle_main_wiring_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/casting-tangle/story-008-catch-reporter-midnight-and-context.md`, `story-010-kayak-hold-and-leaving-the-kayak.md`; `production/epics/session-composition/story-006-main-tick-drivers.md`
- Unlocks: None
