# Story 014: Main wiring: step 10, registrations and listeners

> **Epic**: Inventory & Storage
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/inventory-storage.md` (rules 1, 9, 11, 14)
**Requirement**: `TR-inventory-storage-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0003)
**ADR Decision Summary**: `Main` is the composition root: it builds modules in a fixed order and passes each its dependencies through `setup()`, passing only modules already built. Inventory is built at step 10 (after Day, Night & Sleep, Scene Flow, Player Controller, Interaction), so it connects its listeners, registers its section, its overnight step 1 and its dock owners in `setup`, and pulls initial state by query, never from a build-time event.
**ADR Version**: 2026-12-14 (ADR-0002); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: `setup()` runs once (asserted). No autoloads.

**Control Manifest Rules (this layer)**:
- Required: Listeners connect in `setup()` only. Inventory registers its section in `setup`. Inventory calls `set_kayak(player, kayak_id)` once at `new_game()`/restore.
- Forbidden: Never hold a reference to a module built later; never connect during dispatch.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*Derived from ADR-0002, ADR-0003 and ADR-0008 (the GDD has no acceptance criterion for build wiring); scoped to this story:*

- [ ] `setup()` is given only earlier modules (Session, EventHub, SaveRegistry, Day, Night & Sleep, Interaction, Gear DB, Player Controller) and asserts it runs once; it connects `fish_landed` as a bound method, in `setup` only.
- [ ] After `Main` builds at step 10, the `inventory` section, the overnight step 1 handler and the two dock owners are registered; a duplicate registration or a late one is a build error.
- [ ] After `close_registration()` and `new_game()`, slot 0 holds the New Sesh state (story 001) and `set_kayak(0, Rental Kayak)` was called exactly once on the Player Controller fake.

---

## Implementation Notes

- A subscription order test follows `production/epics/event-hub/story-007-fish-landed-listener-order.md`: Fishing Log before Inventory before HUD and Audio, by build order.
- `Main`'s build code is Session & Composition's (`production/epics/session-composition/story-009-mvp-build-order-and-boot-tail.md`); this story only provides Inventory's `setup` and test.

---

## Out of Scope

- Session & Composition epic: `Main` itself
- Stories 002–013: behaviour

---

## Files

- src/inventory_storage/inventory_storage.gd
- tests/integration/inventory_storage/inventory_storage_main_wiring_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/inventory_storage/inventory_storage_main_wiring_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/inventory-storage/story-011-player-section-round-trip.md`, `story-013-dock-menu-state-and-clock.md`; `production/epics/session-composition/story-008-services-bundle-and-bind.md`
- Unlocks: None
