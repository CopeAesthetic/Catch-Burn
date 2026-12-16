# Story 007: The catch request from published values

> **Epic**: Bite Timing
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/bite-timing.md` (rule 7)
**Requirement**: `TR-bite-timing-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format (with ADR-0002 for the stream)
**ADR Decision Summary**: `roll(request, rng)` on the Fish Database is the only fish roll, and the random source is always passed in: here the session's `catch` stream. A request is plain values. Bite Timing passes each value as published and never adjusts one; Fish Database clamps out-of-range inputs.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: A `CatchResult` is a `RefCounted` of plain values, read-only once rolled.

**Control Manifest Rules (this layer)**:
- Required: `roll(request, Session.rng(&"catch"))` only; the request is built at FISH ON from the values at that moment.
- Forbidden: Never compute a tier, add odds, or let money, gear stats, shade, time of day or cast distance change which rarities can bite (Pillar 1).
- Guardrail: Fish roll cost is Fish Database's (its AC-49).

---

## Acceptance Criteria

*From GDD `design/gdd/bite-timing.md`, scoped to this story:*

- [ ] **AC-7:** with fakes publishing pond P, strain S with `tier_for` 3, `chill_state` 2, logged set {a, b}, lure (`bass`, 2.0), Lost Legend due false and YAK bonus due true, FISH ON builds a request carrying exactly those values and the injected random source; `yak_bonus_due` raised after landing but before FISH ON is carried.
- [ ] **AC-19:** with the real Strains and Fish Database and Bluegill Dream in effect at Lil' Puffin' Pond, 1,000 fixed-seed bites roll only Commons and Uncommons.

---

## Implementation Notes

*Derived from GDD rule 7:*

- Sources: pond (Pond & Area Travel's current pond, provisional), effective tier from Strains `tier_for(strain_in_effect(player), pond)` (0 to 4), Chill state (YAK LOCKED counts as 4), logged set from `production/epics/fishing-log-unc/story-007-logged-set-for-catch-requests.md`, lure tag and bias from Gear, `lost_legend_due(player)` (false while Lost Legends does not exist), `yak_bonus_due(player)`.
- Strains and Chill epics have no stories yet: use fakes; AC-19 runs against the real ones once they land.

---

## Out of Scope

- Fish Database epic: the roll
- Story 010: spending the flags

---

## Files

- src/bite_timing/bite_timing.gd
- src/bite_timing/request_builder.gd
- tests/integration/bite_timing/bite_timing_request_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/bite_timing/bite_timing_request_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/bite-timing/story-006-fish-on-sequence.md`; `production/epics/fish-database-spawn-tables/story-010-catch-request-and-roll-budget.md`, `story-017-formula-2-entry-pick-and-lure.md`
- Unlocks: `story-010-flags-spent-only-when-landed.md` (in `production/epics/bite-timing/`)
