# Story 013: Main wiring: step 11, listeners and registrations

> **Epic**: Bite Timing
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/bite-timing.md` (rules 1, 6, 12)
**Requirement**: `TR-bite-timing-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0003)
**ADR Decision Summary**: `Main` builds Bite Timing at step 11 after Casting and Hunger, passing only modules already built; `Main._process` ticks it in build order. Bite Timing connects `line_landed`, `line_lost`, `line_reeled_in` and `overnight_started` in `setup` and registers its `catch_in_progress` reporter there; Reel-in Needle (built after) reaches it by the direct call `catch_resolved`.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: `setup()` runs once (asserted). No autoloads.

**Control Manifest Rules (this layer)**:
- Required: Listeners connect in `setup()` only; the module registers no save section (its streams are saved by Session).
- Forbidden: Never hold a reference to Reel-in Needle (built after).
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*Derived from ADR-0002, ADR-0003 and ADR-0008 (the GDD has no acceptance criterion for build wiring); scoped to this story:*

- [ ] `setup()` is given only earlier modules (Session, EventHub, Day, Night & Sleep, Shade, Gear DB, Fish DB, Fishing Log, Casting, Strains, Hunger, Chill) and asserts it runs once; its listeners are bound methods connected in `setup` only.
- [ ] After the build, Bite Timing's `catch_in_progress` reporter is registered with Day, Night & Sleep, no save section is registered, and the `wait` and `catch` streams are those Session saves.
- [ ] `Main` ticks it once per frame in build order after Casting; a fake Reel-in Needle's `catch_resolved(player, outcome)` call reaches it.

---

## Implementation Notes

- Strains, Chill and Hunger stories do not exist yet: use fakes and re-run the wiring test against the real ones once built.
- Build order and the boot tail: `production/epics/session-composition/story-009-mvp-build-order-and-boot-tail.md`.

---

## Out of Scope

- Session & Composition epic: `Main` itself

---

## Files

- src/bite_timing/bite_timing.gd
- tests/integration/bite_timing/bite_timing_main_wiring_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/bite_timing/bite_timing_main_wiring_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/bite-timing/story-009-ending-a-catch.md`, `story-011-no-bites-at-midnight-hold.md`; `production/epics/session-composition/story-006-main-tick-drivers.md`
- Unlocks: None
